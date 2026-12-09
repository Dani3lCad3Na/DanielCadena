local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("GLPShared"):WaitForChild("Config"))

local FacilityBuilder = {}
local C = Config.Colors
local M = Config.Materials

local function makePart(parent, name, size, cframe, color, material, shape, canCollide)
  local part = Instance.new("Part")
  part.Name = name
  part.Anchored = true
  part.CanCollide = canCollide ~= false
  part.CanTouch = part.CanCollide
  part.Size = size
  part.CFrame = cframe
  part.Color = color
  part.Material = material
  part.TopSurface = Enum.SurfaceType.Smooth
  part.BottomSurface = Enum.SurfaceType.Smooth
  part.CastShadow = true
  if shape then
    part.Shape = shape
  end
  part.Parent = parent
  return part
end

local function box(parent, name, center, size, color, material, canCollide)
  return makePart(parent, name, size, CFrame.new(center), color, material, Enum.PartType.Block, canCollide)
end

local function cylinder(parent, name, center, direction, length, diameter, color, material, canCollide)
  local xAxis = direction.Unit
  local reference = math.abs(xAxis:Dot(Vector3.new(0, 1, 0))) > 0.96
    and Vector3.new(0, 0, 1)
    or Vector3.new(0, 1, 0)
  local yAxis = (reference - xAxis * xAxis:Dot(reference)).Unit
  local zAxis = xAxis:Cross(yAxis).Unit
  local cframe = CFrame.fromMatrix(center, xAxis, yAxis, zAxis)
  return makePart(parent, name, Vector3.new(length, diameter, diameter), cframe, color, material, Enum.PartType.Cylinder, canCollide)
end

local function pipe(parent, name, fromPoint, toPoint, diameter, color)
  local delta = toPoint - fromPoint
  return cylinder(parent, name, (fromPoint + toPoint) * 0.5, delta, delta.Magnitude, diameter, color, M.Pipe)
end

local function surfaceText(part, text, face, textColor)
  local gui = Instance.new("SurfaceGui")
  gui.Name = "ReadableLabel"
  gui.Face = face
  gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
  gui.PixelsPerStud = 72
  gui.LightInfluence = 0.1
  gui.Parent = part

  local label = Instance.new("TextLabel")
  label.Name = "Text"
  label.BackgroundTransparency = 1
  label.Size = UDim2.fromScale(1, 1)
  label.Font = Enum.Font.GothamBold
  label.Text = text
  label.TextColor3 = textColor or Color3.new(1, 1, 1)
  label.TextScaled = true
  label.TextWrapped = true
  label.Parent = gui
  return gui
end

local function addSign(parent, name, position, size, text, background, foreground)
  local sign = box(parent, name, position, size, background, Enum.Material.SmoothPlastic, false)
  surfaceText(sign, text, Enum.NormalId.Back, foreground)
  return sign
end

local function addFlange(parent, x, y, z, radius)
  cylinder(parent, "Brida", Vector3.new(x, y, z), Vector3.new(1, 0, 0), 0.22, radius * 2, C.Steel, M.Steel)
  cylinder(parent, "Cara de brida", Vector3.new(x + 0.13, y, z), Vector3.new(1, 0, 0), 0.05, radius * 1.65, C.RegulatorDark, M.Steel)

  for bolt = 0, 7 do
    local angle = math.pi * 2 * bolt / 8
    local by = y + math.cos(angle) * radius * 0.76
    local bz = z + math.sin(angle) * radius * 0.76
    cylinder(parent, "Perno", Vector3.new(x + 0.15, by, bz), Vector3.new(1, 0, 0), 0.08, 0.09, C.Steel, M.Steel)
  end
end

