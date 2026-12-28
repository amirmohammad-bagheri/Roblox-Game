local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local V = Vector3.new
local TAN = Color3.fromRGB(190,175,140)

local ui = Instance.new("RemoteEvent")
ui.Name, ui.Parent = "UI", game:GetService("ReplicatedStorage")

local owner, onHand, choice
local function send(...) ui:FireClient(owner, ...) end
local function say(line) send("say", line) end
ui.OnServerEvent:Connect(function(p, kind, i)
	if p ~= owner then return end
	if kind == "hand" and onHand then onHand(i)
	elseif kind == "choose" then choice = i end
end)

local function box(size, pos, color, parent, material)
	local p = Instance.new("Part")
	p.Size, p.Position, p.Color, p.Anchored = size, pos, color, true
	p.Material = material or Enum.Material.Fabric
	p.Parent = parent or workspace
	return p
end

local function flat(pos, w, d, color, parent, text)
	local p = box(V(d,0.06,w), pos, color, parent, Enum.Material.Cardboard)
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(-90), 0)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud, gui.Parent = 200, p
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency = UDim2.fromScale(1,1), 1
	t.TextColor3 = Color3.new(0,0,0)
	t.Font, t.TextScaled, t.Text = Enum.Font.Antique, true, text or ""
	t.Parent = gui
	return p, t
end

local function click(p, fn)
	local c = Instance.new("ClickDetector")
	c.MaxActivationDistance, c.Parent = 40, p
	c.MouseClick:Connect(function(who) if who == owner then fn() end end)
end

-- the Diver
local coat = Color3.fromRGB(25,40,38)
box(V(4.5,5,2), V(0,3.5,-8), coat)
box(V(1.2,0.8,3), V(-3.6,4.2,-6.5), coat)
box(V(1.2,0.8,3), V(3.6,4.2,-6.5), coat)
local helmet = box(V(3,3,3), V(0,7.3,-8), Color3.fromRGB(120,90,45), nil, Enum.Material.CorrodedMetal)
helmet.Shape = Enum.PartType.Ball
local glass = box(V(1.2,1.2,0.3), V(0,7.3,-6.4), Color3.fromRGB(200,255,120), nil, Enum.Material.Neon)

local function C(name, attack, health, cost)
	return {name=name, attack=attack, health=health, cost=cost}
end
local barnacle = C("Barnacle", 0, 1, 0)
local deck = {C("Minnow",1,2,0), C("Crab",1,3,1), C("Eel",3,1,1), C("Gull",2,2,1), C("Angler",3,3,1)}
local pool = {C("Hermit",1,4,1), C("Swordfish",4,2,1), C("Jellyfish",1,1,0), C("Turtle",1,5,1), C("Shark",4,4,1), C("Squid",2,3,1), C("Urchin",2,2,1)}
local foes = {C("Crab",1,3,0), C("Eel",2,1,0), C("Gull",1,2,0)}

local function makeCard(info, pos, parent)
	local c = {health = info.health, attack = info.attack}
	c.part, c.text = flat(pos, 0.8, 1.05, TAN, parent)
	function c.refresh()
		c.text.Text = info.name.."\nCost "..info.cost.."\n\nHP "..c.health.."   ATK "..c.attack
	end
	c.refresh()
	return c
end

local function slotPos(row, lane)
	return V(-2.4 + (lane-1)*1.2, 3.82, -5.2 + (row-1)*1.15)
end

