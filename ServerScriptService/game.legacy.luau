local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local Art = require(RS:WaitForChild("CardArt"))
local V, RGB = Vector3.new, Color3.fromRGB
local BRASS = RGB(140,105,50)
local MPS = game:GetService("MarketplaceService")
local REVIVE_ID = 3754856685
local LIMIT = 6 -- damage lead needed to win or lose
local ui = Instance.new("RemoteEvent")
ui.Name, ui.Parent = "UI", RS

local owner, onHand, choice
local tutorial = true
local function send(...) ui:FireClient(owner, ...) end
local function say(line) send("say", line) end
local function hint(line) if tutorial then say(line) end end
ui.OnServerEvent:Connect(function(p, kind, i)
	if p ~= owner then return end
	if kind == "hand" and onHand then onHand(i)
	elseif kind == "choose" then choice = i end
end)

local function part(size, cf, color, material, parent, shape)
	local p = Instance.new("Part")
	p.Shape = shape or Enum.PartType.Block
	p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, cf, color, material, true
	p.Parent = parent or workspace
	return p
end
local function at(pos) return CFrame.new(pos) * CFrame.Angles(0, math.rad(-90), 0) end
local UP = CFrame.Angles(0, 0, math.rad(90))

local function click(obj, fn)
	local c = Instance.new("ClickDetector")
	c.MaxActivationDistance, c.Parent = 40, obj
	c.MouseClick:Connect(function(who) if who == owner then fn() end end)
end

-- the Diver
local coat = RGB(25,40,38)
part(V(4.5,5,2), CFrame.new(0,3.5,-8), coat, Enum.Material.Leather)
part(V(1.2,0.8,3), CFrame.new(-3.6,4.2,-6.5), coat, Enum.Material.Leather)
part(V(1.2,0.8,3), CFrame.new(3.6,4.2,-6.5), coat, Enum.Material.Leather)
local helmet = part(V(3,3,3), CFrame.new(0,7.3,-8), RGB(120,90,45), Enum.Material.CorrodedMetal, nil, Enum.PartType.Ball)
local glass = part(V(1.2,1.2,0.3), CFrame.new(0,7.3,-6.4), RGB(200,255,120), Enum.Material.Neon)

local function C(name, attack, health, cost)
	return {name=name, attack=attack, health=health, cost=cost}
end
local barnacle = C("Barnacle",0,1,0)
local deck = {C("Minnow",1,2,0), C("Crab",1,3,1), C("Eel",3,1,1), C("Gull",2,2,1), C("Angler",3,3,1)}
local pool = {C("Hermit",1,4,1), C("Swordfish",4,2,1), C("Jellyfish",1,1,0), C("Turtle",1,5,1), C("Shark",4,4,1), C("Squid",2,3,1), C("Urchin",2,2,1)}
local foes = {C("Crab",1,3,0), C("Eel",2,1,0), C("Gull",1,2,0)}

-- rows: 1 Diver back, 2 Diver battle line, 3 your battle line, 4 your back
local function slotPos(row, lane)
	return V(-2.4 + (lane-1)*1.2, 3.82, -5.2 + (row-1)*1.15)
end