local function addGauge(parent, gaugeId, titleText, position, maximum, reading)
  local faceNormal = Vector3.new(0, 0, 1)
  cylinder(parent, gaugeId .. " · carcasa", position, faceNormal, 0.42, 1.48, C.RegulatorDark, M.Steel)
  cylinder(parent, gaugeId .. " · aro exterior", position + faceNormal * 0.23, faceNormal, 0.09, 1.34, C.Steel, M.Steel)
  cylinder(parent, gaugeId .. " · aro interior", position + faceNormal * 0.285, faceNormal, 0.035, 1.19, C.RegulatorDark, M.Steel)
  local face = cylinder(parent, gaugeId .. " · esfera", position + faceNormal * 0.31, faceNormal, 0.035, 1.11, C.GaugeFace, Enum.Material.SmoothPlastic, false)

  local gui = Instance.new("SurfaceGui")
  gui.Name = "Dial"
  gui:SetAttribute("GaugeId", gaugeId)
  gui:SetAttribute("Maximum", maximum)
  gui.Face = Enum.NormalId.Right
  gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
  gui.CanvasSize = Vector2.new(400, 400)
  gui.LightInfluence = 0.05
  gui.Parent = face

  local title = Instance.new("TextLabel")
  title.Name = "Title"
  title.BackgroundTransparency = 1
  title.Position = UDim2.fromOffset(35, 18)
  title.Size = UDim2.fromOffset(330, 30)
  title.Font = Enum.Font.GothamBold
  title.Text = titleText
  title.TextColor3 = C.RegulatorDark
  title.TextSize = 18
  title.Parent = gui

  local centerX, centerY = 200, 196
  for tick = 0, 50 do
    local fraction = tick / 50
    local angle = math.rad(135 + fraction * 270)
    local major = tick % 10 == 0
    local radius = major and 151 or 154
    local mark = Instance.new("Frame")
    mark.Name = major and "MajorTick" or "MinorTick"
    mark.AnchorPoint = Vector2.new(0.5, 0.5)
    mark.Position = UDim2.fromOffset(centerX + math.cos(angle) * radius, centerY + math.sin(angle) * radius)
    mark.Size = UDim2.fromOffset(major and 4 or 2, major and 20 or 9)
    mark.Rotation = math.deg(angle) - 90
    mark.BorderSizePixel = 0
    mark.BackgroundColor3 = major and C.RegulatorDark or C.Steel
    mark.Parent = gui

    if major then
      local scaleLabel = Instance.new("TextLabel")
      scaleLabel.Name = "ScaleLabel"
      scaleLabel.AnchorPoint = Vector2.new(0.5, 0.5)
      scaleLabel.Position = UDim2.fromOffset(centerX + math.cos(angle) * 119, centerY + math.sin(angle) * 119)
      scaleLabel.Size = UDim2.fromOffset(52, 27)
      scaleLabel.BackgroundTransparency = 1
      scaleLabel.Font = Enum.Font.GothamBold
      scaleLabel.Text = tostring(math.floor(maximum * fraction + 0.5))
      scaleLabel.TextColor3 = C.RegulatorDark
      scaleLabel.TextSize = 18
      scaleLabel.Parent = gui
    end
  end

  local pointer = Instance.new("Frame")
  pointer.Name = "Needle"
  pointer.AnchorPoint = Vector2.new(0.5, 0.5)
  local initialAngle = math.rad(135 + math.clamp(reading / maximum, 0, 1) * 270)
  local needleLength = 112
  pointer.Position = UDim2.fromOffset(centerX + math.cos(initialAngle) * needleLength * 0.5, centerY + math.sin(initialAngle) * needleLength * 0.5)
  pointer.Size = UDim2.fromOffset(needleLength, 5)
  pointer.Rotation = math.deg(initialAngle)
  pointer.BorderSizePixel = 0
  pointer.BackgroundColor3 = C.Black
  pointer.Parent = gui

  local hub = Instance.new("Frame")
  hub.Name = "NeedleHub"
  hub.AnchorPoint = Vector2.new(0.5, 0.5)
  hub.Position = UDim2.fromOffset(centerX, centerY)
  hub.Size = UDim2.fromOffset(22, 22)
  hub.BorderSizePixel = 0
  hub.BackgroundColor3 = C.RegulatorDark
  hub.Parent = gui
  local hubCorner = Instance.new("UICorner")
  hubCorner.CornerRadius = UDim.new(1, 0)
  hubCorner.Parent = hub

  local value = Instance.new("TextLabel")
  value.Name = "Reading"
  value.BackgroundTransparency = 1
  value.Position = UDim2.fromOffset(65, 333)
  value.Size = UDim2.fromOffset(270, 35)
  value.Font = Enum.Font.GothamBold
  value.Text = string.format("%.1f PSI", reading or 0)
  value.TextColor3 = C.RegulatorDark
  value.TextSize = 22
  value.Parent = gui
end

