local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local classes = {
	Guerrier = { hp = 150, mana = 0, damage = 20, armor = 15, reach = 10, cooldown = 0.53, weapon = "Épée", gear = "Plaques" },
	Magicien = { hp = 100, mana = 150, damage = 30, armor = 5, reach = 36, cooldown = 0.68, cost = 12, weapon = "Bâton magique", gear = "Tissus" },
}
local difficulties = {
	Facile = { hp = 0.75, damage = 0.75, xp = 1 },
	Normal = { hp = 1, damage = 1, xp = 1.25 },
	Difficile = { hp = 1.5, damage = 1.5, xp = 1.75 },
	Cauchemar = { hp = 2.5, damage = 2, xp = 2.5 },
}
local skeleton = { name = "Squelette", hp = 50, damage = 8, xp = 10, speed = 7, size = 1, color = Color3.fromRGB(180, 174, 151) }
local knight = { name = "Chevalier déchu", hp = 120, damage = 18, xp = 25, speed = 8, size = 1.2, color = Color3.fromRGB(84, 82, 103) }
local guardian = { name = "Gardien de la tour", hp = 1500, damage = 45, xp = 500, speed = 9, size = 2.1, color = Color3.fromRGB(111, 44, 49) }

-- Ce raccourci reste exclusivement disponible en mode Test dans Studio.
local STUDIO_START_FLOOR = 1
local world = Instance.new("Folder")
world.Name = "WalkATowerMonde"
world.Parent = workspace
local remote = Instance.new("RemoteEvent")
remote.Name = "WalkATowerAction"
remote.Parent = ReplicatedStorage

local stone = Color3.fromRGB(48, 47, 59)
local dark = Color3.fromRGB(29, 28, 38)
local fire = Color3.fromRGB(255, 140, 62)
local rune = Color3.fromRGB(158, 109, 238)
local lobbySpawn = CFrame.lookAt(Vector3.new(0, 4, 26), Vector3.new(0, 4, -220))
local states = {}
local slotCounter = 0
local freeSlots = {}