local function fight()
	local folder = Instance.new("Folder", workspace)
	local board, hand = {{},{},{},{}}, {}
	local sel, paid, busy, mustDraw, result = nil, 0, false, false, nil
	local tip = 0 -- above zero favors you
	local function update() send("hand", hand, sel) end
	local function blocked()
		if mustDraw then say("Draw a card first.") end
		return busy or mustDraw or result ~= nil
	end

	onHand = function(i)
		if not hand[i] or blocked() then return end
		sel = i
		update()
		if hand[i].cost > paid then hint("It asks a price. Click one of your cards on the table.")
		else hint("Set it in your back row.") end
	end

	local function spawnCard(info, row, lane)
		local p, setHealth = Art.make(info, folder)
		p.CFrame = at(slotPos(row,lane))
		board[row][lane] = {part=p, setHealth=setHealth, health=info.health, attack=info.attack}
		return board[row][lane]
	end

	local function place(row, lane)
		if blocked() or not sel then return end
		if row == 3 then say("Not the battle line. Start in your back row.") return end
		if board[row][lane] then return end
		local info = hand[sel]
		if paid < info.cost then say("It needs a sacrifice first.") return end
		table.remove(hand, sel)
		sel, paid = nil, 0
		local c = spawnCard(info, row, lane)
		click(c.part, function()
			if blocked() or not sel or hand[sel].cost <= paid then return end
			for r = 3, 4 do
				for l = 1, 4 do
					if board[r][l] == c then
						board[r][l] = nil
						c.part:Destroy()
						paid += 1
						hint("Paid. Now set your card down.")
					end
				end
			end
		end)
		update()
		hint("Turn the valve when you are done.")
	end

	for row = 3, 4 do
		for lane = 1, 4 do
			local color = row == 3 and RGB(60,30,25) or RGB(30,55,50)
			local slot = part(V(1.1,0.04,0.9), at(slotPos(row,lane) - V(0,0.05,0)), color, Enum.Material.Slate, folder)
			click(slot, function() place(row, lane) end)
		end
	end

	local function pile(x, kind, getCard)
		local model = Instance.new("Model", folder)
		for i = 0, 4 do
			local p = Art.back(kind, model)
			p.CFrame = at(V(x, 3.8 + i*0.07, -1.9))
		end
		click(model, function()
			if busy or not mustDraw then return end
			mustDraw = false
			table.insert(hand, getCard())
			update()
			hint("Now choose a card.")
		end)
	end
	pile(3.3, "creature", function() return deck[math.random(#deck)] end)
	pile(4.4, "barnacle", function() return barnacle end)

	local function diverPlays()
		local free = {}
		for lane = 1, 4 do
			if not board[1][lane] then table.insert(free, lane) end
		end
		if #free > 0 then spawnCard(foes[math.random(#foes)], 1, free[math.random(#free)]) end
	end

	local function advance(from, to)
		for lane = 1, 4 do
			local c = board[from][lane]
			if c and not board[to][lane] then
				board[to][lane], board[from][lane] = c, nil
				TS:Create(c.part, TweenInfo.new(0.4), {Position = slotPos(to,lane)}):Play()
			end
		end
		task.wait(0.5)
	end

	-- the damage scale, left of the board
	local base = V(-4.1, 3.85, -3)
	local metal = Enum.Material.Metal
	part(V(0.9,0.15,0.15), CFrame.new(base + V(0,0.45,0)) * UP, BRASS, metal, folder, Enum.PartType.Cylinder)
	local beam = part(V(0.12,0.08,2.3), CFrame.new(base + V(0,0.9,0)), BRASS, metal, folder)
	local pans, stones = {}, {}
	for i = 1, 2 do
		pans[i] = part(V(0.07,0.85,0.85), CFrame.new(base) * UP, BRASS, Enum.Material.CorrodedMetal, folder, Enum.PartType.Cylinder)
	end
	local plate = part(V(0.55,0.06,1.3), at(base + V(0,0,1.8)), RGB(195,175,130), Enum.Material.Fabric, folder)
	local readout = Instance.new("TextLabel", Art.gui(plate))
	readout.Size, readout.BackgroundTransparency = UDim2.fromScale(1,1), 1
	readout.Font, readout.TextScaled, readout.TextColor3 = Enum.Font.Antique, true, RGB(20,12,8)

	local function weigh(amount)
		tip = math.clamp(tip + amount, -LIMIT, LIMIT)
		beam.CFrame = CFrame.new(base + V(0,0.9,0)) * CFrame.Angles(-tip/LIMIT*0.3, 0, 0)
		for i, z in {-1.1, 1.1} do -- 1 is the Diver's pan, 2 is yours
			pans[i].Position = (beam.CFrame * CFrame.new(0,-0.3,z)).Position
		end
		for _, s in stones do s:Destroy() end
		stones = {}
		local pan = pans[tip > 0 and 1 or 2]
		for i = 1, math.abs(tip) do
			local offset = V(((i-1)%3 - 1)*0.23, 0.14, (math.floor((i-1)/3) - 0.5)*0.23)
			stones[i] = part(V(0.2,0.2,0.2), CFrame.new(pan.Position + offset), RGB(200,190,160), Enum.Material.Slate, folder, Enum.PartType.Ball)
		end
		readout.Text = tip == 0 and "Even" or tip > 0 and ("You "..tip.."/"..LIMIT) or ("Diver "..-tip.."/"..LIMIT)
		if tip >= LIMIT then result = true elseif tip <= -LIMIT then result = false end
	end
	weigh(0)

	local function attack(from, to, mine)
		for lane = 1, 4 do
			local c, d = board[from][lane], board[to][lane]
			if result == nil and c and c.attack > 0 then
				TS:Create(c.part, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
					{Position = c.part.Position + V(0, 0.4, mine and -0.5 or 0.5)}):Play()
				task.wait(0.4)
				if d then
					d.health -= c.attack
					d.setHealth(d.health)
					if d.health <= 0 then d.part:Destroy() board[to][lane] = nil end
				else
					weigh(mine and c.attack or -c.attack)
				end
				task.wait(0.3)
			end
		end
	end

	-- END TURN is a brass valve wheel
	local valve = Instance.new("Model", folder)
	local hub = V(3.8, 4.0, -3.6)
	local spokes = {}
	local function add(size, cf, shape)
		table.insert(spokes, part(size, cf, BRASS, Enum.Material.CorrodedMetal, valve, shape))
	end
	add(V(0.35,0.4,0.4), CFrame.new(hub) * UP, Enum.PartType.Cylinder)
	for i = 1, 16 do
		add(V(0.27,0.18,0.16), CFrame.new(hub) * CFrame.Angles(0, i*math.pi/8, 0) * CFrame.new(0,0,-0.62))
	end
	for i = 1, 4 do
		add(V(0.1,0.1,1.2), CFrame.new(hub) * CFrame.Angles(0, i*math.pi/4, 0))
	end

	click(valve, function()
		if blocked() then return end
		busy, sel = true, nil
		update()
		for _ = 1, 12 do
			for _, p in spokes do p.CFrame = CFrame.new(hub) * CFrame.Angles(0, math.pi/24, 0) * CFrame.new(-hub) * p.CFrame end
			task.wait(0.02)
		end
		attack(3, 2, true)
		advance(4, 3)
		if result == nil then
			attack(2, 3, false)
			advance(1, 2)
			diverPlays()
		end
		paid, busy = 0, false
		mustDraw = #hand < 6
		if result == nil then hint("Cards in the battle line strike next turn. Draw from a pile.") end
		tutorial = false
	end)

	hand = {barnacle, deck[1], deck[math.random(2,#deck)], deck[math.random(2,#deck)]}
	update()
	diverPlays()
	hint("Tip the scale six your way. Choose a card.")
	while result == nil do task.wait(0.2) end
	task.wait(1.5)
	onHand = nil
	send("hand", {})
	folder:Destroy()
	return result
end

local function tidePool()
	local options, copy = {}, table.clone(pool)
	for i = 1, 5 do options[i] = table.remove(copy, math.random(#copy)) end
	choice = nil
	say("The tide brought something. Take one.")
	send("hand", options, nil, "choose")
	repeat task.wait(0.2) until options[choice]
	send("hand", {})
	table.insert(deck, options[choice])
	say("The "..options[choice].name.." is yours.")
	task.wait(1.5)
end

-- one loss ends the run unless the player buys a resurrection
local waiting, revived = false, false
MPS.ProcessReceipt = function(receipt)
	if waiting and receipt.ProductId == REVIVE_ID and owner and receipt.PlayerId == owner.UserId then
		waiting, revived = false, true
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

local function resurrect()
	waiting, revived = true, false
	say("You drowned. The tide can give you back... for a price.")
	local button = part(V(1,0.1,2.6), at(V(0,3.9,-3)), RGB(110,30,25), Enum.Material.Leather)
	local label = Instance.new("TextLabel", Art.gui(button))
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1,1), 1
	label.Font, label.TextScaled, label.TextColor3 = Enum.Font.Antique, true, RGB(240,220,170)
	label.Text = "RESURRECT (Robux)"
	click(button, function()
		if REVIVE_ID == 0 then say("Add your product ID in the Game script first.")
		else MPS:PromptProductPurchase(owner, REVIVE_ID) end
	end)
	repeat task.wait(0.2) until revived
	button:Destroy()
	say("Breathe. Try again.")
	task.wait(2)
end

-- procedural map: 10 floors, the view scrolls as you climb
local BOSS = 10
local function runMap()
	local floors = {[0] = {{lane=2, kind="Start"}}}
	for f = 1, BOSS do
		local lanes = {2}
		if f > 2 and f < BOSS then
			lanes = {1,2,3}
			if math.random() < 0.5 then table.remove(lanes, math.random(3)) end
		end
		floors[f] = {}
		for _, lane in lanes do
			local kind = f == BOSS and "The Deep" or (f > 2 and math.random() < 0.3) and "Tide Pool" or "Fight"
			table.insert(floors[f], {lane=lane, kind=kind})
		end
	end

	local floor, current = 0, floors[0][1]
	while floor < BOSS do
		local folder = Instance.new("Folder", workspace)
		part(V(5.6,0.06,6), CFrame.new(0,3.79,-3), RGB(75,58,38), Enum.Material.Leather, folder)
		local moving, picked = {}, nil
		local function pos(n, f) return V((n.lane-2)*1.6, 3.88, -0.9 - (f-floor)*1.05) end
		for f = floor, math.min(floor+4, BOSS) do
			for _, n in (f == floor and {current} or floors[f]) do
				local open = f == floor+1 and math.abs(n.lane - current.lane) <= 1
				local rim = part(V(0.07,0.82,0.82), CFrame.new(pos(n,f) - V(0,0.04,0)) * UP,
					open and RGB(230,190,80) or BRASS, open and Enum.Material.Neon or Enum.Material.Metal, folder, Enum.PartType.Cylinder)
				local face = part(V(0.64,0.08,0.64), at(pos(n,f)), f == floor and RGB(80,150,130) or RGB(150,135,105), Enum.Material.Sandstone, folder)
				Art.icon(Art.gui(face), n.kind)
				table.insert(moving, rim)
				table.insert(moving, face)
				if open then click(face, function() picked = n end) end
				if f < math.min(floor+4, BOSS) then
					for _, m in floors[f+1] do
						if math.abs(m.lane - n.lane) <= 1 then
							local a, b = pos(n,f), pos(m,f+1)
							for i = 3, 5 do
								local d = a:Lerp(b, i/8) - V(0,0.04,0)
								table.insert(moving, part(V(0.05,0.02,0.11), CFrame.lookAt(d, V(b.X,d.Y,b.Z)), RGB(20,12,8), Enum.Material.Fabric, folder))
							end
						end
					end
				end
			end
		end
		if floor > 0 then -- scroll in
			for _, p in moving do
				local goal = p.CFrame
				p.CFrame = goal + V(0,0,-1.05)
				TS:Create(p, TweenInfo.new(0.8), {CFrame = goal}):Play()
			end
		end
		while not picked do task.wait(0.2) end
		folder:Destroy()
		if picked.kind == "Tide Pool" then
			tidePool()
		else
			local wins = picked.kind == "The Deep" and 2 or 1
			while wins > 0 do
				if fight() then
					wins -= 1
					if wins > 0 then say("Not yet. Once more.") task.wait(2.5) end
				else
					resurrect()
				end
			end
		end
		floor, current = floor+1, picked
	end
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
	task.wait(1)
	local red = RGB(255,30,30)
	helmet.Color = RGB(60,25,20)
	glass.Size, glass.Color = V(2,0.4,0.3), red
	for _, o in {V(-0.8,0.6,1.45), V(0.7,0.8,1.4), V(0.1,1.1,1.2), V(-0.9,-0.4,1.35), V(1,-0.2,1.3)} do
		part(V(0.35,0.35,0.35), CFrame.new(helmet.Position + o), red, Enum.Material.Neon, nil, Enum.PartType.Ball)
	end
	for i = -3, 3 do
		part(V(0.15,0.5,0.15), CFrame.new(i*0.28, 6.55, -6.3), RGB(230,220,190), Enum.Material.Slate)
	end
	for _, l in lamps do l.Color, l.Parent.Color = red, red end
	send("dark", false)
	task.wait(1)
	say("You thought the tide would let you go?")
	task.wait(3)
	say("Sit. Down.")
end

local prompt = Instance.new("ProximityPrompt")
prompt.ActionText, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Speak", 25, false
prompt.Parent = helmet
prompt.Triggered:Connect(function(player)
	if owner then return end
	owner, prompt.Enabled = player, false
	for _, p in workspace:GetChildren() do -- darker wood
		if p:IsA("Part") and (p.Material == Enum.Material.Wood or p.Material == Enum.Material.WoodPlanks) then
			p.Color = RGB(24,18,14)
		end
	end
	send("cam", "diver")
	task.wait(1.5)
	say("You're awake.") task.wait(2.5)
	say("Sit. Play. Or drown.") task.wait(2.5)
	send("cam", "top")
	task.wait(1.2)
	say("Your deck.")
	send("hand", deck, nil, "choose")
	task.wait(3)
	send("hand", {})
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