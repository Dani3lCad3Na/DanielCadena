local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local state = ReplicatedStorage:WaitForChild("GLPSimulationState")
local chooseScenario = state:WaitForChild("ChooseScenario")

local COLORS = {
	panel = Color3.fromRGB(15, 25, 31),
	card = Color3.fromRGB(25, 38, 45),
	cardActive = Color3.fromRGB(48, 43, 31),
	line = Color3.fromRGB(59, 77, 85),
	text = Color3.fromRGB(238, 244, 246),
	muted = Color3.fromRGB(155, 174, 181),
	amber = Color3.fromRGB(244, 181, 57),
	teal = Color3.fromRGB(77, 218, 184),
	red = Color3.fromRGB(255, 112, 120),
}

local scenarios = {
	{ id = "stable", title = "01 · Operación estable", detail = "P1 ≤ 250 PSI; el trabajador y el monitor sostienen 20 PSI." },
	{ id = "separatorOverpressure", title = "02 · Sobrepresión del separador", detail = "Observa el alivio didáctico al límite de 250 PSI." },
	{ id = "workerFailure", title = "03 · Falla del trabajador", detail = "P2 aumenta; el monitor conserva P3 cerca de 20 PSI." },
	{ id = "dualFailure", title = "04 · Falla de ambos reguladores", detail = "P3 llega a 250 PSI; cierra la salida y suspende." },
	{ id = "bypass", title = "05 · Respaldo por bypass", detail = "Cierra V2 y ajusta V5 a 90°: P4 debe indicar 20 PSI." },
}

local function round(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = parent
	return corner
end

local function stroke(parent, color, transparency)
	local outline = Instance.new("UIStroke")
	outline.Color = color or COLORS.line
	outline.Transparency = transparency or 0.2
	outline.Thickness = 1
	outline.Parent = parent
	return outline
end

local function label(parent, name, text, position, size, color, font, textSize)
	local object = Instance.new("TextLabel")
	object.Name = name
	object.BackgroundTransparency = 1
	object.Position = position
	object.Size = size
	object.Font = font or Enum.Font.Gotham
	object.Text = text
	object.TextColor3 = color or COLORS.text
	object.TextSize = textSize or 13
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.TextYAlignment = Enum.TextYAlignment.Center
	object.TextWrapped = true
	object.Parent = parent
	return object
end

local gui = Instance.new("ScreenGui")
gui.Name = "GLPTelemetry"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.Parent = playerGui

local hint = Instance.new("TextLabel")
hint.Name = "MenuHint"
hint.AnchorPoint = Vector2.new(1, 0)
hint.Position = UDim2.new(1, -18, 0, 18)
hint.Size = UDim2.fromOffset(190, 32)
hint.BackgroundColor3 = COLORS.panel
hint.BackgroundTransparency = 0.12
hint.Font = Enum.Font.GothamBold
hint.Text = "M  ·  TELEMETRÍA Y ESCENARIOS"
hint.TextColor3 = COLORS.amber
hint.TextSize = 11
hint.Parent = gui
round(hint, 8)
stroke(hint)

local panel = Instance.new("Frame")
panel.Name = "TelemetryPanel"
panel.AnchorPoint = Vector2.new(1, 0.5)
panel.Position = UDim2.new(1, -18, 0.5, 0)
panel.Size = UDim2.new(0.31, 0, 0.82, 0)
panel.BackgroundColor3 = COLORS.panel
panel.BackgroundTransparency = 0.03
panel.Visible = false
panel.Parent = gui
round(panel, 14)
stroke(panel, COLORS.line, 0.05)

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MinSize = Vector2.new(320, 390)
sizeLimit.MaxSize = Vector2.new(420, 760)
sizeLimit.Parent = panel

local top = Instance.new("Frame")
top.Name = "Header"
top.Position = UDim2.fromOffset(15, 10)
top.Size = UDim2.new(1, -30, 0, 48)
top.BackgroundTransparency = 1
top.Parent = panel

label(top, "Eyebrow", "TELEMETRÍA SIMULADA", UDim2.fromOffset(0, 0), UDim2.new(1, -36, 0, 16), COLORS.teal, Enum.Font.GothamBold, 10)
local scenarioTitle = label(top, "ScenarioTitle", "Operación estable", UDim2.fromOffset(0, 17), UDim2.new(1, -38, 0, 27), COLORS.text, Enum.Font.GothamBold, 18)

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseMenu"
closeButton.AnchorPoint = Vector2.new(1, 0)
closeButton.Position = UDim2.new(1, 0, 0, 1)
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.BackgroundColor3 = COLORS.card
closeButton.Text = "×"
closeButton.TextColor3 = COLORS.text
closeButton.TextSize = 22
closeButton.Font = Enum.Font.GothamMedium
closeButton.Parent = top
round(closeButton, 8)
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "TelemetryContent"
scroll.Position = UDim2.fromOffset(12, 66)
scroll.Size = UDim2.new(1, -24, 1, -78)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = COLORS.amber
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = panel

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -8, 0, 0)
content.AutomaticSize = Enum.AutomaticSize.Y
content.BackgroundTransparency = 1
content.Parent = scroll

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