local function part(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.Slate
	p.Parent = parent
	return p
end

local function label(p, value, height, width)
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromOffset(width or 200, 36)
	board.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	board.MaxDistance = 75
	board.Parent = p
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.Garamond
	text.TextSize = 21
	text.TextColor3 = Color3.fromRGB(255, 231, 185)
	text.TextStrokeTransparency = 0.25
	text.Text = value
	text.Parent = board
	return text
end

local function light(parent, pos, color)
	local flame = part(parent, "Braise", Vector3.new(0.65, 1, 0.65), CFrame.new(pos), color, Enum.Material.Neon)
	flame.CanCollide = false
	local point = Instance.new("PointLight")
	point.Color = color
	point.Range = 19
	point.Brightness = 2
	point.Parent = flame
end

Lighting.ClockTime = 0.3
Lighting.Brightness = 1.5
Lighting.Ambient = Color3.fromRGB(112, 108, 128)
Lighting.OutdoorAmbient = Color3.fromRGB(105, 107, 124)
local fog = Instance.new("Atmosphere")
fog.Density = 0.27
fog.Haze = 1.5
fog.Color = Color3.fromRGB(172, 163, 187)
fog.Decay = Color3.fromRGB(75, 62, 90)
fog.Parent = Lighting

part(world, "Lande", Vector3.new(460, 4, 470), CFrame.new(0, -3, -120), dark, Enum.Material.Rock)
part(world, "Cour du refuge", Vector3.new(104, 2, 88), CFrame.new(0, -1, 8), stone, Enum.Material.Cobblestone)
part(world, "Chemin", Vector3.new(13, 1, 185), CFrame.new(0, -1, -122), stone, Enum.Material.Cobblestone)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Refuge"
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 1
spawn.Duration = 0
spawn.CFrame = lobbySpawn - Vector3.new(0, 3.5, 0)
spawn.Parent = world

local tower = Vector3.new(0, 0, -226)
for level = 0, 6 do
	local width = 43 - 3 * level
	part(world, "Tour gothique", Vector3.new(width, 25, width), CFrame.new(tower + Vector3.new(0, 12 + level * 24, 0)), stone)
	part(world, "Corniche", Vector3.new(width + 4, 2.5, width + 4), CFrame.new(tower + Vector3.new(0, 23 + level * 24, 0)), dark)
	for _, x in ipairs({ -width / 3, 0, width / 3 }) do
		part(world, "Vitrail", Vector3.new(1.5, 9, 0.5), CFrame.new(tower + Vector3.new(x, 12 + level * 24, width / 2)), rune, Enum.Material.Neon)
	end
end
for _, x in ipairs({ -24, 24 }) do
	for _, z in ipairs({ -24, 24 }) do
		part(world, "Contrefort", Vector3.new(7, 92, 7), CFrame.new(tower + Vector3.new(x, 46, z)), dark)
	end
end
local rng = Random.new(37)
for index = 1, 20 do
	local x = (index % 2 == 0 and -1 or 1) * rng:NextNumber(27, 105)
	local z = rng:NextNumber(-156, 42)
	local h = rng:NextNumber(5, 17)
	part(world, "Ruine", Vector3.new(4, h, 5), CFrame.new(x, h / 2 - 1, z) * CFrame.Angles(0.13, index, 0.16), stone)
end
for _, x in ipairs({ -7, 7 }) do
	part(world, "Pilier du portail", Vector3.new(3, 14, 4), CFrame.new(x, 7, -25), stone)
	light(world, Vector3.new(x, 8, -22.5), fire)
end
part(world, "Linteau", Vector3.new(17, 3, 4), CFrame.new(0, 14, -25), stone)
local portal = part(world, "Portail", Vector3.new(10, 10, 0.5), CFrame.new(0, 5, -25), rune, Enum.Material.Neon)
portal.CanCollide = false
portal.Transparency = 0.42
label(portal, "WalkATower", 11)
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Ouvrir le menu solo"
prompt.ObjectText = "Portail de la tour"
prompt.RequiresLineOfSight = false
prompt.Parent = portal
for _, station in ipairs({ { -25, "Forge", fire }, { 25, "Alchimiste", rune } }) do
	local stand = part(world, station[2], Vector3.new(9, 3, 6), CFrame.new(station[1], 1.5, -7), dark)
	label(stand, station[2], 3)
	light(world, stand.Position + Vector3.new(0, 2, 0), station[3])
end

local function vitals(player)
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root then return humanoid, root end
end

local function send(player, state, openLobby)
	local c = classes[state.class]
	local humanoid = vitals(player)
	local run = state.run
	local front
	if run then
		for _, enemy in ipairs(run.enemies) do
			if enemy.kind == guardian then front = enemy end
		end
	end
	remote:FireClient(player, {
		class = state.class, difficulty = state.difficulty, level = state.level,
		xp = state.xp, xpGoal = state.level * 100, health = humanoid and humanoid.Health or 0,
		maxHealth = humanoid and humanoid.MaxHealth or c.hp, mana = math.floor(state.mana),
		maxMana = c.mana, healthPotions = state.healthPotions, manaPotions = state.manaPotions,
		weapon = c.weapon, gear = c.gear, floor = run and run.floor,
		remaining = run and #run.enemies, boss = front and front.hp, bossMax = front and front.maxHp,
		best = state.best, elapsed = run and math.floor(os.clock() - run.started),
		message = state.message, openLobby = openLobby,
	})
end

local function equipment(player, state, refill)
	local humanoid = vitals(player)
	if not humanoid then return end
	local character = player.Character
	local c = classes[state.class]
	humanoid.MaxHealth = c.hp + 5 * (state.level - 1)
	if refill then
		humanoid.Health = humanoid.MaxHealth
		state.mana = c.mana
		state.healthPotions = 3
		state.manaPotions = c.mana > 0 and 3 or 0
	end
	local old = character:FindFirstChild("WalkATowerEquipment")
	if old then old:Destroy() end
	local gear = Instance.new("Folder")
	gear.Name = "WalkATowerEquipment"
	gear.Parent = character
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	local function attach(body, name, size, offset, color, material)
		if not body then return end
		local item = part(gear, name, size, body.CFrame * offset, color, material)
		item.CanCollide = false
		item.CanTouch = false
		item.CanQuery = false
		item.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = body, item
		weld.Parent = item
		item.Anchored = false
	end
	attach(torso, c.gear, Vector3.new(1.65, 1.2, 0.3), CFrame.new(0, 0, -0.55), c.mana > 0 and Color3.fromRGB(76, 44, 110) or stone, c.mana > 0 and Enum.Material.Fabric or Enum.Material.Metal)
	attach(hand, c.weapon, Vector3.new(0.25, c.mana > 0 and 3.4 or 2.8, 0.25), CFrame.new(0, -0.3, -0.8) * CFrame.Angles(math.rad(55), 0, 0), c.mana > 0 and rune or Color3.fromRGB(190, 185, 176), Enum.Material.Metal)
end

local function makeArena(run)
	local folder = Instance.new("Folder")
	folder.Name = "Arène solo " .. run.slot
	folder.Parent = world
	run.arena = folder
	local center = run.center
	part(folder, "Dallage", Vector3.new(104, 2, 104), CFrame.new(center - Vector3.new(0, 1, 0)), stone, Enum.Material.Cobblestone)
	for _, sign in ipairs({ -1, 1 }) do
		part(folder, "Mur", Vector3.new(104, 17, 2), CFrame.new(center + Vector3.new(0, 8, sign * 52)), dark)
		part(folder, "Mur", Vector3.new(2, 17, 104), CFrame.new(center + Vector3.new(sign * 52, 8, 0)), dark)
		for _, z in ipairs({ -37, 0, 37 }) do
			local pos = center + Vector3.new(sign * 48, 0, z)
			part(folder, "Colonne", Vector3.new(3, 10, 3), CFrame.new(pos + Vector3.new(0, 5, 0)), stone)
			light(folder, pos + Vector3.new(0, 7, 0), fire)
		end
	end
	local gate = part(folder, "Porte supérieure", Vector3.new(12, 8, 0.5), CFrame.new(center + Vector3.new(0, 4, -50.5)), rune, Enum.Material.Neon)
	gate.CanCollide = false
	gate.Transparency = 0.8
	run.gate = gate
	run.sign = label(gate, "", 6, 250)
end

local function makeEnemy(run, kind, pos, scale, difficulty)
	local rig = Instance.new("Model")
	rig.Name = kind.name
	rig.Parent = run.arena
	local size = kind.size
	local cf = CFrame.new(pos)
	local function body(name, dimensions, offset, color, material)
		local p = part(rig, name, dimensions * size, cf * CFrame.new(offset * size), color, material)
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		return p
	end
	rig.PrimaryPart = body("Torse", Vector3.new(2, 1.65, 1), Vector3.zero, kind.color)
	local head = body("Crâne", Vector3.new(1.12, 1.05, 0.92), Vector3.new(0, 1.35, 0), kind.color)
	for _, sign in ipairs({ -1, 1 }) do
		body("Œil", Vector3.new(0.2, 0.14, 0.1), Vector3.new(sign * 0.25, 1.4, -0.47), fire, Enum.Material.Neon)
		body("Bras", Vector3.new(0.56, 1.6, 0.64), Vector3.new(sign * 1.28, 0, 0), kind.color)
		body("Jambe", Vector3.new(0.68, 1.4, 0.72), Vector3.new(sign * 0.51, -1.32, 0), kind.color)
	end
	local hp = math.floor(kind.hp * scale * difficulty.hp + 0.5)
	local status = label(head, kind.name .. " · " .. hp, size + 0.5, 245)
	status.Parent.AlwaysOnTop = true
	table.insert(run.enemies, {
		kind = kind, rig = rig, status = status, hp = hp, maxHp = hp, damage = kind.damage * scale * difficulty.damage,
		pos = pos, ready = 0, aggro = false, strikes = 0,
	})
end

local function loadFloor(player, state)
	local run = state.run
	if run.arena then run.arena:Destroy() end
	run.center = Vector3.new(run.slot * 360, 28 + ((run.floor - 1) % 10) * 24, -226)
	makeArena(run)
	local difficulty = difficulties[state.difficulty]
	local scaling = 1 + 0.085 * (run.floor - 1)
	local isBoss = run.floor % 10 == 0
	run.gate.Transparency = 0.8
	run.sign.Text = "Étage " .. run.floor .. " · Porte scellée"
	local arrival = run.center + Vector3.new(0, 4, 39)
	player.Character:PivotTo(CFrame.lookAt(arrival, arrival - Vector3.zAxis))
	local _, root = vitals(player)
	if root then root.AssemblyLinearVelocity = Vector3.zero end
	if isBoss then
		makeEnemy(run, guardian, run.center + Vector3.new(0, 2 * guardian.size, -21), scaling, difficulty)
		state.message = "Le Gardien s’éveille. Écartez-vous des zones rouges."
	else
		for i = 1, 10 do
			local kind = i > 7 and knight or skeleton
			local x = ((i - 1) % 5 - 2) * 17
			local z = i <= 5 and 10 or -21
			makeEnemy(run, kind, run.center + Vector3.new(x, 2 * kind.size, z), scaling, difficulty)
		end
		state.message = "Éliminez les dix ennemis pour ouvrir la porte."
	end
	send(player, state)
end

local function endRun(player, state, message)
	local run = state.run
	if run then
		run.arena:Destroy()
		table.insert(freeSlots, run.slot)
		state.run = nil
	end
	state.message = message
	if vitals(player) then
		player.Character:PivotTo(lobbySpawn)
		equipment(player, state, true)
	end
	if player.Parent == Players then send(player, state) end
end

local function addXP(player, state, enemy)
	state.xp += math.floor(enemy.kind.xp * difficulties[state.difficulty].xp + 0.5)
	local humanoid = vitals(player)
	while state.xp >= state.level * 100 do
		state.xp -= state.level * 100
		state.level += 1
		humanoid.MaxHealth += 5
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 12)
	end
