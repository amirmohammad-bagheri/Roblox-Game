local player = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local Art = require(RS:WaitForChild("CardArt"))
local ui = RS:WaitForChild("UI")
local TS = game:GetService("TweenService")
local input = game:GetService("UserInputService")
local cam = workspace.CurrentCamera
local V = Vector3.new

local screen = Instance.new("ScreenGui")
screen.ResetOnSpawn, screen.IgnoreGuiInset = false, true
screen.Parent = player:WaitForChild("PlayerGui")
local speech = Instance.new("TextLabel", screen)
speech.Position, speech.Size = UDim2.fromScale(0.25,0.06), UDim2.fromScale(0.5,0.07)
speech.BackgroundColor3, speech.TextColor3 = Color3.fromRGB(215,200,160), Color3.new(0,0,0)
speech.Font, speech.TextScaled, speech.Visible = Enum.Font.Antique, true, false
local dark = Instance.new("Frame", screen)
dark.Size, dark.BackgroundColor3, dark.Visible, dark.ZIndex = UDim2.fromScale(1,1), Color3.new(0,0,0), false, 10
local free = Instance.new("TextButton", screen)
free.Size, free.Text, free.Modal, free.Visible = UDim2.new(), "", true, false

local views = {
	diver = CFrame.lookAt(V(0,7,0), V(0,7,-8)),
	top = CFrame.new(0,10,-2.7) * CFrame.Angles(-math.pi/2, 0, 0),
}
local active, cards, selected, mode, said = false, {}, nil, nil, 0

local held = Instance.new("Folder", cam)
local function glove()
	local p = Instance.new("Part", cam)
	p.Size, p.Color, p.Material = V(0.55,0.3,0.8), Color3.fromRGB(70,50,35), Enum.Material.Leather
	p.Anchored, p.CanCollide, p.CanQuery, p.Transparency = true, false, false, 1
	Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
	return p
end
local left, right = glove(), glove()

game:GetService("RunService").RenderStepped:Connect(function()
	if not active then return end
	input.MouseBehavior = Enum.MouseBehavior.Default
	if player.Character then
		for _, p in player.Character:GetDescendants() do
			if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
		end
	end
	for _, p in workspace:GetChildren() do
		if p:IsA("BasePart") and p.Position.X == 0 and p.Position.Z == -3 and p.Position.Y > 7 then
			p.LocalTransparencyModifier = 1
			p.CanCollide, p.CanQuery = false, false
		end
	end
	-- cards are real parts held in front of the camera, so light affects them
	local depth = 3.5
	local half = depth * math.tan(math.rad(cam.FieldOfView/2))
	for i, p in cards do
		local y = mode == "choose" and 0 or -half + 0.5 + (i == selected and 0.25 or 0)
		local pos = cam.CFrame:PointToWorldSpace(V((i - (#cards+1)/2)*0.88, y, -depth))
		p.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(-90), 0)
	end
	local show = #cards > 0 and mode ~= "choose"
	for side, g in {[-1] = left, [1] = right} do
		g.Transparency = show and 0 or 1
		g.CFrame = cam.CFrame * CFrame.new(side*#cards*0.44, -half + 0.1, -depth + 0.1)
	end
end)

input.InputBegan:Connect(function(key)
	if key.UserInputType ~= Enum.UserInputType.MouseButton1 and key.UserInputType ~= Enum.UserInputType.Touch then return end
	local m = input:GetMouseLocation()
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {held}
	local hit = workspace:Raycast(ray.Origin, ray.Direction*20, params)
	local i = hit and table.find(cards, hit.Instance)
	if i then ui:FireServer(mode == "choose" and "choose" or "hand", i) end
end)

ui.OnClientEvent:Connect(function(kind, data, sel, how)
	if kind == "cam" then
		active, free.Visible = true, true
		player.CameraMode = Enum.CameraMode.Classic
		cam.CameraType = Enum.CameraType.Scriptable
		TS:Create(cam, TweenInfo.new(1), {CFrame = views[data]}):Play()
	elseif kind == "say" then
		said += 1
		local mine = said
		speech.Text, speech.Visible = data, data ~= ""
		task.delay(3.5, function() if said == mine then speech.Visible = false end end)
	elseif kind == "dark" then
		dark.Visible = data
	elseif kind == "hand" then
		held:ClearAllChildren()
		cards, selected, mode = {}, sel, how
		for i, info in data do
			cards[i] = Art.make(info, held)
			cards[i].CanCollide = false
		end
	end
end)