local function addSeparatorWindow(parent)
  local z = 3.43
  local backing = box(parent, "Visor del separador · fondo", Vector3.new(-12.5, 2.72, z), Vector3.new(0.76, 2.8, 0.06), Color3.fromRGB(24, 39, 43), Enum.Material.SmoothPlastic, false)
  backing:SetAttribute("InspectionWindow", true)
  box(parent, "Visor · cámara de gas", Vector3.new(-12.5, 3.4, z + 0.045), Vector3.new(0.61, 1.35, 0.035), Color3.fromRGB(59, 104, 111), Enum.Material.Glass, false).Transparency = 0.24
  box(parent, "Visor · nivel de líquido", Vector3.new(-12.5, 1.43, z + 0.05), Vector3.new(0.61, 0.48, 0.035), Color3.fromRGB(129, 94, 45), Enum.Material.Glass, false).Transparency = 0.18
  box(parent, "Visor · sedimento", Vector3.new(-12.5, 1.76, z + 0.075), Vector3.new(0.59, 0.14, 0.025), Color3.fromRGB(58, 55, 48), Enum.Material.Slate, false)
  box(parent, "Marco lateral del visor A", Vector3.new(-12.93, 2.72, z + 0.11), Vector3.new(0.08, 2.95, 0.12), C.Steel, M.Steel, false)
  box(parent, "Marco lateral del visor B", Vector3.new(-12.07, 2.72, z + 0.11), Vector3.new(0.08, 2.95, 0.12), C.Steel, M.Steel, false)
  box(parent, "Marco superior del visor", Vector3.new(-12.5, 4.19, z + 0.11), Vector3.new(0.92, 0.08, 0.12), C.Steel, M.Steel, false)
  box(parent, "Marco inferior del visor", Vector3.new(-12.5, 1.25, z + 0.11), Vector3.new(0.92, 0.08, 0.12), C.Steel, M.Steel, false)
  local glass = box(parent, "Cristal de inspección del separador", Vector3.new(-12.5, 2.72, z + 0.14), Vector3.new(0.77, 2.8, 0.035), Color3.fromRGB(168, 216, 222), Enum.Material.Glass, false)
  glass.Transparency = 0.56
  glass.Reflectance = 0.08

  for index = 1, 5 do
    local grain = cylinder(parent, "Partícula pesada " .. index, Vector3.new(-12.69 + index * 0.09, 1.91, z + 0.19), Vector3.new(0, 0, 1), 0.045, 0.09, Color3.fromRGB(70, 67, 56), M.Steel, false)
    grain:SetAttribute("HeavyParticle", true)
  end
  for index = 1, 4 do
    local bubble = cylinder(parent, "Burbuja de gas " .. index, Vector3.new(-12.68 + index * 0.11, 3.0 + (index % 2) * 0.26, z + 0.2), Vector3.new(0, 0, 1), 0.05, 0.12, Color3.fromRGB(148, 211, 220), Enum.Material.Glass, false)
    bubble.Transparency = 0.18
    bubble:SetAttribute("GasBubble", true)
    bubble:SetAttribute("BasePosition", bubble.Position)
    bubble:SetAttribute("Phase", index * 1.1)
  end

  local info = Instance.new("BillboardGui")
  info.Name = "SeparadorInfo"
  info.Adornee = glass
  info.Size = UDim2.fromOffset(230, 76)
  info.StudsOffset = Vector3.new(-2.25, 1.4, 0)
  info.MaxDistance = 11
  info.AlwaysOnTop = true
  info.Parent = glass
  local card = Instance.new("Frame")
  card.Size = UDim2.fromScale(1, 1)
  card.BackgroundColor3 = Color3.fromRGB(15, 25, 31)
  card.BackgroundTransparency = 0.08
  card.Parent = info
  local corner = Instance.new("UICorner")
  corner.CornerRadius = UDim.new(0, 10)
  corner.Parent = card
  local heading = Instance.new("TextLabel")
  heading.BackgroundTransparency = 1
  heading.Position = UDim2.fromOffset(9, 5)
  heading.Size = UDim2.new(1, -18, 0, 17)
  heading.Font = Enum.Font.GothamBold
  heading.Text = "SEPARADOR · 250 PSI MÁX."
  heading.TextColor3 = Color3.fromRGB(244, 181, 57)
  heading.TextSize = 10
  heading.TextXAlignment = Enum.TextXAlignment.Left
  heading.Parent = card
  local description = Instance.new("TextLabel")
  description.BackgroundTransparency = 1
  description.Position = UDim2.fromOffset(9, 23)
  description.Size = UDim2.new(1, -18, 1, -27)
  description.Font = Enum.Font.Gotham
  description.Text = "Retiene sólidos y líquidos pesados. El gas limpio sigue a los reguladores; P1 mide la salida."
  description.TextColor3 = Color3.fromRGB(235, 243, 245)
  description.TextSize = 9
  description.TextWrapped = true
  description.TextXAlignment = Enum.TextXAlignment.Left
  description.TextYAlignment = Enum.TextYAlignment.Top
  description.Parent = card
end