-- rows: 1 Diver waiting, 2 Diver front, 3 your front, 4 your waiting
local function fight()
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	local board, hand = {{},{},{},{}}, {}
	local sel, paid, busy, mustDraw, result = nil, 0, false, false, nil
	local me, him = 0, 0

	local function update() send("hand", hand, sel) end

	onHand = function(i)
		if busy or not hand[i] then return end
		if mustDraw then say("Draw a card first. Click a pile.") return end
		sel = i
		update()
		if hand[i].cost > paid then say("Click one of your cards on the table to sacrifice it.")
		else say("Click an empty space.") end
	end

	local function place(row, lane)
		if busy or not sel or board[row][lane] then return end
		local info = hand[sel]
		if paid < info.cost then say("Sacrifice a card first. Play a Barnacle, then click it.") return end
		table.remove(hand, sel)
		sel, paid = nil, 0
		local c = makeCard(info, slotPos(row,lane), folder)
		board[row][lane] = c
		click(c.part, function()
			if busy or not sel or hand[sel].cost <= paid then return end
			for r = 3, 4 do
				for l = 1, 4 do
					if board[r][l] == c then
						board[r][l] = nil
						c.part:Destroy()
						paid += 1
						say("Sacrificed. Now click an empty space.")
					end
				end
			end
		end)
		update()
		say("Play more, or press END TURN.")
	end

	for row = 3, 4 do
		for lane = 1, 4 do
			local slot = flat(slotPos(row,lane) - V(0,0.04,0), 0.9, 1.1, Color3.fromRGB(80,105,95), folder)
			click(slot, function() place(row, lane) end)
		end
	end

	local function pile(x, text, getCard)
		local p = flat(V(x,3.95,-1.7), 0.9, 1.1, TAN, folder, text)
		click(p, function()
			if busy or not mustDraw then return end
			mustDraw = false
			table.insert(hand, getCard())
			update()
			say("Pick a card.")
		end)
	end
	pile(3.2, "Draw\nCreature", function() return deck[math.random(#deck)] end)
	pile(4.4, "Draw\nBarnacle", function() return barnacle end)

	local function diverPlays(row)
		local free = {}
		for lane = 1, 4 do
			if not board[row][lane] then table.insert(free, lane) end
		end
		if #free > 0 then
			local lane = free[math.random(#free)]
			board[row][lane] = makeCard(foes[math.random(#foes)], slotPos(row,lane), folder)
		end
	end

	local function advance(from, to)
		for lane = 1, 4 do
			local c = board[from][lane]
			if c and not board[to][lane] then
				board[to][lane], board[from][lane] = c, nil
				c.part.Position = slotPos(to,lane)
			end
		end
	end

	local function attack(from, to, mine)
		for lane = 1, 4 do
			local c, d = board[from][lane], board[to][lane]
			if result == nil and c and c.attack > 0 then
				if d then
					d.health -= c.attack
					d.refresh()
					if d.health <= 0 then d.part:Destroy() board[to][lane] = nil end
				elseif mine then me += 1
				else him += 1 end
				say("You "..me.." - "..him.." Me")
				if me >= 2 then result = true elseif him >= 2 then result = false end
				task.wait(0.8)
			end
		end
	end

	local bell = flat(V(3.8,3.9,-3.5), 1.2, 1.2, Color3.fromRGB(200,160,80), folder, "END\nTURN")
	click(bell, function()
		if busy or result ~= nil then return end
		if mustDraw then say("Draw a card first.") return end
		busy, sel = true, nil
		update()
		attack(3, 2, true)
		if result == nil then
			attack(2, 3, false)
			advance(1, 2)
			diverPlays(1)
			advance(4, 3)
		end
		paid, busy = 0, false
		mustDraw = #hand < 7
		if result == nil then say(mustDraw and "Draw a card. Click a pile." or "Pick a card.") end
	end)

	hand = {barnacle, deck[1], deck[math.random(2,#deck)], deck[math.random(2,#deck)]}
	update()
	diverPlays(2)
	say("First to two. Pick a card.")

	while result == nil do task.wait(0.2) end
	task.wait(1.5)
	onHand = nil
	send("hand", {})
	folder:Destroy()
	return result
end

local function tidePool()
	local options, copy = {}, table.clone(pool)
	for i = 1, 5 do
		options[i] = table.remove(copy, math.random(#copy))
	end
	choice = nil
	say("The tide brought something. Take one.")
	send("choice", options)
	repeat task.wait(0.2) until options[choice]
	table.insert(deck, options[choice])
	say("The "..options[choice].name.." is yours.")
	task.wait(1.5)
end

local function runMap()
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	flat(V(0,3.79,-3), 6, 5.2, Color3.fromRGB(150,130,95), folder)
	local nodes, current, picked = {}, {row=0, lane=2}, nil

	local function reach(n)
		return n.row == current.row + 1 and math.abs(n.lane - current.lane) <= 1
	end
	local function add(row, lane, kind)
		local n = {row=row, lane=lane, kind=kind}
		n.part = flat(V((lane-2)*1.8, 3.86, -0.3 - row*0.75), 1.5, 0.6, TAN, folder, kind)
		click(n.part, function()
			if reach(n) then picked = n end
		end)
		table.insert(nodes, n)
	end

	add(1, 2, "Fight")
	add(2, 2, "Fight")
	for row = 3, 5 do
		for lane = 1, 3 do
			local pool_ = (row == 3 and lane == 2) or math.random() < 0.35
			add(row, lane, pool_ and "Tide Pool" or "Fight")
		end
	end
	add(6, 2, "The Deep")

	while current.row < 6 do
		for _, n in nodes do
			n.part.Color = reach(n) and Color3.fromRGB(235,215,100) or n == current and Color3.fromRGB(100,200,170) or TAN
		end
		while not picked do task.wait(0.2) end
		current, picked = picked, nil
		folder.Parent = nil
		if current.kind == "Tide Pool" then
			tidePool()
		else
			while not fight() do say("You drown... Again.") task.wait(2) end
		end
		folder.Parent = workspace
		say("Choose your path.")
	end
	folder:Destroy()
end

local function ending()
	local lamps = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("PointLight") then table.insert(lamps, d) end
	end
	say("")
	send("cam", "diver")
	task.wait(1.5)
	send("dark", true)
	for _, l in lamps do l.Enabled = false end
	task.wait(1)

	-- the Diver changes
	local red = Color3.fromRGB(255,30,30)
	helmet.Color = Color3.fromRGB(60,25,20)
	glass.Size, glass.Color = V(2,0.4,0.3), red
	for _, o in {V(-0.8,0.6,1.45), V(0.7,0.8,1.4), V(0.1,1.1,1.2), V(-0.9,-0.4,1.35), V(1,-0.2,1.3)} do
		local eye = box(V(0.35,0.35,0.35), helmet.Position + o, red, nil, Enum.Material.Neon)
		eye.Shape = Enum.PartType.Ball
	end
	for i = -3, 3 do
		box(V(0.15,0.5,0.15), V(i*0.28, 6.55, -6.4), Color3.fromRGB(230,220,190))
	end
	for _, side in {-1, 1} do
		for i = 1, 8 do
			box(V(0.8,0.8,0.8), V(side*(2 + i*0.45), 5 + math.sin(i)*1.2, -8 + i*0.2), Color3.fromRGB(50,20,45))
		end
	end

	task.wait(1)
	for _, l in lamps do
		l.Color, l.Enabled = red, true
		l.Parent.Color = red
	end
	send("dark", false)
	task.wait(1)
	say("You thought the tide would let you go?")
	task.wait(3)
	say("Sit. Down.")
end

local function showDeck()
	local shown = {}
	for i, info in deck do
		shown[i] = makeCard(info, V((i-3)*1.1, 3.85, -3))
	end
	say("Your deck.")
	task.wait(3)
	for _, c in shown do
		TS:Create(c.part, TweenInfo.new(1), {Position = V(3.2,3.9,-1.7)}):Play()
	end
	task.wait(1.2)
	for _, c in shown do c.part:Destroy() end
end

local prompt = Instance.new("ProximityPrompt")
prompt.ActionText, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Speak", 25, false
prompt.Parent = helmet
prompt.Triggered:Connect(function(player)
	if owner then return end
	owner, prompt.Enabled = player, false
	send("cam", "diver")
	task.wait(1.5)
	say("You're awake.") task.wait(2.5)
	say("Sit. Play. Or drown.") task.wait(2.5)
	send("cam", "top")
	task.wait(1.2)
	showDeck()
	say("Choose your path.")
	runMap()
	ending()
end)

local seat = Instance.new("Seat")
seat.Size, seat.Position, seat.Anchored, seat.Transparency = V(2,0.4,2), V(0,2.7,0.8), true, 1
seat.Parent = workspace

local function sit(character)
	local hum = character:WaitForChild("Humanoid")
	task.wait(1)
	local player = Players:GetPlayerFromCharacter(character)
	if not player or player.Character ~= character or hum.Health <= 0 then return end
	hum.JumpPower, hum.JumpHeight = 0, 0
	seat:Sit(hum)
end
local function setup(player)
	player.CharacterAdded:Connect(sit)
	if player.Character then task.spawn(sit, player.Character) end
end
Players.PlayerAdded:Connect(setup)
for _, p in Players:GetPlayers() do setup(p) end