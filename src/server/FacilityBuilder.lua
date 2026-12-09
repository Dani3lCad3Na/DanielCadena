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

local function addGauge(parent, name, position, reading)
  local faceNormal = Vector3.new(0, 0, 1)
  cylinder(parent, name .. " · carcasa", position, faceNormal, 0.42, 1.38, C.RegulatorDark, M.Steel)
  cylinder(parent, name .. " · aro", position + faceNormal * 0.23, faceNormal, 0.09, 1.24, C.Steel, M.Steel)
  local face = cylinder(parent, name .. " · esfera", position + faceNormal * 0.285, faceNormal, 0.035, 1.08, C.GaugeFace, Enum.Material.SmoothPlastic, false)

  local gui = Instance.new("SurfaceGui")
  gui.Name = "Dial"
  gui:SetAttribute("GaugeId", name)
  gui.Face = Enum.NormalId.Right
  gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
  gui.PixelsPerStud = 180
  gui.LightInfluence = 0.05
  gui.Parent = face

  local title = Instance.new("TextLabel")
  title.BackgroundTransparency = 1
  title.Position = UDim2.fromScale(0.12, 0.08)
  title.Size = UDim2.fromScale(0.76, 0.16)
  title.Font = Enum.Font.GothamBold
  title.Text = name .. " · PSI"
  title.TextColor3 = C.RegulatorDark
  title.TextScaled = true
  title.Parent = gui

  local scale = Instance.new("TextLabel")
  scale.BackgroundTransparency = 1
  scale.Position = UDim2.fromScale(0.1, 0.28)
  scale.Size = UDim2.fromScale(0.8, 0.28)
  scale.Font = Enum.Font.GothamMedium
  scale.Text = "0     50    100"
  scale.TextColor3 = C.RegulatorDark
  scale.TextScaled = true
  scale.Parent = gui

  local pointer = Instance.new("Frame")
  pointer.Name = "Needle"
  pointer.AnchorPoint = Vector2.new(0, 0.5)
  pointer.Position = UDim2.fromScale(0.49, 0.63)
  pointer.Size = UDim2.fromScale(0.32, 0.025)
  pointer.Rotation = 0
  pointer.BorderSizePixel = 0
  pointer.BackgroundColor3 = C.Black
  pointer.Parent = gui

  local value = Instance.new("TextLabel")
  value.Name = "Reading"
  value.BackgroundTransparency = 1
  value.Position = UDim2.fromScale(0.2, 0.67)
  value.Size = UDim2.fromScale(0.6, 0.19)
  value.Font = Enum.Font.GothamBold
  value.Text = tostring(reading or 0)
  value.TextColor3 = C.RegulatorDark
  value.TextScaled = true
  value.Parent = gui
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