end

local function effect(parent, from, to, color)
	local distance = (to - from).Magnitude
	if distance < 0.05 then return end
	local beam = part(parent, "Impact", Vector3.new(0.23, 0.23, distance), CFrame.lookAt((from + to) / 2, to), color, Enum.Material.Neon)
	beam.CanCollide, beam.CanQuery, beam.CanTouch = false, false, false
	Debris:AddItem(beam, 0.14)
end

local function attack(player, state, root, now)
	local run = state.run
	local c = classes[state.class]
	if now < state.attackAt then return end
	local closest, closestDistance = nil, c.reach
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances = { player.Character }
	for index, enemy in ipairs(run.enemies) do
		local delta = enemy.pos - root.Position
		if delta.Magnitude <= closestDistance and not workspace:Raycast(root.Position, delta, ray) then
			closest, closestDistance = index, delta.Magnitude
		end
	end
	if not closest then
		state.message = #run.enemies > 0 and "Approchez-vous d’un ennemi." or "La porte est ouverte."
		return
	end
	if state.mana < (c.cost or 0) then
		state.message = "Mana insuffisant. Buvez une potion ou attendez la régénération."
		return
	end
	state.attackAt = now + c.cooldown
	state.mana -= c.cost or 0
	local enemy = run.enemies[closest]
	local damage = c.damage + 2 * (state.level - 1) + state.bossBonus
	local color = c.cost and rune or Color3.fromRGB(255, 222, 163)
	effect(run.arena, root.Position, enemy.pos, color)
	enemy.aggro = true
	enemy.hp -= damage
	if enemy.hp > 0 then
		enemy.status.Text = enemy.kind.name .. " · " .. enemy.hp
		state.message = enemy.kind.name .. " — " .. damage .. " dégâts"
		return
	end
	addXP(player, state, enemy)
	if enemy.warning then enemy.warning:Destroy() end
	enemy.rig:Destroy()
	table.remove(run.enemies, closest)
	if enemy.kind == guardian then
		state.bossBonus += 6
		state.healthPotions += 2
		if c.cost then state.manaPotions += 2 end
	elseif rng:NextNumber() < 0.14 then
		if c.cost and rng:NextNumber() < 0.45 then
			state.manaPotions += 1
		else
			state.healthPotions += 1
		end
		state.message = "Potion trouvée dans le butin."
	else
		state.message = enemy.kind.name .. " vaincu."
	end
	if #run.enemies == 0 then
		state.best = math.max(state.best, run.floor)
		player:SetAttribute("WalkATowerRecord", state.best)
		local humanoid = vitals(player)
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + humanoid.MaxHealth * 0.35)
		state.mana = c.mana
		run.gate.Transparency = 0.25
		run.sign.Text = "Étage " .. (run.floor + 1) .. " · Porte ouverte"
		state.message = enemy.kind == guardian and "Gardien vaincu. +6 dégâts et potions. La tour continue !" or "Étage sécurisé. Vie restaurée en partie."
	end