local padding = Instance.new("UIPadding")
padding.PaddingBottom = UDim.new(0, 12)
padding.Parent = content

local function card(name, order, height)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.Size = UDim2.new(1, 0, 0, height)
	frame.BackgroundColor3 = COLORS.card
	frame.Parent = content
	round(frame, 10)
	stroke(frame)
	return frame
end

local objective = card("ObjectiveCard", 1, 78)
label(objective, "ObjectiveCaption", "OBJETIVO DE LA MANIOBRA", UDim2.fromOffset(12, 7), UDim2.new(1, -24, 0, 14), COLORS.amber, Enum.Font.GothamBold, 10)
local objectiveText = label(objective, "Objective", "Mantén P1 por debajo de 250 PSI y P2/P3 cerca de 20 PSI.", UDim2.fromOffset(12, 23), UDim2.new(1, -24, 1, -28), COLORS.text, Enum.Font.Gotham, 12)
objectiveText.TextYAlignment = Enum.TextYAlignment.Top

local metrics = card("PressureMetrics", 2, 116)
local function metric(name, x, y, caption, unitText)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Position = UDim2.new(x, 4, y, 5)
	frame.Size = UDim2.new(0.5, -6, 0.5, -8)
	frame.BackgroundColor3 = Color3.fromRGB(18, 30, 36)
	frame.Parent = metrics
	round(frame, 8)
	label(frame, "Caption", caption, UDim2.fromOffset(7, 3), UDim2.new(1, -14, 0, 15), COLORS.muted, Enum.Font.GothamBold, 8)
	local value = label(frame, "Value", "—", UDim2.fromOffset(7, 17), UDim2.new(1, -14, 0, 22), COLORS.text, Enum.Font.GothamBold, 17)
	local unit = label(frame, "Unit", unitText, UDim2.fromOffset(7, 38), UDim2.new(1, -14, 0, 11), COLORS.muted, Enum.Font.Gotham, 7)
	return value, unit
end

local separatorValue = metric("Separator", 0, 0, "P1 · SEPARADOR", "MÁXIMO 250 PSI")
local workerValue = metric("Worker", 0.5, 0, "P2 · SALIDA R1", "OBJETIVO 20 PSI")
local monitorValue = metric("Monitor", 0, 0.5, "P3 · SALIDA R2", "OBJETIVO 20 PSI")
local bypassValue = metric("Bypass", 0.5, 0.5, "P4 · BYPASS", "PRESIÓN SEGÚN ÁNGULO")

local flowCard = card("FlowAlarm", 3, 74)
label(flowCard, "FlowCaption", "CAUDAL SIMULADO", UDim2.fromOffset(12, 7), UDim2.new(0.52, -12, 0, 15), COLORS.muted, Enum.Font.GothamBold, 9)
local flowValue = label(flowCard, "FlowValue", "— %", UDim2.fromOffset(12, 24), UDim2.new(0.42, -12, 0, 28), COLORS.text, Enum.Font.GothamBold, 20)
local alarm = label(flowCard, "Alarm", "ALARMA INACTIVA", UDim2.new(0.48, 0, 0, 16), UDim2.new(0.49, -8, 0, 45), COLORS.teal, Enum.Font.GothamBold, 10)
alarm.TextXAlignment = Enum.TextXAlignment.Right

local scenarioHeading = card("ScenarioHeading", 4, 27)
scenarioHeading.BackgroundTransparency = 1
label(scenarioHeading, "Caption", "ESCENARIOS", UDim2.fromOffset(4, 0), UDim2.new(0.7, 0, 1, 0), COLORS.text, Enum.Font.GothamBold, 12)
label(scenarioHeading, "Count", "01—05", UDim2.new(0.7, 0, 0, 0), UDim2.new(0.3, -4, 1, 0), COLORS.muted, Enum.Font.GothamBold, 9).TextXAlignment = Enum.TextXAlignment.Right

local scenarioButtons = {}
for index, definition in ipairs(scenarios) do
	local button = Instance.new("TextButton")
	button.Name = "Scenario_" .. definition.id
	button.LayoutOrder = 4 + index
	button.Size = UDim2.new(1, 0, 0, 57)
	button.BackgroundColor3 = COLORS.card
	button.Text = ""
	button.AutoButtonColor = true
	button.Parent = content
	round(button, 9)
	local outline = stroke(button)
	label(button, "ScenarioName", definition.title, UDim2.fromOffset(11, 6), UDim2.new(1, -22, 0, 21), COLORS.text, Enum.Font.GothamBold, 11)
	label(button, "ScenarioDetail", definition.detail, UDim2.fromOffset(11, 29), UDim2.new(1, -22, 0, 20), COLORS.muted, Enum.Font.Gotham, 10)
	scenarioButtons[definition.id] = {button = button, outline = outline}
	button.MouseButton1Click:Connect(function() chooseScenario:FireServer(definition.id) end)
end

