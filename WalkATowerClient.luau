local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("WalkATowerAction")
local playerGui = player:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "WalkATower"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = playerGui

local ink = Color3.fromRGB(25, 22, 32)
local buttonColor = Color3.fromRGB(53, 46, 65)
local activeColor = Color3.fromRGB(102, 65, 122)
local gold = Color3.fromRGB(242, 205, 143)
local pale = Color3.fromRGB(241, 231, 220)
local state
local lobbyOpen = true
local lastAction = 0

local function fire(action, value)
	local now = os.clock()
	if now - lastAction < 0.13 then return end
	lastAction = now
	remote:FireServer(action, value)
end

local function round(guiObject, radius)
	local rounding = Instance.new("UICorner")
	rounding.CornerRadius = UDim.new(0, radius)
	rounding.Parent = guiObject
end

local function panel(size, position, anchor)
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position
	frame.AnchorPoint = anchor or Vector2.zero
	frame.BackgroundColor3 = ink
	frame.BackgroundTransparency = 0.12
	frame.Parent = gui
	round(frame, 10)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(105, 78, 71)
	stroke.Transparency = 0.3
	stroke.Parent = frame
	return frame
end

local function label(parent, value, size, position, fontSize, color)
	local text = Instance.new("TextLabel")
	text.Size, text.Position = size, position
	text.BackgroundTransparency = 1
	text.Text = value
	text.TextColor3 = color or pale
	text.TextSize = fontSize
	text.Font = Enum.Font.Gotham
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Parent = parent
	return text
end

local function button(parent, caption, x, y, width, height, action, value)
	local control = Instance.new("TextButton")
	control.Size = UDim2.fromOffset(width, height)
	control.Position = UDim2.fromOffset(x, y)
	control.BackgroundColor3 = buttonColor
	control.Text = caption
	control.TextColor3 = pale
	control.Font = Enum.Font.GothamMedium
	control.TextSize = 14
	control.Parent = parent
	round(control, 5)
	control.Activated:Connect(function()
		if type(action) == "function" then action() else fire(action, value) end
	end)
	return control
end

local lobby = panel(UDim2.fromOffset(348, 317), UDim2.new(0, 14, 0.5, 0), Vector2.new(0, 0.5))
local title = label(lobby, "WalkATower", UDim2.fromOffset(280, 39), UDim2.fromOffset(16, 8), 34, gold)
title.Font = Enum.Font.Garamond
label(lobby, "Classe", UDim2.fromOffset(316, 19), UDim2.fromOffset(16, 51), 14, gold)
local classButtons = {
	Guerrier = button(lobby, "Guerrier", 16, 74, 153, 36, "class", "Guerrier"),
	Magicien = button(lobby, "Magicien", 178, 74, 154, 36, "class", "Magicien"),
}
local kit = label(lobby, "", UDim2.fromOffset(316, 22), UDim2.fromOffset(16, 114), 14)
label(lobby, "Difficulté solo", UDim2.fromOffset(316, 19), UDim2.fromOffset(16, 142), 14, gold)
local difficultyButtons = {}
for index, name in ipairs({ "Facile", "Normal", "Difficile", "Cauchemar" }) do
	difficultyButtons[name] = button(lobby, name, 16 + (index - 1) * 80, 165, 76, 35, "difficulty", name)
end
local begin = button(lobby, "Entrer dans la tour", 16, 212, 316, 42, "start")
local record = label(lobby, "", UDim2.fromOffset(316, 19), UDim2.fromOffset(16, 260), 14, gold)
local lobbyMessage = label(lobby, "", UDim2.fromOffset(316, 33), UDim2.fromOffset(16, 279), 12)
lobbyMessage.TextWrapped = true

local reopenPanel = panel(UDim2.fromOffset(144, 48), UDim2.fromOffset(14, 64))
reopenPanel.Visible = false
local function showLobby(show)
	lobbyOpen = show
	lobby.Visible = show
	reopenPanel.Visible = not show
end
button(lobby, "×", 296, 12, 36, 34, function() showLobby(false) end)
button(reopenPanel, "Menu solo", 4, 4, 136, 40, function() showLobby(true) end)

local hud = panel(UDim2.fromOffset(348, 201), UDim2.fromOffset(14, 14))
hud.Visible = false
local progress = label(hud, "", UDim2.fromOffset(320, 24), UDim2.fromOffset(14, 8), 17, gold)
local details = label(hud, "", UDim2.fromOffset(320, 20), UDim2.fromOffset(14, 33), 13)