local function addRegulator(parent, name, x, y, z)
  local body = Vector3.new(x, y, z)
  cylinder(parent, name .. " · cámara", body + Vector3.new(0, 1.25, 0.15), Vector3.new(0, 0, 1), 0.72, 2.35, C.Regulator, M.Steel)
  cylinder(parent, name .. " · tapa", body + Vector3.new(0, 1.25, 0.56), Vector3.new(0, 0, 1), 0.1, 2.12, C.RegulatorDark, M.Steel)
  cylinder(parent, name .. " · caja inferior", body + Vector3.new(0, 0.36, 0.15), Vector3.new(0, 0, 1), 0.78, 1.35, C.Regulator, M.Steel)
  cylinder(parent, name .. " · bonete", body + Vector3.new(0, 0.56, 0.18), Vector3.new(0, 0, 1), 0.92, 0.62, C.Regulator, M.Steel)
  cylinder(parent, name .. " · vástago", body + Vector3.new(0, -0.12, 0.12), Vector3.new(0, 1, 0), 0.54, 0.22, C.Steel, M.Steel)

  for bolt = 0, 7 do
    local angle = math.pi * 2 * bolt / 8
    local bx = x + math.cos(angle) * 1.02
    local by = y + 1.25 + math.sin(angle) * 1.02
    cylinder(parent, name .. " · perno", Vector3.new(bx, by, z + 0.64), Vector3.new(0, 0, 1), 0.1, 0.12, C.Steel, M.Steel)
  end
end

local function addValve(parent, valveId, name, position, handleColor, handleRotation, handleOffset)
  cylinder(parent, name .. " · cuerpo", position, Vector3.new(0, 1, 0), 0.68, 0.92, C.RegulatorDark, M.Steel)
  cylinder(parent, name .. " · bonete", position + Vector3.new(0, 0.56, 0), Vector3.new(0, 1, 0), 0.38, 0.4, C.Steel, M.Steel)
  cylinder(parent, name .. " · vástago", position + Vector3.new(0, 0.9, 0), Vector3.new(0, 1, 0), 0.38, 0.13, C.Steel, M.Steel)
  local handle = box(parent, name .. " · mando", position + Vector3.new(0, handleOffset or 1.12, 0.12), Vector3.new(1.3, 0.12, 0.22), handleColor or C.Blue, Enum.Material.Metal, false)
  handle.CFrame = handle.CFrame * CFrame.Angles(0, 0, math.rad(handleRotation or 0))
  handle:SetAttribute("ValveId", valveId)
  handle:SetAttribute("ValveLabel", name)
  handle:SetAttribute("ValveOpen", valveId ~= "V3" and valveId ~= "V5" and valveId ~= "V6")
  if valveId == "V5" then handle:SetAttribute("ValveAngle", 0) end
  local prompt = Instance.new("ProximityPrompt")
  prompt.Name = "ValvePrompt"
  prompt.ActionText = "Cerrar"
  prompt.ObjectText = name
  prompt.KeyboardKeyCode = Enum.KeyCode.E
  prompt.HoldDuration = 0.25
  prompt.MaxActivationDistance = 7
  prompt.RequiresLineOfSight = false
  prompt.Parent = handle
  return handle
end

local function addTank(parent, tankNumber, x)
  local tankZ = -19.0
  local center = Vector3.new(x, 4.05, tankZ)
  cylinder(parent, "Tanque " .. tankNumber .. " · cuerpo", center, Vector3.new(1, 0, 0), 15.4, 6.0, C.Tank, M.Tank)
  cylinder(parent, "Tanque " .. tankNumber .. " · tapa exterior", center + Vector3.new(-7.55, 0, 0), Vector3.new(1, 0, 0), 0.36, 5.9, C.Tank, M.Tank)
  cylinder(parent, "Tanque " .. tankNumber .. " · tapa exterior", center + Vector3.new(7.55, 0, 0), Vector3.new(1, 0, 0), 0.36, 5.9, C.Tank, M.Tank)

  for _, dx in {-4.7, 4.7} do
    box(parent, "Zapata de tanque " .. tankNumber, Vector3.new(x + dx, 0.28, tankZ), Vector3.new(3.2, 0.48, 3.9), C.Concrete, M.Concrete)
    box(parent, "Apoyo de tanque " .. tankNumber, Vector3.new(x + dx, 0.72, tankZ), Vector3.new(1.55, 0.42, 3.05), C.Steel, M.Steel)
    box(parent, "Silla de tanque " .. tankNumber, Vector3.new(x + dx, 1.04, tankZ), Vector3.new(2.0, 0.22, 3.3), C.RegulatorDark, M.Steel)
  end

  local label = box(parent, "Placa de capacidad " .. tankNumber, Vector3.new(x, 4.05, tankZ + 3.06), Vector3.new(4.4, 1.28, 0.08), C.Tank, Enum.Material.SmoothPlastic, false)
  surfaceText(label, "GLP\nCAPACIDAD: 2.000 GALONES", Enum.NormalId.Back, Color3.fromRGB(174, 150, 23))

  cylinder(parent, "Boca de tanque " .. tankNumber, Vector3.new(x, 7.2, tankZ), Vector3.new(0, 1, 0), 0.42, 0.68, C.Steel, M.Steel)
  cylinder(parent, "Válvula de tanque " .. tankNumber, Vector3.new(x, 7.5, tankZ), Vector3.new(0, 1, 0), 0.24, 0.82, C.RegulatorDark, M.Steel)
