--// Poções: caldeirões espalhados pelo mundo dão efeitos temporários
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local FireKit = require(script.Parent:WaitForChild("FireKit"))

local BASE_WALK_SPEED = 16
local DRINK_COOLDOWN = 8

local PotionService = {}

local expiresAt = {} -- [player] = { [atributo] = tempoDeExpiracao }
local lastDrink = {} -- [player] = tempo

local potionNames = {}
for name in pairs(Config.Potions) do
	table.insert(potionNames, name)
end

local function applyPotion(player, potion)
	expiresAt[player] = expiresAt[player] or {}
	local expiry = os.clock() + potion.Duration
	expiresAt[player][potion.Attribute] = expiry
	player:SetAttribute(potion.Attribute, potion.Value)

	task.delay(potion.Duration, function()
		local current = expiresAt[player]
		-- Só zera se nenhuma poção nova renovou o efeito
		if current and current[potion.Attribute] == expiry then
			current[potion.Attribute] = nil
			player:SetAttribute(potion.Attribute, 0)
		end
	end)
end

local function drinkRandomPotion(player)
	local now = os.clock()
	if lastDrink[player] and now - lastDrink[player] < DRINK_COOLDOWN then
		Remotes.Notify:FireClient(player, "O caldeirão ainda está fervendo...")
		return
	end
	lastDrink[player] = now

	local name = potionNames[math.random(#potionNames)]
	local potion = Config.Potions[name]
	applyPotion(player, potion)
	Remotes.Notify:FireClient(player, "Você bebeu: " .. potion.Label)
end

-- Aplica velocidade base + bônus de poção, reduzida se o jogador estiver lento
local function updateWalkSpeeds()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			local bonus = player:GetAttribute("WalkSpeedBonus") or 0
			local slowedUntil = character:GetAttribute("SlowedUntil") or 0
			local multiplier = if os.clock() < slowedUntil then 0.4 else 1
			humanoid.WalkSpeed = (BASE_WALK_SPEED + bonus) * multiplier
		end
	end
end

local IRON = Color3.fromRGB(40, 40, 45)
local BREW = Color3.fromRGB(120, 230, 140)

-- Aparência: panela redonda sobre três pés, com lenha, fogo e poção borbulhando.
-- Nada disto colide: quem bloqueia a passagem é a peça invisível "Caldeirao".
local function dress(cauldron, position)
	local function piece(name, size, offset, color, material, shape)
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = shape or Enum.PartType.Block
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Size = size
		part.CFrame = CFrame.new(position) * offset
		part.Color = color
		part.Material = material
		part.Parent = cauldron
		return part
	end
	local function ball(name, diameter, offset, color, material)
		return piece(name, Vector3.new(diameter, diameter, diameter), CFrame.new(offset), color, material, Enum.PartType.Ball)
	end
	local function disc(name, radius, height, y, color, material)
		local offset = CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90))
		return piece(name, Vector3.new(height, radius * 2, radius * 2), offset, color, material, Enum.PartType.Cylinder)
	end

	ball("Bojo", 3, Vector3.new(0, 1.7, 0), IRON, Enum.Material.Metal)
	disc("Borda", 1.35, 0.4, 2.85, IRON, Enum.Material.Metal)
	disc("Pocao", 1.15, 0.12, 3.08, BREW, Enum.Material.Neon)
	for i = 0, 2 do
		local angle = i / 3 * math.pi * 2
		local around = Vector3.new(math.cos(angle), 0, math.sin(angle))
		piece("Pe", Vector3.new(0.35, 1, 0.35), CFrame.new(around * 1 + Vector3.new(0, 0.5, 0)), IRON, Enum.Material.Metal)
		local log = CFrame.new(0, 0.2, 0) * CFrame.Angles(0, angle, 0)
		piece("Lenha", Vector3.new(3.4, 0.35, 0.35), log, Color3.fromRGB(80, 50, 30), Enum.Material.Wood)
	end
	for _, bubble in { { -0.5, 3.35, 0.2, 0.45 }, { 0.45, 3.7, -0.3, 0.35 }, { 0.1, 4.25, 0.35, 0.25 } } do
		ball("Bolha", bubble[4], Vector3.new(bubble[1], bubble[2], bubble[3]), BREW, Enum.Material.Neon)
	end

	FireKit.small(cauldron, position + Vector3.new(0, 0.45, 0))

	-- vapor colorido saindo da poção
	local steam = Instance.new("ParticleEmitter")
	steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	steam.Color = ColorSequence.new(BREW)
	steam.Size = NumberSequence.new(0.6, 1.8)
	steam.Transparency = NumberSequence.new(0.6, 1)
	steam.Lifetime = NumberRange.new(1.4, 2.2)
	steam.Speed = NumberRange.new(0.8, 1.4)
	steam.Rate = 6
	steam.LightEmission = 0.5
	steam.Parent = cauldron:FindFirstChild("Pocao")

	local light = Instance.new("PointLight")
	light.Color = BREW
	light.Range = 12
	light.Brightness = 1.2
	light.Parent = cauldron
end

function PotionService.SpawnCauldron(folder, position)
	local cauldron = Instance.new("Part")
	cauldron.Name = "Caldeirao"
	cauldron.Anchored = true
	cauldron.Size = Vector3.new(2.8, 3, 2.8)
	cauldron.Position = position + Vector3.new(0, 1.5, 0)
	cauldron.Transparency = 1
	cauldron.Parent = folder
	dress(cauldron, position)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Mexer o caldeirão"
	prompt.ObjectText = "Caldeirão de poções"
	prompt.HoldDuration = 0.5
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = cauldron

	prompt.Triggered:Connect(drinkRandomPotion)
end

function PotionService.Init()
	Players.PlayerRemoving:Connect(function(player)
		expiresAt[player] = nil
		lastDrink[player] = nil
	end)

	task.spawn(function()
		while true do
			updateWalkSpeeds()
			task.wait(0.5)
		end
	end)
end

return PotionService
