local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local SimulationService = {}
local state = Instance.new("Folder")
state.Name = "GLPSimulationState"
state.Parent = ReplicatedStorage

local chooseScenario = Instance.new("RemoteEvent")
chooseScenario.Name = "ChooseScenario"
chooseScenario.Parent = state

local scenarios = {
	stable = {
		title = "01 · Operación estable",
		detail = "El trabajador y el monitor sostienen la salida didáctica en 20 PSI.",
		objective = "Confirma P1 bajo 250 PSI y P2/P3 cerca de 20 PSI. Conserva abierta la línea normal y cerrado el bypass.",
		separator = 220, worker = 20, outlet = 20,
		valves = {V1 = true, V2 = true, V3 = true, V4 = true, V5 = false, V6 = false},
	},
	separatorOverpressure = {
		title = "02 · Sobrepresión del separador",
		detail = "La alimentación intenta superar 250 PSI; el alivio debe proteger el recipiente.",
		objective = "Observa P1 y confirma que el alivio se active al llegar al límite de 250 PSI.",
		separator = 275, worker = 20, outlet = 20,
		valves = {V1 = true, V2 = true, V3 = true, V4 = true, V5 = false, V6 = false},
	},
	workerFailure = {
		title = "03 · Falla del trabajador",
		detail = "P2 sube hasta la presión de entrada; el monitor de respaldo contiene P3.",
		objective = "Identifica la falla del trabajador en P2 y comprueba que el monitor mantenga P3 cerca de 20 PSI.",
		separator = 220, worker = 250, outlet = 20,
		valves = {V1 = true, V2 = true, V3 = true, V4 = true, V5 = false, V6 = false},
	},
	dualFailure = {
		title = "04 · Falla de trabajador y monitor",
		detail = "P3 supera el umbral de respaldo. La salida al municipio debe aislarse.",
		objective = "Cierra V3 de inmediato y suspende la operación. No restablezcas el servicio en este escenario.",
		separator = 220, worker = 250, outlet = 250,
		valves = {V1 = true, V2 = true, V3 = true, V4 = true, V5 = false, V6 = false},
	},
	bypass = {
		title = "05 · Respaldo por bypass",
		detail = "La línea de reguladores falló. El bypass da una ruta de respaldo con control manual.",
		objective = "Aísla la línea 1 con V2 y abre V5 a 90°. P4 debe indicar 20 PSI; los ángulos mayores producen sobrepresión.",
		separator = 220, worker = 0, outlet = 0, bypassAngle = 90,
		valves = {V1 = true, V2 = false, V3 = true, V4 = true, V5 = true, V6 = false},
	},
}

local valveParts = {}
local valveBaseFrames = {}
local valveNames = {
	V1 = "V1 · Alimentación del separador",
	V2 = "V2 · Aislamiento de línea 1",
	V3 = "V3 · Emergencia · salida al municipio",
	V4 = "V4 · Aislamiento de salida R2",
	V5 = "V5 · Válvula giratoria bypass",
	V6 = "Alivio de sobrepresión · 250 PSI",
}

local activeScenario = "stable"
local pSeparator = scenarios.stable.separator
local pWorker = scenarios.stable.worker
local pOutlet = scenarios.stable.outlet
local pBypass = 0
local flowPercent = 100
local elapsedTotal = 0

local function setNumberAttribute(name, value)
	state:SetAttribute(name, math.floor(value * 10 + 0.5) / 10)
end

local function currentValve(id)
	local part = valveParts[id]
	return part ~= nil and part:GetAttribute("ValveOpen") == true
end

local function currentBypassAngle()
	local part = valveParts.V5
	return part and (part:GetAttribute("ValveAngle") or 0) or 0
end

