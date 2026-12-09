local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SimulationService = {}
local state = Instance.new("Folder")
state.Name = "GLPSimulationState"
state.Parent = ReplicatedStorage

local chooseScenario = Instance.new("RemoteEvent")
chooseScenario.Name = "ChooseScenario"
chooseScenario.Parent = state

local scenarios = {
	stable = {title = "01 · Operación estable", detail = "Inspecciona el conjunto y mantén la salida dentro del rango simulado.", inlet = 89.9, outlet = 36.3, valves = {V1 = true, V2 = true, V3 = false, V4 = false}},
	overpressure = {title = "02 · Sobrepresión de salida", detail = "Aísla la salida antes de usar el alivio; luego restablece el paso.", inlet = 89.9, outlet = 64.0, valves = {V1 = true, V2 = true, V3 = false, V4 = false}},
	lowpressure = {title = "03 · Caída de presión", detail = "Revisa la entrada y recupera el suministro simulado.", inlet = 42.0, outlet = 12.5, valves = {V1 = false, V2 = true, V3 = false, V4 = false}},
	bypass = {title = "04 · Bypass abierto", detail = "Cierra la derivación para aproximar la salida al objetivo.", inlet = 89.9, outlet = 64.0, valves = {V1 = true, V2 = true, V3 = false, V4 = true}},
}

local valveParts = {}
local valveBaseFrames = {}
local valveNames = {V1 = "V1 · Entrada", V2 = "V2 · Salida", V3 = "Válvula de alivio", V4 = "Válvula bypass"}
local activeScenario = "stable"
local pIn = scenarios.stable.inlet
local pOut = scenarios.stable.outlet
local flow = 100
local warning = ""
local overpressureRecovered = false
local reliefElapsed = 0

local function writeState()
	local valves = {}
	for id, part in pairs(valveParts) do
		valves[id] = part:GetAttribute("ValveOpen") == true
		state:SetAttribute("Valve_" .. id, valves[id])
	end
	local high = pOut > 44
	local low = pOut < 29
	local alarm = "INACTIVA"
	if warning ~= "" then
		alarm = warning
	elseif high then
		alarm = "PRESIÓN DE SALIDA ALTA"
	elseif low then
		alarm = "PRESIÓN DE SALIDA BAJA"
	elseif valves.V4 then
		alarm = "BYPASS ABIERTO"
	elseif flow == 0 then
		alarm = "SIN FLUJO SIMULADO"
	end
	state:SetAttribute("Scenario", activeScenario)
	state:SetAttribute("ScenarioTitle", scenarios[activeScenario].title)
	state:SetAttribute("ScenarioDetail", scenarios[activeScenario].detail)
	state:SetAttribute("PressureIn", math.floor(pIn * 10 + 0.5) / 10)
	state:SetAttribute("PressureOut", math.floor(pOut * 10 + 0.5) / 10)
	state:SetAttribute("FlowPercent", math.floor(flow + 0.5))
	state:SetAttribute("Alarm", alarm)
	state:SetAttribute("Objective", activeScenario == "stable" and "Mantén M2 entre 29 y 44 PSI; V1 y V2 abiertas." or scenarios[activeScenario].detail)
	state:SetAttribute("Recovered", overpressureRecovered)
end

local function applyValve(id, isOpen)
	local part = valveParts[id]
	if not part then return end
	part:SetAttribute("ValveOpen", isOpen)
	local base = valveBaseFrames[id]
	if base then
		part.CFrame = base * CFrame.Angles(0, 0, isOpen and 0 or math.rad(90))
	end
	local prompt = part:FindFirstChild("ValvePrompt")
	if prompt then
		prompt.ActionText = isOpen and "Cerrar" or "Abrir"
		prompt.ObjectText = valveNames[id] .. (isOpen and " · ABIERTA" or " · CERRADA")
	end
end

local function setScenario(id)
	local profile = scenarios[id]
	if not profile then return end
	activeScenario = id
	pIn = profile.inlet
	pOut = profile.outlet
	warning = ""
	overpressureRecovered = false
	reliefElapsed = 0
	for valveId, isOpen in pairs(profile.valves) do
		applyValve(valveId, isOpen)
	end
	writeState()
end

local function connectValves(model)
	for _, instance in ipairs(model:GetDescendants()) do
		if instance:IsA("BasePart") then
			local id = instance:GetAttribute("ValveId")	
			if id and valveNames[id] then
				valveParts[id] = instance
				valveBaseFrames[id] = instance.CFrame
				local prompt = instance:FindFirstChild("ValvePrompt")
				if prompt and prompt:IsA("ProximityPrompt") then
					prompt.Triggered:Connect(function(player)
						local character = player.Character
						local root = character and character:FindFirstChild("HumanoidRootPart")
						if not root or (root.Position - instance.Position).Magnitude > prompt.MaxActivationDistance + 2 then return end
						applyValve(id, not (instance:GetAttribute("ValveOpen") == true))
						warning = ""
						writeState()
					end)
				end
			end
		end
	end
end

local function updateWorldGauges()
	local model = Workspace:FindFirstChild("GLPSimulator")
	if not model then return end
	for _, item in ipairs(model:GetDescendants()) do
		if item:IsA("SurfaceGui") and item.Name == "Dial" then
			local gaugeId = item:GetAttribute("GaugeId")
			local value = gaugeId == "M1" and pIn or pOut
			local needle = item:FindFirstChild("Needle")
			local reading = item:FindFirstChild("Reading")
			if needle then needle.Rotation = 135 - math.clamp(value / 100, 0, 1) * 270 end
			if reading then reading.Text = string.format("%.1f PSI", value) end
		end
	end
end

function SimulationService.Start(model)
	connectValves(model)
	chooseScenario.OnServerEvent:Connect(function(_, id)
		if typeof(id) == "string" and scenarios[id] then setScenario(id) end
	end)
	setScenario("stable")
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.2 then return end
		local step = elapsed
		elapsed = 0
		local profile = scenarios[activeScenario]
		local v1 = valveParts.V1 and valveParts.V1:GetAttribute("ValveOpen") == true
		local v2 = valveParts.V2 and valveParts.V2:GetAttribute("ValveOpen") == true
		local v3 = valveParts.V3 and valveParts.V3:GetAttribute("ValveOpen") == true
		local v4 = valveParts.V4 and valveParts.V4:GetAttribute("ValveOpen") == true
		local targetIn = profile.inlet
		local targetOut = profile.outlet
		flow = v1 and v2 and 100 or 0
		warning = ""
		if activeScenario == "overpressure" then
			if v3 and v2 then
				warning = "SECUENCIA: CIERRA V2 ANTES DEL ALIVIO"
			elseif v3 and not v2 then
				reliefElapsed += step
				targetOut = 8
				flow = 35
				if reliefElapsed >= 2.5 then overpressureRecovered = true end
			elseif overpressureRecovered then
				targetOut = 36.3
			end
		end
		if activeScenario == "lowpressure" and v1 then targetOut = 36.3 end
		if activeScenario == "bypass" and not v4 then targetOut = 36.3 end
		if v4 then targetOut = math.max(targetOut, 64); flow = v1 and v2 and 125 or 0 end
		if not v1 or not v2 then targetOut = math.min(targetOut, 8); flow = 0 end
		if v3 and not (activeScenario == "overpressure" and v2) then targetOut = math.min(targetOut, 8); flow = math.min(flow, 35) end
		local alpha = 1 - math.exp(-step * 1.25)
		pIn += (targetIn - pIn) * alpha
		pOut += (targetOut - pOut) * alpha
		writeState()
		updateWorldGauges()
	end)
end

return SimulationService
