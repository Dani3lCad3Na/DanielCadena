local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local FacilityBuilder = require(script.Parent:WaitForChild("FacilityBuilder"))
local SimulationService = require(script.Parent:WaitForChild("SimulationService"))

local facility = FacilityBuilder.Build()
if not facility then
  warn("La escena GLP no se construyó porque ya existe un modelo con el nombre reservado.")
  return
end
local spawnPoint = facility:WaitForChild("OperatorSpawn")
SimulationService.Start(facility)

local function placeCharacter(character)
  local root = character:WaitForChild("HumanoidRootPart", 10)
  if root then
    root.CFrame = spawnPoint.CFrame * CFrame.new(0, 3, 0)
  end
end

local function connectPlayer(player)
  player.CharacterAdded:Connect(placeCharacter)
  if player.Character then
    task.defer(placeCharacter, player.Character)
  end
end

for _, player in Players:GetPlayers() do
  connectPlayer(player)
end

Players.PlayerAdded:Connect(connectPlayer)

Workspace:SetAttribute("GLPFacilityReady", true)