end

local function addTankInfo(parent)
  local anchor = box(parent, "Punto de información de tanques", Vector3.new(0, 8.1, -19), Vector3.new(0.1, 0.1, 0.1), C.Black, Enum.Material.SmoothPlastic, false)
  anchor.Transparency = 1
  anchor.CastShadow = false

  local info = Instance.new("BillboardGui")
  info.Name = "TanquesInfo"
  info.Adornee = anchor
  info.Size = UDim2.fromOffset(224, 62)
  info.StudsOffset = Vector3.new(0, 0.75, 0)
  info.MaxDistance = 16
  info.AlwaysOnTop = true
  info.Parent = anchor

  local card = Instance.new("Frame")
  card.Size = UDim2.fromScale(1, 1)
  card.BackgroundColor3 = Color3.fromRGB(15, 25, 31)
  card.BackgroundTransparency = 0.08
  card.Parent = info
  local corner = Instance.new("UICorner")
  corner.CornerRadius = UDim.new(0, 9)
  corner.Parent = card

  local heading = Instance.new("TextLabel")
  heading.BackgroundTransparency = 1
  heading.Position = UDim2.fromOffset(9, 5)
  heading.Size = UDim2.new(1, -18, 0, 18)
  heading.Font = Enum.Font.GothamBold
  heading.Text = "TANQUES DE GLP"
  heading.TextColor3 = Color3.fromRGB(244, 181, 57)
  heading.TextSize = 11
  heading.TextXAlignment = Enum.TextXAlignment.Left
  heading.Parent = card

  local description = Instance.new("TextLabel")
  description.BackgroundTransparency = 1
  description.Position = UDim2.fromOffset(9, 24)
  description.Size = UDim2.new(1, -18, 1, -28)
  description.Font = Enum.Font.Gotham
  description.Text = "Almacenan GLP y alimentan el separador."
  description.TextColor3 = Color3.fromRGB(235, 243, 245)
  description.TextSize = 9
  description.TextWrapped = true
  description.TextXAlignment = Enum.TextXAlignment.Left
  description.Parent = card
end

local function buildGround(model)
  box(model, "Plataforma de concreto", Vector3.new(0, -0.12, 0), Vector3.new(54, 0.45, 49), C.Concrete, M.Concrete)
  box(model, "Patio de grava", Vector3.new(0, -0.08, 0), Vector3.new(120, 0.2, 110), C.Gravel, M.Gravel)
  box(model, "Losa de la estación", Vector3.new(0, 0.22, 0), Vector3.new(48, 0.25, 15), Color3.fromRGB(170, 172, 164), M.Concrete)
end

local function buildShelter(model)
  for _, x in {-23, 23} do
    for _, z in {-15, 15} do
      box(model, "Columna de cubierta", Vector3.new(x, 7.4, z), Vector3.new(0.65, 14.8, 0.65), C.Roof, M.Steel)
    end
  end

  box(model, "Viga frontal", Vector3.new(0, 14.6, 15), Vector3.new(46.5, 0.52, 0.52), C.Roof, M.Steel)
  box(model, "Viga posterior", Vector3.new(0, 14.6, -15), Vector3.new(46.5, 0.52, 0.52), C.Roof, M.Steel)
  box(model, "Cubierta", Vector3.new(0, 15.15, 0), Vector3.new(48, 0.55, 32), C.Roof, M.Roof)

  for z = -15, 15, 1.4 do
    box(model, "Nervadura de cubierta", Vector3.new(0, 15.46, z), Vector3.new(48, 0.06, 0.08), C.RoofRib, M.Roof, false)
  end

  for x = -23, 23, 4.6 do
    box(model, "Correa de cubierta", Vector3.new(x, 14.83, 0), Vector3.new(0.18, 0.32, 31), C.Support, M.Steel, false)
  end

  addSign(model, "Señal de EPP", Vector3.new(0, 14.0, 15.32), Vector3.new(2.8, 1.9, 0.12), "EPP\nOBLIGATORIO", Color3.fromRGB(34, 111, 156), Color3.new(1, 1, 1))
end

