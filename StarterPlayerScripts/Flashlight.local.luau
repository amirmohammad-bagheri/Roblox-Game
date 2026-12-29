local input = game:GetService("UserInputService")
local cam = workspace.CurrentCamera

local orb = Instance.new("Part")
orb.Size, orb.Transparency, orb.Anchored = Vector3.one*0.1, 1, true
orb.CanCollide, orb.CanQuery = false, false
orb.Parent = cam

local light = Instance.new("PointLight")
light.Color, light.Range, light.Brightness = Color3.new(1,1,1), 1.6, 2
light.Parent = orb

game:GetService("RunService").RenderStepped:Connect(function()
	local m = input:GetMouseLocation()
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction*60)
	light.Enabled = hit ~= nil and cam.CameraType == Enum.CameraType.Scriptable
	if hit then orb.Position = hit.Position + Vector3.new(0,0.8,0) end
end)