local function bar(y, color)
	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(320, 20)
	track.Position = UDim2.fromOffset(14, y)
	track.BackgroundColor3 = Color3.fromRGB(42, 39, 51)
	track.ClipsDescendants = true
	track.Parent = hud
	round(track, 4)
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track
	local legend = label(track, "", UDim2.fromScale(1, 1), UDim2.fromOffset(7, 0), 12)
	legend.TextStrokeTransparency = 0.45
	return function(name, amount, total)
		track.Visible = total > 0
		fill.Size = UDim2.fromScale(total > 0 and math.clamp(amount / total, 0, 1) or 0, 1)
		legend.Text = string.format("%s   %d / %d", name, math.ceil(amount), total)
	end
end

local lifeBar = bar(60, Color3.fromRGB(132, 44, 58))
local manaBar = bar(84, Color3.fromRGB(62, 71, 154))
local xpBar = bar(108, Color3.fromRGB(121, 92, 40))
local bossBar = bar(132, Color3.fromRGB(133, 34, 77))
local message = label(hud, "", UDim2.fromOffset(320, 38), UDim2.fromOffset(14, 155), 13)
message.TextWrapped = true

local actions = panel(UDim2.fromOffset(348, 104), UDim2.new(1, -14, 0.36, 0), Vector2.new(1, 0))
actions.Visible = false
local attackButton = button(actions, "Attaquer", 8, 8, 142, 41, "attack")
local healthButton = button(actions, "Vie", 157, 8, 89, 41, "health")
local manaButton = button(actions, "Mana", 252, 8, 88, 41, "mana")
local nextButton = button(actions, "Monter", 8, 55, 142, 41, "next")
button(actions, "Retour au refuge", 157, 55, 183, 41, "leave")

local scales = {}
for _, frame in ipairs({ lobby, reopenPanel, hud, actions }) do
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	table.insert(scales, scale)
end
local mobile
local function layout()
	local size = gui.AbsoluteSize
	mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local value = math.clamp(math.min((size.X - 30) / 348, (size.Y - 14) / 317, 1), 0.38, 1)
	local compact = size.X < 740
	for _, scale in ipairs(scales) do scale.Scale = value end
	if compact and size.X > size.Y then
		local twoColumns = math.min(value, (size.X - 36) / 696)
		scales[3].Scale, scales[4].Scale = twoColumns, twoColumns
	end
	actions.Position = compact and size.X <= size.Y and UDim2.fromOffset(size.X - 14, math.ceil(201 * value) + 22)
		or UDim2.new(1, -14, 0.36, 0)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()

remote.OnClientEvent:Connect(function(data)
	local wasFighting = state and state.floor
	state = data
	local fighting = data.floor ~= nil
	if wasFighting and not fighting then lobbyOpen = true end
	if data.openLobby and not fighting then lobbyOpen = true end
	lobby.Visible = not fighting and lobbyOpen
	reopenPanel.Visible = not fighting and not lobbyOpen
	hud.Visible, actions.Visible = fighting, fighting
	if not fighting then
		for name, control in pairs(classButtons) do
			control.BackgroundColor3 = name == data.class and activeColor or buttonColor
		end
		for name, control in pairs(difficultyButtons) do
			control.BackgroundColor3 = name == data.difficulty and activeColor or buttonColor
		end
		kit.Text = data.weapon .. " · " .. data.gear .. " · " .. data.maxHealth .. " PV"
		record.Text = "Record de session   " .. data.best
		lobbyMessage.Text = data.message
		begin.Active = data.health > 0
		return
	end
	local seconds = data.elapsed
	progress.Text = string.format("Étage %d  ·  %s  ·  %02d:%02d", data.floor, data.difficulty, math.floor(seconds / 60), seconds % 60)
	details.Text = string.format("Niveau %d  ·  Ennemis restants %d  ·  Record %d", data.level, data.remaining, data.best)
	lifeBar("Vie", data.health, data.maxHealth)
	manaBar("Mana", data.mana, data.maxMana)
	xpBar("XP", data.xp, data.xpGoal)
	bossBar("Gardien", data.boss or 0, data.bossMax or 0)
	message.Text = data.message
	attackButton.Text = mobile and "Attaquer" or "Attaquer [F]"
	healthButton.Text = (mobile and "Vie " or "Vie [1] ") .. data.healthPotions
	manaButton.Text = (mobile and "Mana " or "Mana [2] ") .. data.manaPotions
	manaButton.Visible = data.maxMana > 0
	nextButton.Text = mobile and "Monter" or "Monter [N]"
	nextButton.Visible = data.remaining == 0
end)

local keys = {
	[Enum.KeyCode.F] = "attack",
	[Enum.KeyCode.One] = "health",
	[Enum.KeyCode.Two] = "mana",
	[Enum.KeyCode.N] = "next",
}
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not state or not state.floor then return end
	local action = keys[input.KeyCode]
	if action then
		fire(action)
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		fire("attack")
	end
end)
fire("sync")
