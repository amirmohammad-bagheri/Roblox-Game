local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

for _, obj in workspace:GetChildren() do
	if obj.Name == "Baseplate" or obj:IsA("SpawnLocation") then obj:Destroy() end
end

Lighting.ClockTime = 0
Lighting.Brightness = 0
Lighting.Ambient = Color3.fromRGB(15, 25, 28)
Lighting.OutdoorAmbient = Color3.new(0, 0, 0)

local function part(size, pos, color, material, class)
	local p = Instance.new(class or "Part")
	p.Size, p.Position, p.Color = size, pos, color
	p.Material = material or Enum.Material.WoodPlanks
	p.Anchored = true
	p.Parent = workspace
	return p
end

local wood = Color3.fromRGB(70, 58, 45)
local dark = Color3.fromRGB(40, 33, 28)
local V = Vector3.new

-- room
part(V(24,1,24), V(0,0,0), dark)
part(V(24,1,24), V(0,13,0), dark)
part(V(1,12,24), V(-12,6.5,0), wood)
part(V(1,12,24), V(12,6.5,0), wood)
part(V(24,12,1), V(0,6.5,-12), wood)
part(V(24,12,1), V(0,6.5,12), wood)

-- table and stool
part(V(10,0.5,6), V(0,3.5,-3), wood)
for _, x in {-4.5, 4.5} do
	for _, z in {-5.5, -0.5} do
		part(V(0.6,2.8,0.6), V(x,1.85,z), dark)
	end
end
part(V(2.5,2,2.5), V(0,1.5,3), dark)

-- hanging lamp
part(V(0.2,4,0.2), V(0,10.5,-3), dark, Enum.Material.Metal)
local lamp = part(V(1.2,1.2,1.2), V(0,8,-3), Color3.fromRGB(120,255,200), Enum.Material.Neon)
local light = Instance.new("PointLight")
light.Color, light.Range, light.Brightness, light.Shadows = lamp.Color, 22, 1.5, true
light.Parent = lamp

-- shelf and crates
part(V(0.8,0.4,8), V(-11,6,-4), dark)
part(V(3,3,3), V(9,2,-9), wood)
part(V(2,2,2), V(9,4.5,-9), wood)

local spawnPoint = part(V(4,0.2,4), V(0,0.6,7), dark, nil, "SpawnLocation")
spawnPoint.Transparency = 1

local function setup(player)
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	player:LoadCharacter()
end
Players.PlayerAdded:Connect(setup)
for _, player in Players:GetPlayers() do setup(player) end