local function buildPerimeter(model)
  box(model, "Muro posterior", Vector3.new(0, 2.0, -27), Vector3.new(94, 4, 0.75), C.Brick, M.Brick)
  box(model, "Muro lateral izquierdo", Vector3.new(-46.5, 2.0, -1), Vector3.new(0.75, 4, 52), C.Brick, M.Brick)
  box(model, "Muro lateral derecho", Vector3.new(46.5, 2.0, -1), Vector3.new(0.75, 4, 52), C.Brick, M.Brick)

  for x = -46, 46, 6 do
    box(model, "Poste de malla posterior", Vector3.new(x, 7.7, -27), Vector3.new(0.18, 7.5, 0.18), C.Steel, M.Steel, false)
  end
  for _, side in {-1, 1} do
    for z = -25, 23, 6 do
      box(model, "Poste de malla lateral", Vector3.new(side * 46.5, 7.7, z), Vector3.new(0.18, 7.5, 0.18), C.Steel, M.Steel, false)
    end
  end

  for y = 4.2, 11.1, 0.85 do
    box(model, "Alambre horizontal posterior", Vector3.new(0, y, -27), Vector3.new(92, 0.035, 0.035), C.RegulatorDark, M.Steel, false)
    for _, side in {-1, 1} do
      box(model, "Alambre horizontal lateral", Vector3.new(side * 46.5, y, -1), Vector3.new(0.035, 0.035, 52), C.RegulatorDark, M.Steel, false)
    end
  end

  for x = -45, 45, 1.4 do
    box(model, "Malla vertical posterior", Vector3.new(x, 7.7, -27), Vector3.new(0.025, 7.1, 0.025), C.RegulatorDark, M.Steel, false)
  end
  for _, side in {-1, 1} do
    for z = -25, 23, 1.4 do
      box(model, "Malla vertical lateral", Vector3.new(side * 46.5, 7.7, z), Vector3.new(0.025, 7.1, 0.025), C.RegulatorDark, M.Steel, false)
    end
  end
end

