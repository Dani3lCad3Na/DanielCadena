local Config = {}

Config.ModelName = "GLPSimulator"
Config.GeneratedAttribute = "GLPGenerated"
Config.SpawnName = "OperatorSpawn"

Config.Colors = {
  Yellow = Color3.fromRGB(226, 166, 18),
  YellowLight = Color3.fromRGB(244, 190, 40),
  Regulator = Color3.fromRGB(83, 94, 96),
  RegulatorDark = Color3.fromRGB(48, 57, 60),
  Steel = Color3.fromRGB(119, 132, 136),
  GaugeFace = Color3.fromRGB(226, 225, 211),
  Tank = Color3.fromRGB(235, 239, 237),
  Roof = Color3.fromRGB(99, 48, 42),
  RoofRib = Color3.fromRGB(122, 61, 51),
  Support = Color3.fromRGB(68, 88, 78),
  Brick = Color3.fromRGB(155, 82, 58),
  Concrete = Color3.fromRGB(138, 143, 138),
  Gravel = Color3.fromRGB(79, 82, 74),
  Blue = Color3.fromRGB(38, 155, 205),
  Black = Color3.fromRGB(34, 40, 41),
  Grass = Color3.fromRGB(82, 105, 55),
}

Config.Materials = {
  Pipe = Enum.Material.Metal,
  Steel = Enum.Material.Metal,
  Tank = Enum.Material.SmoothPlastic,
  Roof = Enum.Material.Metal,
  Concrete = Enum.Material.Concrete,
  Gravel = Enum.Material.Pebble,
  Brick = Enum.Material.Brick,
  Grass = Enum.Material.Grass,
}

return Config
