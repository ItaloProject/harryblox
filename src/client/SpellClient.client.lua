--// Cliente: seleção de feitiços, lançamento com a varinha e HUD
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local spellOrder = Config.SpellOrder
local selectedIndex = 1

local KEY_TO_INDEX = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
}

-- HUD ---------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "HarrybloxHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function createLabel(name, position, size)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	label.BackgroundTransparency = 0.3
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.Text = ""
	label.Parent = gui
	return label
end

local spellLabel = createLabel("Spell", UDim2.new(0.5, -150, 1, -90), UDim2.fromOffset(300, 32))
local notifyLabel = createLabel("Notify", UDim2.new(0.5, -200, 0, 20), UDim2.fromOffset(400, 32))
notifyLabel.Visible = false -- só aparece quando há uma mensagem

local manaBack = Instance.new("Frame")
manaBack.Name = "ManaBack"
manaBack.Position = UDim2.new(0.5, -150, 1, -50)
manaBack.Size = UDim2.fromOffset(300, 14)
manaBack.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
manaBack.BorderSizePixel = 0
manaBack.Parent = gui

local manaFill = Instance.new("Frame")
manaFill.Name = "ManaFill"
manaFill.Size = UDim2.fromScale(1, 1)
manaFill.BackgroundColor3 = Color3.fromRGB(70, 140, 255)
manaFill.BorderSizePixel = 0
manaFill.Parent = manaBack

local function refreshHUD()
	local spellName = spellOrder[selectedIndex]
	local known = player:GetAttribute("Learned_" .. spellName) and "" or " (não aprendido)"
	spellLabel.Text = string.format("%d - %s%s", selectedIndex, spellName, known)

	local maxMana = player:GetAttribute("MaxMana") or Config.MaxMana
	local mana = player:GetAttribute("Mana") or maxMana
	manaFill.Size = UDim2.fromScale(math.clamp(mana / maxMana, 0, 1), 1)
end

local notifyToken = 0
local function notify(message)
	notifyToken += 1
	local token = notifyToken
	notifyLabel.Text = message
	notifyLabel.Visible = true
	task.delay(3, function()
		if notifyToken == token then
			notifyLabel.Visible = false
		end
	end)
end

-- Conversas ---------------------------------------------------------------

-- Caixa com a fala de quem ensina; quebra linhas e cabe em telas estreitas
local dialogueBox = createLabel("Dialogue", UDim2.new(0.5, 0, 1, -104), UDim2.new(0.9, 0, 0, 96))
dialogueBox.AnchorPoint = Vector2.new(0.5, 1)
dialogueBox.TextWrapped = true
dialogueBox.RichText = true
dialogueBox.Font = Enum.Font.Gotham
dialogueBox.TextSize = 17
dialogueBox.Visible = false

local dialogueLimit = Instance.new("UISizeConstraint")
dialogueLimit.MaxSize = Vector2.new(560, 140)
dialogueLimit.Parent = dialogueBox

local dialoguePadding = Instance.new("UIPadding")
dialoguePadding.PaddingLeft = UDim.new(0, 12)
dialoguePadding.PaddingRight = UDim.new(0, 12)
dialoguePadding.Parent = dialogueBox

local dialogueToken = 0
Remotes.Dialogue.OnClientEvent:Connect(function(name, line)
	dialogueToken += 1
	local token = dialogueToken
	dialogueBox.Text = string.format('<font color="#ffe8a0"><b>%s</b></font>\n%s', name, line)
	dialogueBox.Visible = true
	task.delay(7, function()
		if dialogueToken == token then
			dialogueBox.Visible = false
		end
	end)
end)

-- Entrada -----------------------------------------------------------------

local function hasWandEquipped()
	local character = player.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	return tool ~= nil and tool.Name == "Varinha"
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	local index = KEY_TO_INDEX[input.KeyCode]
	if index then
		selectedIndex = index
		refreshHUD()
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 and hasWandEquipped() then
		local spellName = spellOrder[selectedIndex]
		if not player:GetAttribute("Learned_" .. spellName) then
			notify("Você ainda não aprendeu " .. spellName)
			return
		end
		-- O servidor valida cooldown, mana e alcance; o cliente só envia o pedido
		Remotes.CastSpell:FireServer(spellName, mouse.Hit.Position)
	end
end)

player:GetAttributeChangedSignal("Mana"):Connect(refreshHUD)
player:GetAttributeChangedSignal("MaxMana"):Connect(refreshHUD)
player.AttributeChanged:Connect(function(name)
	if string.sub(name, 1, 8) == "Learned_" then
		refreshHUD()
	end
end)
Remotes.Notify.OnClientEvent:Connect(notify)

refreshHUD()