local function writeState()
	for id in pairs(valveNames) do
		state:SetAttribute("Valve_" .. id, currentValve(id))
	end

	local alarm = "INACTIVA"
	local alarmLevel = "Normal"
	if activeScenario == "separatorOverpressure" and currentValve("V6") then
		alarm = "ALIVIO ACTIVO · P1 LIMITADO A 250 PSI"
		alarmLevel = "Warning"
	elseif activeScenario == "workerFailure" then
		alarm = "FALLA TRABAJADOR · MONITOR CONTIENE P3 A 20 PSI"
		alarmLevel = "Warning"
	elseif activeScenario == "dualFailure" then
		alarm = currentValve("V3") and "FALLA DOBLE · CIERRE INMEDIATO DE V3" or "SALIDA AISLADA · OPERACIÓN SUSPENDIDA"
		alarmLevel = "Critical"
	elseif currentBypassAngle() > 90 and currentValve("V1") then
		alarm = string.format("SOBREPRESIÓN EN BYPASS · V5 A %d°", currentBypassAngle())
		alarmLevel = "Critical"
	elseif activeScenario == "bypass" and currentValve("V2") then
		alarm = "FALLA PRINCIPAL SIN AISLAR · CIERRA V2"
		alarmLevel = "Critical"
	elseif currentBypassAngle() > 0 and currentValve("V2") then
		alarm = "RUTAS EN PARALELO · AISLA LA RUTA QUE FALLÓ"
		alarmLevel = "Warning"
	elseif activeScenario == "bypass" and currentBypassAngle() == 90 and currentValve("V3") then
		alarm = "BYPASS EN RANGO · P4 A 20 PSI"
	elseif activeScenario == "bypass" then
		alarm = "BYPASS SIN CAUDAL · REVISA V1, V5 Y V3"
		alarmLevel = "Warning"
	elseif currentValve("V2") and not currentValve("V4") then
		alarm = "V4 CERRADA · SALIDA DE R2 AISLADA"
		alarmLevel = "Warning"
	elseif not currentValve("V3") and (currentValve("V2") or currentBypassAngle() > 0) then
		alarm = "V3 CERRADA · SALIDA MUNICIPAL AISLADA"
		alarmLevel = "Warning"
	elseif currentValve("V6") then
		alarm = "ALIVIO ABIERTO · PRESIÓN DEL SEPARADOR EN DESCENSO"
		alarmLevel = "Warning"
	elseif flowPercent == 0 then
		alarm = "SIN FLUJO SIMULADO"
	end

	local profile = scenarios[activeScenario]
	state:SetAttribute("Scenario", activeScenario)
	state:SetAttribute("ScenarioTitle", profile.title)
	state:SetAttribute("ScenarioDetail", profile.detail)
	state:SetAttribute("Objective", profile.objective)
	setNumberAttribute("PressureSeparator", pSeparator)
	setNumberAttribute("PressureWorker", pWorker)
	setNumberAttribute("PressureOutlet", pOutlet)
	setNumberAttribute("PressureBypass", pBypass)
	state:SetAttribute("BypassAngle", currentBypassAngle())
	state:SetAttribute("FlowPercent", math.floor(flowPercent + 0.5))
	state:SetAttribute("Alarm", alarm)
	state:SetAttribute("AlarmLevel", alarmLevel)
end

local function setBypassAngle(angle)
	local part = valveParts.V5
	if not part then return end
	local normalized = math.clamp(math.floor(angle / 90 + 0.5) * 90, 0, 360)
	part:SetAttribute("ValveAngle", normalized)
	part:SetAttribute("ValveOpen", normalized > 0)
	local base = valveBaseFrames.V5
	if base then part.CFrame = base * CFrame.Angles(0, math.rad(normalized), 0) end
	local prompt = part:FindFirstChild("ValvePrompt")
	if prompt then
		prompt.ActionText = normalized == 360 and "Cerrar" or string.format("Girar a %d°", normalized + 90)
		prompt.ObjectText = valveNames.V5 .. string.format(" · %d°", normalized)
	end
end

local function applyValve(id, isOpen)
	if id == "V5" then
		setBypassAngle(isOpen and 90 or 0)
		return
	end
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
	-- Los manómetros nunca muestran más de 250 PSI, incluso al iniciar una falla.
	pSeparator = math.min(profile.separator, 250)
	pWorker = profile.worker
	pOutlet = profile.outlet
	pBypass = 0
	for valveId in pairs(valveNames) do
		applyValve(valveId, profile.valves[valveId] == true)
	end
	setBypassAngle(profile.bypassAngle or (profile.valves.V5 and 90 or 0))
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
						if id == "V5" then
							local angle = currentBypassAngle()
							setBypassAngle(angle >= 360 and 0 or angle + 90)
						else
							applyValve(id, not currentValve(id))
						end
						writeState()
					end)
				end
			end
		end
	end