local function buildStation(model)
  local pipeY = 4.05
  local pipeZ = 2.5
  local bypassZ = -0.45

  for _, x in {-19, -10, 0, 10, 19} do
    for _, z in {-4.4, 4.4} do
      box(model, "Pata de bastidor", Vector3.new(x, 2.65, z), Vector3.new(0.42, 4.0, 0.42), C.Yellow, M.Steel)
      box(model, "Placa de apoyo", Vector3.new(x, 0.38, z), Vector3.new(1.05, 0.55, 1.05), C.Yellow, M.Steel)
    end
  end

  cylinder(model, "Separador vertical", Vector3.new(-12.5, 2.75, pipeZ), Vector3.new(0, 1, 0), 4.7, 1.75, C.Yellow, M.Steel)
  cylinder(model, "Tapa superior del separador", Vector3.new(-12.5, 5.15, pipeZ), Vector3.new(0, 1, 0), 0.35, 1.75, C.Yellow, M.Steel)
  cylinder(model, "Brida inferior del separador", Vector3.new(-12.5, 0.48, pipeZ), Vector3.new(0, 1, 0), 0.16, 2.05, C.Yellow, M.Steel)
  cylinder(model, "Tapa de drenaje del separador", Vector3.new(-12.5, 0.34, pipeZ), Vector3.new(0, 1, 0), 0.16, 1.45, C.RegulatorDark, M.Steel)
  pipe(model, "Drenaje de líquidos pesados", Vector3.new(-12.5, 0.28, pipeZ), Vector3.new(-12.5, 0.16, pipeZ), 0.24, C.Yellow)
  addSeparatorWindow(model)

  pipe(model, "Entrada a separador", Vector3.new(-14.8, pipeY, pipeZ), Vector3.new(-12.5, pipeY, pipeZ), 0.52, C.Yellow)
  pipe(model, "Línea principal", Vector3.new(-12.5, pipeY, pipeZ), Vector3.new(20.0, pipeY, pipeZ), 0.55, C.Yellow)

  for _, x in {-12.1, -10.1, -7.6, -4.5, -0.4, 3.8, 7.7, 11.0, 13.5, 16.3, 18.2, 19.6} do
    addFlange(model, x, pipeY, pipeZ, 0.42)
  end

  for _, x in {-11.0, -7.0, -1.7, 5.6, 11.8, 15.1, 18.8} do
    box(model, "Soporte de tubería", Vector3.new(x, 2.55, pipeZ), Vector3.new(0.24, 2.9, 0.24), C.Yellow, M.Steel)
    box(model, "Abrazadera de tubería", Vector3.new(x, 3.9, pipeZ), Vector3.new(0.72, 0.14, 0.72), C.Steel, M.Steel)
  end

  addRegulator(model, "R1 · Trabajador", -4.5, pipeY, pipeZ)
  addRegulator(model, "R2 · Monitor", 3.8, pipeY, pipeZ)
  addSign(model, "Placa trabajador", Vector3.new(-4.5, 5.3, 3.2), Vector3.new(2.0, 0.34, 0.08), "R1 · TRABAJADOR", C.RegulatorDark, Color3.new(1, 1, 1))
  addSign(model, "Placa monitor", Vector3.new(3.8, 5.3, 3.2), Vector3.new(2.0, 0.34, 0.08), "R2 · MONITOR", C.RegulatorDark, Color3.new(1, 1, 1))

  for _, gauge in {
    {id = "P1", title = "P1 · SEPARADOR · 250 PSI MAX", x = -10.7, value = 220},
    {id = "P2", title = "P2 · SALIDA R1 · OBJ. 20 PSI", x = -0.4, value = 20},
    {id = "P3", title = "P3 · SALIDA R2 · OBJ. 20 PSI", x = 7.7, value = 20},
  } do
    pipe(model, "Toma de presión " .. gauge.id, Vector3.new(gauge.x, pipeY, pipeZ), Vector3.new(gauge.x, 4.93, 3.55), 0.11, C.Steel)
    addGauge(model, gauge.id, gauge.title, Vector3.new(gauge.x, 5.62, 3.55), 250, gauge.value)
  end

  local bypassStartX = -9.5
  local bypassEndX = 13.5
  local bypassValveX = 1.0
  addValve(model, "V1", "V1 · Alimentación del separador", Vector3.new(-14.8, pipeY - 0.4, 1.0), C.Blue, 0)
  addValve(model, "V2", "V2 · Aislamiento de línea 1", Vector3.new(-7.6, pipeY, pipeZ), C.Blue, 0)
  addValve(model, "V3", "V3 · Emergencia · salida al municipio", Vector3.new(16.3, pipeY, pipeZ), C.Blue, 0)

  local reliefPosition = Vector3.new(-12.5, 4.95, pipeZ)
  pipe(model, "Toma de alivio del separador", Vector3.new(-12.5, 4.55, pipeZ), Vector3.new(-12.5, 4.95, pipeZ), 0.25, C.Yellow)
  addValve(model, "V6", "Alivio de sobrepresión · 250 PSI", reliefPosition, C.Blue, 90)
  pipe(model, "Descarga de alivio · tramo lateral", Vector3.new(-12.5, 5.48, pipeZ), Vector3.new(-11.4, 5.48, pipeZ), 0.28, C.Steel)
  pipe(model, "Descarga de alivio · salida elevada", Vector3.new(-11.4, 5.48, pipeZ), Vector3.new(-11.4, 5.95, pipeZ), 0.28, C.Steel)

  pipe(model, "Derivación bypass izquierda", Vector3.new(bypassStartX, pipeY, pipeZ), Vector3.new(bypassStartX, pipeY, bypassZ), 0.34, C.Yellow)
  pipe(model, "Línea 2 · bypass posterior", Vector3.new(bypassStartX, pipeY, bypassZ), Vector3.new(bypassEndX, pipeY, bypassZ), 0.34, C.Yellow)
  pipe(model, "Derivación bypass derecha", Vector3.new(bypassEndX, pipeY, bypassZ), Vector3.new(bypassEndX, pipeY, pipeZ), 0.34, C.Yellow)
  addValve(model, "V5", "V5 · Válvula giratoria bypass", Vector3.new(bypassValveX, pipeY, bypassZ), C.Blue, 0)

  local bypassGaugeX = 9.5
  pipe(model, "Toma de presión P4 bypass · subida", Vector3.new(bypassGaugeX, pipeY, bypassZ), Vector3.new(bypassGaugeX, 4.93, bypassZ), 0.11, C.Steel)
  pipe(model, "Toma de presión P4 bypass · brazo", Vector3.new(bypassGaugeX, 4.93, bypassZ), Vector3.new(bypassGaugeX, 4.93, 0.85), 0.11, C.Steel)
  addGauge(model, "P4", "P4 · BYPASS · 90° = 20 PSI", Vector3.new(bypassGaugeX, 5.62, 0.85), 250, 0)

  for _, x in {-5.3, -1.5, 4.7, 10.8} do
    box(model, "Soporte de tubería bypass", Vector3.new(x, 2.5, bypassZ), Vector3.new(0.22, 3.0, 0.22), C.Yellow, M.Steel)
    box(model, "Abrazadera de bypass", Vector3.new(x, 3.92, bypassZ), Vector3.new(0.68, 0.14, 0.68), C.Steel, M.Steel)
  end

  cylinder(model, "Medidor de salida", Vector3.new(18.0, pipeY, pipeZ), Vector3.new(0, 0, 1), 0.72, 1.25, C.RegulatorDark, M.Steel)
  box(model, "Gabinete de control", Vector3.new(16.2, 6.4, 4.15), Vector3.new(1.5, 1.8, 0.22), C.Steel, M.Steel)
  addSign(model, "Rótulo de control", Vector3.new(16.2, 6.4, 4.29), Vector3.new(1.2, 0.75, 0.05), "CONTROL\nGLP", C.RegulatorDark, Color3.new(1, 1, 1))
  pipe(model, "Conduit de control", Vector3.new(16.2, 5.45, 4.1), Vector3.new(16.2, 4.7, 3.3), 0.09, C.Steel)

  pipe(model, "Bajada de salida al municipio", Vector3.new(20.0, pipeY, pipeZ), Vector3.new(20.0, -0.85, pipeZ), 0.52, C.Yellow)
  cylinder(model, "Collar de entrada a red enterrada", Vector3.new(20.0, 0.12, pipeZ), Vector3.new(0, 1, 0), 0.14, 0.88, C.Steel, M.Steel)
  pipe(model, "Tramo enterrado hacia el municipio", Vector3.new(20.0, -0.85, pipeZ), Vector3.new(24.0, -0.85, pipeZ), 0.46, C.Yellow)

  addTank(model, 1, -10.2)
  addTank(model, 2, 10.2)
  addTankInfo(model)

  for _, x in {-10.2, 10.2} do
    pipe(model, "Salida de tanque a colector", Vector3.new(x, 3.65, -16.0), Vector3.new(x, 3.65, -15.2), 0.34, C.Yellow)
    cylinder(model, "Boquilla lateral de tanque", Vector3.new(x, 3.65, -15.78), Vector3.new(0, 0, 1), 0.75, 0.58, C.Yellow, M.Steel)
  end
  pipe(model, "Colector de tanques", Vector3.new(-10.2, 3.65, -15.2), Vector3.new(10.2, 3.65, -15.2), 0.38, C.Yellow)
  pipe(model, "Alimentación de tanques al separador · tramo transversal", Vector3.new(-10.2, 3.65, -15.2), Vector3.new(-14.8, 3.65, -15.2), 0.38, C.Yellow)
  pipe(model, "Alimentación de tanques al separador · tramo longitudinal", Vector3.new(-14.8, 3.65, -15.2), Vector3.new(-14.8, 3.65, 2.5), 0.38, C.Yellow)
  pipe(model, "Subida a entrada del separador", Vector3.new(-14.8, 3.65, 2.5), Vector3.new(-14.8, pipeY, 2.5), 0.38, C.Yellow)

  local nameplate = box(model, "Placa de estación", Vector3.new(0, 1.25, 4.85), Vector3.new(4.8, 0.9, 0.08), C.Black, Enum.Material.SmoothPlastic, false)
  surfaceText(nameplate, "GLP · ESTACIÓN DE REGULACIÓN", Enum.NormalId.Back, Color3.new(1, 1, 1))