local function addValve(parent, valveId, name, position, handleColor, handleRotation)
  cylinder(parent, name .. " · cuerpo", position, Vector3.new(0, 1, 0), 0.68, 0.92, C.RegulatorDark, M.Steel)
  cylinder(parent, name .. " · bonete", position + Vector3.new(0, 0.56, 0), Vector3.new(0, 1, 0), 0.38, 0.4, C.Steel, M.Steel)
  cylinder(parent, name .. " · vástago", position + Vector3.new(0, 0.9, 0), Vector3.new(0, 1, 0), 0.38, 0.13, C.Steel, M.Steel)
  local handle = box(parent, name .. " · mando", position + Vector3.new(0, 1.12, 0.12), Vector3.new(1.3, 0.12, 0.22), handleColor or C.Blue, Enum.Material.Metal, false)
  handle.CFrame = handle.CFrame * CFrame.Angles(0, 0, math.rad(handleRotation or 0))
  handle:SetAttribute("ValveId", valveId)
  handle:SetAttribute("ValveLabel", name)
  handle:SetAttribute("ValveOpen", valveId ~= "V3" and valveId ~= "V4")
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
  local center = Vector3.new(x, 3.55, tankZ)
  cylinder(parent, "Tanque " .. tankNumber .. " · cuerpo", center, Vector3.new(1, 0, 0), 12.6, 4.6, C.Tank, M.Tank)
  cylinder(parent, "Tanque " .. tankNumber .. " · tapa exterior", center + Vector3.new(-6.15, 0, 0), Vector3.new(1, 0, 0), 0.34, 4.52, C.Tank, M.Tank)
  cylinder(parent, "Tanque " .. tankNumber .. " · tapa exterior", center + Vector3.new(6.15, 0, 0), Vector3.new(1, 0, 0), 0.34, 4.52, C.Tank, M.Tank)

  for _, dx in {-3.25, 3.25} do
    box(parent, "Zapata de tanque " .. tankNumber, Vector3.new(x + dx, 0.28, tankZ), Vector3.new(2.6, 0.48, 3.4), C.Concrete, M.Concrete)
    box(parent, "Apoyo de tanque " .. tankNumber, Vector3.new(x + dx, 0.9, tankZ), Vector3.new(1.25, 0.78, 2.55), C.Steel, M.Steel)
    box(parent, "Silla de tanque " .. tankNumber, Vector3.new(x + dx, 1.32, tankZ), Vector3.new(1.65, 0.18, 2.8), C.RegulatorDark, M.Steel)
  end

  local label = box(parent, "Placa de capacidad " .. tankNumber, Vector3.new(x, 3.55, tankZ + 2.34), Vector3.new(3.8, 1.1, 0.08), C.Tank, Enum.Material.SmoothPlastic, false)
  surfaceText(label, "GLP\nCAPACIDAD: 2.000 GALONES", Enum.NormalId.Back, Color3.fromRGB(174, 150, 23))

  cylinder(parent, "Boca de tanque " .. tankNumber, Vector3.new(x, 5.95, tankZ), Vector3.new(0, 1, 0), 0.42, 0.58, C.Steel, M.Steel)
  cylinder(parent, "Válvula de tanque " .. tankNumber, Vector3.new(x, 6.25, tankZ), Vector3.new(0, 1, 0), 0.24, 0.72, C.RegulatorDark, M.Steel)
end