end

local function updateWorldGauges(model)
	local readings = {P1 = pSeparator, P2 = pWorker, P3 = pOutlet, P4 = pBypass}
	for _, item in ipairs(model:GetDescendants()) do
		if item:IsA("SurfaceGui") and item.Name == "Dial" then
			local id = item:GetAttribute("GaugeId")
			local value = readings[id]
			if value then
				local maximum = item:GetAttribute("Maximum") or 250
				local fraction = math.clamp(value / maximum, 0, 1)
				local angle = math.rad(135 + fraction * 270)
				local needle = item:FindFirstChild("Needle")
				local reading = item:FindFirstChild("Reading")
				if needle then
					needle.Position = UDim2.fromOffset(200 + math.cos(angle) * 56, 196 + math.sin(angle) * 56)
					needle.Rotation = math.deg(angle)
				end
				if reading then reading.Text = string.format("%.1f PSI", value) end
			end
		elseif item:IsA("BasePart") and item:GetAttribute("GasBubble") then
			local base = item:GetAttribute("BasePosition")
			local phase = item:GetAttribute("Phase") or 0
			if base then
				item.Position = base + Vector3.new(0, math.sin(elapsedTotal * 1.4 + phase) * 0.045, 0)
			end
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
		elapsedTotal += dt
		if elapsed < 0.2 then return end
		local step = elapsed
		elapsed = 0
		local profile = scenarios[activeScenario]
		local inletOpen = currentValve("V1")
		local workerRouteOpen = currentValve("V2")
		local monitorOutletOpen = currentValve("V4")
		local townOutletOpen = currentValve("V3")
		local bypassAngle = currentBypassAngle()
		local bypassOpen = bypassAngle > 0
		local reliefOpen = currentValve("V6")
		local regulatorTrainOpen = inletOpen and workerRouteOpen
		local mainFlow = regulatorTrainOpen and monitorOutletOpen
		local bypassFlow = inletOpen and bypassOpen and not workerRouteOpen

		local targetSeparator = inletOpen and profile.separator or 0
		if targetSeparator > 250 and pSeparator >= 249.5 then
			applyValve("V6", true)
			reliefOpen = true
		end
		if reliefOpen then
			targetSeparator = activeScenario == "separatorOverpressure" and math.min(targetSeparator, 245) or 0
		end

		local targetWorker = regulatorTrainOpen and profile.worker or 0
		local targetOutlet = mainFlow and profile.outlet or 0
		local bypassPressures = {[90] = 20, [180] = 120, [270] = 187, [360] = 250}
		local targetBypass = inletOpen and bypassOpen and (bypassPressures[bypassAngle] or 0) or 0
		if activeScenario == "dualFailure" and regulatorTrainOpen then
			targetWorker = 250
			targetOutlet = monitorOutletOpen and 250 or 0
		end
		if activeScenario == "bypass" and regulatorTrainOpen then
			targetWorker = 250
			targetOutlet = monitorOutletOpen and 250 or 0
		end
		if activeScenario == "separatorOverpressure" and reliefOpen then
			targetWorker = 20
			targetOutlet = monitorOutletOpen and 20 or 0
		end
		if not townOutletOpen then
			flowPercent = 0
		elseif bypassFlow or mainFlow then
			flowPercent = 100
		else
			flowPercent = 0
		end

		local alpha = 1 - math.exp(-step * 1.1)
		pSeparator += (targetSeparator - pSeparator) * alpha
		pWorker += (targetWorker - pWorker) * alpha
		pOutlet += (targetOutlet - pOutlet) * alpha
		pBypass += (targetBypass - pBypass) * alpha
		pSeparator = math.clamp(pSeparator, 0, 250)
		pWorker = math.clamp(pWorker, 0, 250)
		pOutlet = math.clamp(pOutlet, 0, 250)
		pBypass = math.clamp(pBypass, 0, 250)
		writeState()
		updateWorldGauges(model)
	end)
end

return SimulationService