end

local function buildDetails(model)
  for i = 1, 24 do
    local x = -38 + i * 3.2
    local height = 1.8 + (i % 5) * 0.42
    local blade = box(model, "Vegetación", Vector3.new(x, height * 0.5, -30.5), Vector3.new(0.16, height, 0.16), C.Grass, M.Grass, false)
    blade.CFrame = blade.CFrame * CFrame.Angles(0, 0, math.rad((i % 3 - 1) * 8))
  end

  local spawn = Instance.new("SpawnLocation")
  spawn.Name = Config.SpawnName
  spawn.Size = Vector3.new(5, 0.25, 5)
  spawn.CFrame = CFrame.new(0, 0.58, 12.3)
  spawn.Anchored = true
  spawn.CanCollide = true
  spawn.Neutral = true
  spawn.Transparency = 1
  spawn.Duration = 0
  spawn.Parent = model

  local spawnMark = box(model, "Marcador de inicio", Vector3.new(0, 0.385, 12.3), Vector3.new(5.4, 0.08, 5.4), C.Blue, Enum.Material.SmoothPlastic, false)
  spawnMark.Transparency = 0.25

  local lamp = box(model, "Lámpara de cubierta", Vector3.new(0, 14.35, 0), Vector3.new(1.1, 0.16, 1.1), Color3.fromRGB(229, 229, 209), Enum.Material.Neon, false)
  local light = Instance.new("PointLight")
  light.Color = Color3.fromRGB(255, 228, 174)
  light.Range = 32
  light.Brightness = 0.65
  light.Parent = lamp
end

function FacilityBuilder.Build()
  local existing = Workspace:FindFirstChild(Config.ModelName)
  if existing then
    if existing:GetAttribute(Config.GeneratedAttribute) then
      existing:Destroy()
    else
      warn("No se reconstruyó la escena: Workspace." .. Config.ModelName .. " ya existe y no pertenece al generador GLP.")
      return nil
    end
  end

  local model = Instance.new("Model")
  model.Name = Config.ModelName
  model:SetAttribute(Config.GeneratedAttribute, true)
  model.Parent = Workspace

  buildGround(model)
  buildPerimeter(model)
  buildShelter(model)
  buildStation(model)
  buildDetails(model)

  return model
end

return FacilityBuilder