local valveHeading = card("ValveHeading", 10, 27)
valveHeading.BackgroundTransparency = 1
label(valveHeading, "Caption", "ESTADO DE VÁLVULAS", UDim2.fromOffset(4, 0), UDim2.new(0.75, 0, 1, 0), COLORS.text, Enum.Font.GothamBold, 12)
label(valveHeading, "Hint", "USA E EN EL EQUIPO", UDim2.new(0.57, 0, 0, 0), UDim2.new(0.43, -4, 1, 0), COLORS.muted, Enum.Font.GothamBold, 8).TextXAlignment = Enum.TextXAlignment.Right

local valveRows = {}
local valveDefinitions = {
	{ id = "V1", title = "V1 · Entrada al separador", description = "Aísla la alimentación que viene de los tanques." },
	{ id = "V2", title = "V2 · Línea 1 · reguladores", description = "Aísla la ruta del trabajador y monitor." },
	{ id = "V4", title = "V4 · Salida del monitor", description = "Aísla R2 antes del manómetro P3." },
	{ id = "V5", title = "V5 · Válvula giratoria bypass", description = "90°=20 · 180°=120 · 270°=187 · 360°=250 PSI." },
	{ id = "V3", title = "V3 · Emergencia al municipio", description = "Corte final de seguridad después de la unión." },
	{ id = "V6", title = "Alivio del separador", description = "Apertura didáctica a 250 PSI." },
}

for index, definition in ipairs(valveDefinitions) do
	local row = card("Valve_" .. definition.id, 10 + index, 48)
	local name = label(row, "Name", definition.title, UDim2.fromOffset(10, 5), UDim2.new(1, -94, 0, 18), COLORS.text, Enum.Font.GothamBold, 10)
	local description = label(row, "Description", definition.description, UDim2.fromOffset(10, 24), UDim2.new(1, -94, 0, 17), COLORS.muted, Enum.Font.Gotham, 9)
	local status = label(row, "Status", "—", UDim2.new(1, -78, 0, 9), UDim2.fromOffset(68, 29), COLORS.muted, Enum.Font.GothamBold, 9)
	status.BackgroundColor3 = Color3.fromRGB(35, 49, 55)
	status.BackgroundTransparency = 0
	status.TextXAlignment = Enum.TextXAlignment.Center
	round(status, 6)
	valveRows[definition.id] = {status = status}
end

local function refresh()
	local scenarioId = state:GetAttribute("Scenario") or "stable"
	scenarioTitle.Text = state:GetAttribute("ScenarioTitle") or "Telemetría GLP"
	objectiveText.Text = state:GetAttribute("Objective") or state:GetAttribute("ScenarioDetail") or "Selecciona un escenario."
	separatorValue.Text = string.format("%.1f", state:GetAttribute("PressureSeparator") or 0)
	workerValue.Text = string.format("%.1f", state:GetAttribute("PressureWorker") or 0)
	monitorValue.Text = string.format("%.1f", state:GetAttribute("PressureOutlet") or 0)
	bypassValue.Text = string.format("%.1f", state:GetAttribute("PressureBypass") or 0)
	flowValue.Text = tostring(state:GetAttribute("FlowPercent") or 0) .. " %"
	local alarmText = state:GetAttribute("Alarm") or "INACTIVA"
	local alarmLevel = state:GetAttribute("AlarmLevel") or "Normal"
	alarm.Text = alarmText == "INACTIVA" and "ALARMA INACTIVA" or alarmText
	alarm.TextColor3 = alarmLevel == "Critical" and COLORS.red or (alarmLevel == "Warning" and COLORS.amber or COLORS.teal)
	for id, row in pairs(valveRows) do
		local isOpen = state:GetAttribute("Valve_" .. id) == true
		if id == "V5" then
			local angle = state:GetAttribute("BypassAngle") or 0
			row.status.Text = string.format("%d°", angle)
			row.status.TextColor3 = angle == 90 and COLORS.teal or (angle > 90 and COLORS.red or COLORS.muted)
		else
			row.status.Text = isOpen and "ABIERTA" or "CERRADA"
			row.status.TextColor3 = isOpen and COLORS.teal or COLORS.red
		end
	end
	for id, entry in pairs(scenarioButtons) do
		local active = id == scenarioId
		entry.button.BackgroundColor3 = active and COLORS.cardActive or COLORS.card
		entry.outline.Color = active and COLORS.amber or COLORS.line
		entry.outline.Transparency = active and 0.05 or 0.2
	end
end

for _, attributeName in ipairs({"Scenario", "ScenarioTitle", "ScenarioDetail", "Objective", "PressureSeparator", "PressureWorker", "PressureOutlet", "PressureBypass", "BypassAngle", "FlowPercent", "Alarm", "AlarmLevel", "Valve_V1", "Valve_V2", "Valve_V3", "Valve_V4", "Valve_V5", "Valve_V6"}) do
	state:GetAttributeChangedSignal(attributeName):Connect(refresh)
end
refresh()

local function toggleMenu()
	panel.Visible = not panel.Visible
end

closeButton.Activated:Connect(function() panel.Visible = false end)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.M then toggleMenu() end
end)