end

local function planar(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function updateEnemies(state, humanoid, root, now, dt)
	local run = state.run
	local armor = classes[state.class].armor
	for _, enemy in ipairs(run.enemies) do
		local delta = planar(root.Position - enemy.pos)
		local distance = delta.Magnitude
		local kind = enemy.kind
		if enemy.warning then
			if now >= enemy.hitAt then
				if distance <= enemy.radius and math.abs(root.Position.Y - enemy.pos.Y) < 9 then
					humanoid:TakeDamage(enemy.damage * enemy.hitMultiplier * 100 / (100 + 3 * armor))
					state.message = kind.name .. " vous touche."
				end
				enemy.warning:Destroy()
				enemy.warning = nil
				enemy.ready = now + (kind == guardian and 1.35 or 1.8)
				if humanoid.Health <= 0 then return end
			end
		elseif enemy.aggro or distance < (kind == guardian and 90 or 23) then
			enemy.aggro = true
			local phaseTwo = kind == guardian and enemy.hp <= enemy.maxHp / 2
			local heavy = kind == guardian and (enemy.strikes + 1) % (phaseTwo and 2 or 3) == 0
			local reach = kind == guardian and (heavy and 20 or 9) or 5.5
			if distance <= reach and now >= enemy.ready then
				enemy.strikes += 1
				enemy.radius = reach + 1
				enemy.hitMultiplier = heavy and 1.35 or 1
				enemy.hitAt = now + (heavy and 1.35 or (phaseTwo and 0.65 or 0.92))
				local diameter = enemy.radius * 2
				local pos = Vector3.new(enemy.pos.X, run.center.Y + 0.09, enemy.pos.Z)
				local warning = part(run.arena, "Zone d’impact", Vector3.new(0.12, diameter, diameter), CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(242, 55, 59), Enum.Material.Neon)
				warning.Shape = Enum.PartType.Cylinder
				warning.CanCollide, warning.CanQuery, warning.CanTouch = false, false, false
				warning.Transparency = 0.47
				enemy.warning = warning
				if heavy then state.message = "Onde du Gardien. Quittez la zone rouge !" end
			elseif distance > reach and distance > 0.1 then
				local direction = delta.Unit
				local separation = Vector3.zero
				for _, other in ipairs(run.enemies) do
					local gap = planar(enemy.pos - other.pos)
					local length = gap.Magnitude
					if other ~= enemy and length > 0.01 and length < 4.5 then
						separation += gap.Unit * (1 - length / 4.5)
					end
				end
				local speed = kind.speed * (phaseTwo and 1.25 or 1)
				local pos = enemy.pos + (direction + separation) * math.min(speed * dt, distance)
				enemy.pos = Vector3.new(math.clamp(pos.X, run.center.X - 46, run.center.X + 46), pos.Y, math.clamp(pos.Z, run.center.Z - 46, run.center.Z + 46))
				enemy.rig:PivotTo(CFrame.lookAt(enemy.pos, enemy.pos + direction))
			end
		end
	end
end

local function setupCharacter(player, state, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not humanoid or not root or player.Character ~= character or states[player] ~= state then return end
	character:PivotTo(lobbySpawn)
	equipment(player, state, true)
	humanoid.Died:Connect(function()
		if states[player] == state and player.Character == character then
			endRun(player, state, "Vous êtes tombé. Le refuge vous attend.")
		end
	end)
	send(player, state)
end

local function addPlayer(player)
	if states[player] then return end
	local state = {
		class = "Guerrier", difficulty = "Normal", level = 1, xp = 0, best = 0, bossBonus = 0,
		mana = 0, healthPotions = 3, manaPotions = 0, attackAt = 0, requestAt = 0,
		message = "Choisissez votre classe et la difficulté pour partir en solo.",
	}
	states[player] = state
	player.RespawnLocation = spawn
	player:SetAttribute("WalkATowerRecord", 0)
	player.CharacterAdded:Connect(function(character) setupCharacter(player, state, character) end)
	if player.Character then task.spawn(setupCharacter, player, state, player.Character) end
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(player)
	local state = states[player]
	if state and state.run then
		state.run.arena:Destroy()
		table.insert(freeSlots, state.run.slot)
	end
	states[player] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do addPlayer(player) end

prompt.Triggered:Connect(function(player)
	local state = states[player]
	if state and not state.run then
		state.message = "Choisissez votre classe et la difficulté, puis entrez."
		send(player, state, true)
	end
end)

remote.OnServerEvent:Connect(function(player, action, value)
	local state = states[player]
	local now = os.clock()
	if not state or typeof(action) ~= "string" or now < state.requestAt then return end
	state.requestAt = now + 0.10
	if action == "sync" then send(player, state) return end
	local humanoid, root = vitals(player)
	if not humanoid then return end
	local run = state.run
	if not run then
		if action == "class" and typeof(value) == "string" and classes[value] then
			state.class = value
			equipment(player, state, true)
			state.message = "Équipement de départ attribué."
		elseif action == "difficulty" and typeof(value) == "string" and difficulties[value] then
			state.difficulty = value
		elseif action == "start" then
			local slot = table.remove(freeSlots)
			if not slot then
				slotCounter += 1
				slot = slotCounter
			end
			state.level, state.xp, state.bossBonus, state.attackAt = 1, 0, 0, 0
			equipment(player, state, true)
			local floor = RunService:IsStudio() and math.max(1, math.floor(STUDIO_START_FLOOR)) or 1
			state.run = { slot = slot, floor = floor, enemies = {}, started = now }
			loadFloor(player, state)
			return
		end
	elseif action == "attack" then
		attack(player, state, root, now)
	elseif action == "next" and #run.enemies == 0 then
		run.floor += 1
		loadFloor(player, state)
		return
	elseif action == "leave" then
		endRun(player, state, "De retour au refuge.")
		return
	elseif action == "health" and state.healthPotions > 0 and humanoid.Health < humanoid.MaxHealth then
		state.healthPotions -= 1
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 60)
		state.message = "Potion de vie consommée."
	elseif action == "mana" and state.manaPotions > 0 and state.mana < classes[state.class].mana then
		state.manaPotions -= 1
		state.mana = math.min(classes[state.class].mana, state.mana + 80)
		state.message = "Potion de mana consommée."
	end
	send(player, state)
end)

local accumulator, publish = 0, 0
RunService.Heartbeat:Connect(function(dt)
	accumulator += dt
	if accumulator < 0.07 then return end
	local step = math.min(accumulator, 0.2)
	publish += accumulator
	accumulator = 0
	local now = os.clock()
	for player, state in pairs(states) do
		local humanoid, root = vitals(player)
		if state.run and humanoid then
			if root.Position.Y < state.run.center.Y - 12 or planar(root.Position - state.run.center).Magnitude > 77 then
				endRun(player, state, "Vous avez quitté l’arène.")
			else
				state.mana = math.min(classes[state.class].mana, state.mana + step * 8)
				updateEnemies(state, humanoid, root, now, step)
				if publish >= 0.3 then send(player, state) end
			end
		end
	end
	if publish >= 0.3 then publish = 0 end
end)
