local player = game:GetService("Players").LocalPlayer
local ui = game:GetService("ReplicatedStorage"):WaitForChild("UI")
local TS = game:GetService("TweenService")
local input = game:GetService("UserInputService")
local cam = workspace.CurrentCamera
local V = Vector3.new
local BLACK, TAN = Color3.new(0,0,0), Color3.fromRGB(215,200,160)

local screen = Instance.new("ScreenGui")
screen.ResetOnSpawn, screen.IgnoreGuiInset = false, true
screen.Parent = player:WaitForChild("PlayerGui")

local function make(class, parent, x, y, w, h, text)
	local g = Instance.new(class)
	g.Position, g.Size = UDim2.fromScale(x,y), UDim2.fromScale(w,h)
	g.BackgroundColor3, g.BorderSizePixel = TAN, 0
	if text then
		g.Text, g.TextColor3, g.TextScaled, g.Font = text, BLACK, true, Enum.Font.Antique
	end
	g.Parent = parent
	return g
end

local speech = make("TextLabel", screen, 0.25, 0.08, 0.5, 0.07, "")
speech.Visible = false
local hand = make("Frame", screen, 0, 0.74, 1, 0.25)
hand.BackgroundTransparency = 1
local choices = make("Frame", screen, 0.1, 0.3, 0.8, 0.35)
choices.BackgroundTransparency, choices.Visible = 1, false
local dark = make("Frame", screen, 0, 0, 1, 1)
dark.BackgroundColor3, dark.Visible, dark.ZIndex = BLACK, false, 10
local free = make("TextButton", screen, 0, 0, 0, 0, "") -- frees the mouse
free.Modal, free.Visible = true, false

local function describe(c)
	return c.name.."\nCost "..c.cost.."\n\nHP "..c.health.."   ATK "..c.attack
end

local function clear(frame)
	for _, child in frame:GetChildren() do child:Destroy() end
end

local views = {
	diver = CFrame.lookAt(V(0,7,0), V(0,7,-8)),
	top = CFrame.new(0,10,-2.7) * CFrame.Angles(-math.pi/2, 0, 0),
}
local active = false

-- keep the mouse free and hide whatever blocks the view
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
			p.CanCollide, p.CanQuery = false, false -- lets clicks pass through the lamp
		end
	end
end)

ui.OnClientEvent:Connect(function(kind, data, sel)
	if kind == "cam" then
		active, free.Visible = true, true
		player.CameraMode = Enum.CameraMode.Classic
		cam.CameraType = Enum.CameraType.Scriptable
		TS:Create(cam, TweenInfo.new(1), {CFrame = views[data]}):Play()
	elseif kind == "say" then
		speech.Text, speech.Visible = data, data ~= ""
	elseif kind == "dark" then
		dark.Visible = data
	elseif kind == "hand" then
		clear(hand)
		for i, c in data do
			local x = 0.5 - #data*0.055 + (i-1)*0.11
			local b = make("TextButton", hand, x, i == sel and 0 or 0.2, 0.1, 0.78, describe(c))
			if i == sel then b.BackgroundColor3 = Color3.fromRGB(235,215,100) end
			b.Activated:Connect(function() ui:FireServer("hand", i) end)
		end
	elseif kind == "choice" then
		clear(choices)
		choices.Visible = true
		for i, c in data do
			local b = make("TextButton", choices, (i-1)*0.2 + 0.01, 0, 0.18, 1, describe(c))
			b.Activated:Connect(function()
				choices.Visible = false
				ui:FireServer("choose", i)
			end)
		end
	end
end)
