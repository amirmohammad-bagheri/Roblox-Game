local M = {}
local RGB = Color3.fromRGB
local INK, GOLD, RED = RGB(28,18,12), RGB(190,150,70), RGB(130,20,20)

function M.gui(part)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud, g.LightInfluence, g.Parent = 200, 1, part
	return g
end

local function box(parent, x, y, w, h, color, rot, round)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5,0.5)
	f.Position, f.Size, f.Rotation = UDim2.fromScale(x,y), UDim2.fromScale(w,h), rot or 0
	f.BackgroundColor3, f.BorderSizePixel = color or INK, 0
	f.BackgroundTransparency = color == false and 1 or 0
	f.Parent = parent
	if round then Instance.new("UICorner", f).CornerRadius = UDim.new(round,0) end
	return f
end
local function outline(frame, color, thick)
	local s = Instance.new("UIStroke", frame)
	s.Color, s.Thickness = color, thick
end
local function text(parent, str, x, y, w, h, color)
	local t = Instance.new("TextLabel")
	t.AnchorPoint = Vector2.new(0.5,0.5)
	t.Position, t.Size = UDim2.fromScale(x,y), UDim2.fromScale(w,h)
	t.BackgroundTransparency, t.TextScaled = 1, true
	t.Font, t.Text, t.TextColor3 = Enum.Font.Antique, str, color or INK
	t.Parent = parent
	return t
end

-- map icons: add new ones here
function M.icon(gui, name)
	local c = box(gui, .5, .5, 1, 1, false)
	if name == "Fight" then
		box(c,.5,.5,.09,.8,INK,45,.5) box(c,.5,.5,.09,.8,INK,-45,.5)
		box(c,.3,.7,.28,.08,INK,45) box(c,.7,.7,.28,.08,INK,-45)
	elseif name == "Tide Pool" then
		outline(box(c,.42,.48,.45,.66,GOLD,-14,.1), INK, 4)
		outline(box(c,.58,.52,.45,.66,GOLD,8,.1), INK, 4)
		box(c,.58,.52,.28,.08,INK,8) box(c,.58,.52,.08,.28,INK,8)
	elseif name == "The Deep" then
		box(c,.5,.42,.72,.64,INK,0,.5) box(c,.5,.72,.4,.26,INK,0,.2)
		box(c,.36,.45,.18,.18,RED,0,.5) box(c,.64,.45,.18,.18,RED,0,.5)
	end
end

local function blank(parent, color, material)
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material, p.Anchored = Vector3.new(1.05,0.06,0.8), color, material, true
	p.Parent = parent
	return p
end

function M.make(info, parent)
	local p = blank(parent, RGB(195,175,130), Enum.Material.Fabric)
	local g = M.gui(p)
	outline(box(g,.5,.5,.9,.93,false,0,.06), INK, 5)
	outline(box(g,.5,.5,.82,.87,false,0,.04), GOLD, 2)
	local banner = box(g,.5,.14,.78,.15,RGB(95,65,35),0,.2)
	outline(banner, INK, 3)
	Instance.new("UIGradient", banner).Color = ColorSequence.new(RGB(255,240,200), RGB(150,110,70))
	text(banner, info.name, .5,.5,.94,.9, RGB(245,230,190)).TextStrokeTransparency = 0
	outline(box(g,.5,.46,.7,.42,false,0,.08), INK, 2) -- art goes here later
	text(g, "♥", .19,.84,.26,.2, RED)
	local hp = text(g, tostring(info.health), .19,.83,.14,.12, Color3.new(1,1,1))
	hp.TextStrokeTransparency, hp.ZIndex = 0, 2
	box(g,.73,.84,.03,.15,INK,45) box(g,.73,.84,.03,.15,INK,-45) -- attack
	text(g, tostring(info.attack), .87,.84,.14,.14)
	for i = 1, info.cost do
		outline(box(g, .5 + (i - (info.cost+1)/2)*.11, .91, .08, .06, RED), INK, 2)
	end
	return p, function(value) hp.Text = tostring(value) end
end

function M.back(kind, parent)
	local p = blank(parent, RGB(25,55,55), Enum.Material.Leather)
	local g = M.gui(p)
	outline(box(g,.5,.5,.9,.93,false,0,.06), GOLD, 4)
	outline(box(g,.5,.5,.76,.82,false,0,.04), GOLD, 2)
	if kind == "creature" then -- fish
		box(g,.45,.5,.44,.2,GOLD,0,.5) box(g,.7,.5,.16,.12,GOLD,45)
		box(g,.33,.48,.07,.05,INK,0,.5)
	else -- barnacle cluster
		for _, s in {{.4,.45,.3}, {.62,.55,.24}, {.45,.66,.18}} do
			outline(box(g,s[1],s[2],s[3],s[3]*.76,false,0,.5), GOLD, 5)
		end
	end
	return p
end

return M