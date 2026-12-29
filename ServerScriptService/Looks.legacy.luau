local Lighting = game:GetService("Lighting")
local V, RGB = Vector3.new, Color3.fromRGB
local BRASS = RGB(140,105,50)

Lighting.Ambient = RGB(2,3,5)
Lighting.EnvironmentDiffuseScale = 0.2
Lighting.EnvironmentSpecularScale = 0.6
local bloom = Instance.new("BloomEffect", Lighting)
bloom.Intensity, bloom.Threshold = 0.5, 1.2
local grade = Instance.new("ColorCorrectionEffect", Lighting)
grade.Contrast, grade.Saturation = 0.15, -0.15

local function deco(size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Shape = shape or Enum.PartType.Block
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material
	p.Anchored, p.CanCollide, p.CanQuery = true, false, false
	p.Parent = workspace
end
local function ball(d, pos, color, material)
	deco(V(d,d,d), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

task.wait(1) -- let the shack and Diver build first

for _, p in workspace:GetChildren() do
	if not p:IsA("Part") then continue end
	if p.Material == Enum.Material.WoodPlanks then p.Material = Enum.Material.Wood end
	if p.Size == V(4.5,5,2) or p.Size == V(1.2,0.8,3) then p.Color = RGB(30,48,42) end
end

-- the Diver's gear
local metal, rust = Enum.Material.Metal, Enum.Material.CorrodedMetal
local flatDisc = CFrame.Angles(0,0,math.rad(90))
local faceDisc = CFrame.Angles(0,math.rad(90),0)
deco(V(0.2,1.8,1.8), CFrame.new(0,7.3,-6.52) * faceDisc, BRASS, rust, Enum.PartType.Cylinder)
for i = 1, 12 do
	local a = i/12 * math.pi*2
	ball(0.17, V(math.cos(a)*0.8, 7.3+math.sin(a)*0.8, -6.38), BRASS, metal)
end
for _, x in {-0.25,0.25} do deco(V(0.07,1.25,0.07), CFrame.new(x,7.3,-6.2), BRASS, metal) end
deco(V(0.5,3.6,3.6), CFrame.new(0,5.9,-8) * flatDisc, BRASS, rust, Enum.PartType.Cylinder)
local rng = Random.new(7)
for _, s in {-1,1} do
	ball(1.9, V(s*2.2,5.6,-8), RGB(90,75,50), rust)
	ball(1.1, V(s*3.6,4.2,-5), RGB(35,30,24), Enum.Material.Leather)
	for i = 0, 14 do -- air hoses
		local t = i/14
		ball(0.35, V(s*(1.4 + math.sin(t*math.pi)*1.6), 7.2 - t*3.5, -8.4 - t), RGB(20,18,16), Enum.Material.Rubber)
	end
	for i = 1, 12 do -- barnacles
		ball(rng:NextNumber(0.15,0.4), V(s*rng:NextNumber(1.4,2.9), rng:NextNumber(5.4,6.5), rng:NextNumber(-7.6,-7.1)), RGB(170,165,140), Enum.Material.Slate)
	end
	for i = 1, 4 do -- kelp
		local len = rng:NextNumber(1.2,3)
		deco(V(0.22,len,0.05), CFrame.new(s*(0.5+i*0.4), 5.7-len/2, -6.9) * CFrame.Angles(0,0,rng:NextNumber(-0.2,0.2)), RGB(30,70,35), Enum.Material.Grass)
	end
end

-- dim, flickering lamp
while task.wait(0.12) do
	for _, d in workspace:GetDescendants() do
		if d:IsA("PointLight") then
			d.Shadows, d.Brightness = true, 0.3 + math.noise(os.clock()*3)*0.1
		end
	end
end