local function buildGround(model)
  box(model, "Plataforma de concreto", Vector3.new(0, -0.12, 0), Vector3.new(54, 0.45, 49), C.Concrete, M.Concrete)
  box(model, "Patio de grava", Vector3.new(0, -0.08, 0), Vector3.new(120, 0.2, 110), C.Gravel, M.Gravel)
  box(model, "Losa de la estación", Vector3.new(0, 0.22, 0), Vector3.new(31, 0.25, 15), Color3.fromRGB(170, 172, 164), M.Concrete)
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

  for _, z in {-4.4, 4.4} do
    box(model, "Larguero inferior", Vector3.new(0, 0.8, z), Vector3.new(25, 0.55, 0.55), C.Yellow, M.Steel)
    box(model, "Larguero superior", Vector3.new(0, 4.65, z), Vector3.new(24, 0.32, 0.32), C.Yellow, M.Steel)
  end
  for _, x in {-11.5, -6, 0, 6.5, 11.5} do
    for _, z in {-4.4, 4.4} do
      box(model, "Pata de bastidor", Vector3.new(x, 2.75, z), Vector3.new(0.42, 3.9, 0.42), C.Yellow, M.Steel)
    end
  end
  for _, x in {-11.5, 11.5} do
    box(model, "Travesaño inferior", Vector3.new(x, 1.0, 0), Vector3.new(0.45, 0.45, 8.8), C.Yellow, M.Steel)
  end

  cylinder(model, "Separador vertical", Vector3.new(-12.5, 2.75, pipeZ), Vector3.new(0, 1, 0), 4.7, 1.75, C.Yellow, M.Steel)
  cylinder(model, "Tapa superior del separador", Vector3.new(-12.5, 5.15, pipeZ), Vector3.new(0, 1, 0), 0.35, 1.75, C.Yellow, M.Steel)
  pipe(model, "Entrada a separador", Vector3.new(-16.4, pipeY, pipeZ), Vector3.new(-12.5, pipeY, pipeZ), 0.52, C.Yellow)
  pipe(model, "Línea principal", Vector3.new(-12.5, pipeY, pipeZ), Vector3.new(12.8, pipeY, pipeZ), 0.55, C.Yellow)
  pipe(model, "Salida de estación", Vector3.new(12.8, pipeY, pipeZ), Vector3.new(16.2, pipeY, pipeZ), 0.52, C.Yellow)

  for _, x in {-15.7, -11.5, -8.6, -5.3, -1.7, 2.0, 5.2, 8.0, 11.5, 13.2, 15.4} do
    addFlange(model, x, pipeY, pipeZ, 0.42)
  end

  for _, x in {-10, -6, -1, 4.2, 9.4, 12.4} do
    box(model, "Soporte de tubería", Vector3.new(x, 2.55, pipeZ), Vector3.new(0.24, 2.9, 0.24), C.Yellow, M.Steel)
    box(model, "Abrazadera de tubería", Vector3.new(x, 3.9, pipeZ), Vector3.new(0.72, 0.14, 0.72), C.Steel, M.Steel)
  end

  addRegulator(model, "Regulador 1", -4.5, pipeY, pipeZ)
  addRegulator(model, "Regulador 2", 2.1, pipeY, pipeZ)
  pipe(model, "Toma de presión M1", Vector3.new(-7.5, pipeY, pipeZ), Vector3.new(-7.5, 4.95, 3.55), 0.11, C.Steel)
  pipe(model, "Toma de presión M2", Vector3.new(5.1, pipeY, pipeZ), Vector3.new(5.1, 4.95, 3.55), 0.11, C.Steel)
  addGauge(model, "M1", Vector3.new(-7.5, 5.62, 3.55), 89.9)
  addGauge(model, "M2", Vector3.new(5.1, 5.62, 3.55), 36.3)

  addValve(model, "V1", "V1 · Entrada", Vector3.new(-9.5, pipeY, pipeZ), C.Blue, 0)
  addValve(model, "V2", "V2 · Salida", Vector3.new(9.8, pipeY, pipeZ), C.Blue, -12)

  pipe(model, "Ramal de alivio vertical", Vector3.new(6.2, pipeY, pipeZ), Vector3.new(6.2, 7.7, pipeZ), 0.26, C.Yellow)
  addFlange(model, 6.2, 6.5, pipeZ, 0.28)
  addValve(model, "V3", "Válvula de alivio", Vector3.new(6.2, 7.4, pipeZ), C.Blue, 90)
  cylinder(model, "Descarga de alivio", Vector3.new(6.2, 8.0, pipeZ), Vector3.new(0, 1, 0), 0.3, 0.42, C.Steel, M.Steel)

  pipe(model, "Derivación bypass izquierda", Vector3.new(-5.9, pipeY, pipeZ), Vector3.new(-5.9, 2.35, pipeZ), 0.3, C.Yellow)
  pipe(model, "Línea bypass", Vector3.new(-5.9, 2.35, pipeZ), Vector3.new(6.0, 2.35, pipeZ), 0.3, C.Yellow)
  pipe(model, "Derivación bypass derecha", Vector3.new(6.0, 2.35, pipeZ), Vector3.new(6.0, pipeY, pipeZ), 0.3, C.Yellow)
  addValve(model, "V4", "Válvula bypass", Vector3.new(0.1, 2.35, pipeZ), C.Blue, 0)

  cylinder(model, "Medidor de salida", Vector3.new(14.0, 4.05, 2.5), Vector3.new(0, 0, 1), 0.72, 1.25, C.RegulatorDark, M.Steel)
  box(model, "Gabinete de control", Vector3.new(11.4, 6.4, 4.15), Vector3.new(1.5, 1.8, 0.22), C.Steel, M.Steel)
  addSign(model, "Rótulo de control", Vector3.new(11.4, 6.4, 4.29), Vector3.new(1.2, 0.75, 0.05), "CONTROL\nGLP", C.RegulatorDark, Color3.new(1, 1, 1))
  pipe(model, "Conduit de control", Vector3.new(11.4, 5.45, 4.1), Vector3.new(11.4, 4.7, 3.3), 0.09, C.Steel)

  addTank(model, 1, -7.4)
  addTank(model, 2, 7.4)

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
