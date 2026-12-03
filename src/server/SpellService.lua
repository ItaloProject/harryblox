--// Sistema de feitiços (servidor): valida tudo que o cliente pede
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Projectiles = require(script.Parent:WaitForChild("Projectiles"))
local Wand = require(script.Parent:WaitForChild("Wand"))

local SpellService = {}

local learned = {} -- [player] = { [nomeDoFeitico] = true }
local lastCast = {} -- [player] = { [nomeDoFeitico] = tempo }

-- Funções públicas ------------------------------------------------------

function SpellService.LearnSpell(player, spellName)
	if not Config.Spells[spellName] then
		return false
	end
	learned[player] = learned[player] or {}
	if learned[player][spellName] then
		return false
	end
	learned[player][spellName] = true
	player:SetAttribute("Learned_" .. spellName, true)
	return true
end

function SpellService.KnowsSpell(player, spellName)
	return learned[player] ~= nil and learned[player][spellName] == true
end

-- Descarta os feitiços de quem saiu. Quem chama é o SaveService,
-- depois de copiar o progresso.
function SpellService.ForgetPlayer(player)
	learned[player] = nil
end

-- Lista dos feitiços aprendidos (usada pelo SaveService)
function SpellService.GetLearnedList(player)
	local list = {}
	for spellName in pairs(learned[player] or {}) do
		table.insert(list, spellName)
	end
	return list
end

local function hasWandEquipped(player)
	local character = player.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	return tool ~= nil and tool.Name == Wand.Name
end

local function getMana(player)
	return player:GetAttribute("Mana") or Config.MaxMana
end

-- Sobe a partir da parte atingida até achar o Model com Humanoid
local function findHumanoid(instance)
	local current = instance
	while current and current ~= Workspace do
		local humanoid = current:FindFirstChildOfClass("Humanoid")
		if humanoid then
			return humanoid, current
		end
		current = current.Parent
	end
	return nil
end

local function showBeam(from, to, color)
	local distance = (to - from).Magnitude
	if distance < 0.1 then
		return
	end

	local beam = Instance.new("Part")
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.CanTouch = false
	beam.Material = Enum.Material.Neon
	beam.Color = color
	beam.Size = Vector3.new(0.3, 0.3, distance)
	beam.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -distance / 2)
	beam.Parent = Workspace
	Debris:AddItem(beam, 0.25)
end

local function applyLumen(root)
	local light = Instance.new("PointLight")
	light.Color = Config.Spells.Lumen.Color
	light.Brightness = 2
	light.Range = 30
	light.Parent = root
	Debris:AddItem(light, 10)
end

local KNOCKBACK_TIME = 0.25 -- duração do empurrão, em segundos

-- Um impulso simples é freado pelo Humanoid; por isso força a velocidade por um instante
local function applyKnockback(targetRoot, direction, speed)
	local attachment = Instance.new("Attachment")
	attachment.Parent = targetRoot

	local push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.MaxForce = targetRoot.AssemblyMass * 2000
	push.VectorVelocity = direction * speed + Vector3.new(0, speed * 0.25, 0)
	push.Parent = targetRoot

	Debris:AddItem(push, KNOCKBACK_TIME)
	Debris:AddItem(attachment, KNOCKBACK_TIME)
end

local function applySpellEffect(spell, humanoid, targetModel, casterRoot)
	if spell.Damage > 0 then
		humanoid:TakeDamage(spell.Damage)
	end

	if spell.SlowDuration then
		-- Lido pelo PotionService (jogadores) e pelo EnemyService (inimigos)
		targetModel:SetAttribute("SlowedUntil", os.clock() + spell.SlowDuration)
	end

	if spell.Knockback then
		local targetRoot = targetModel:FindFirstChild("HumanoidRootPart")
		if targetRoot then
			local push = targetRoot.Position - casterRoot.Position
			push = Vector3.new(push.X, 0, push.Z)
			if push.Magnitude > 0 then
				applyKnockback(targetRoot, push.Unit, spell.Knockback)
			end
		end
	end
end

local function castSpell(player, spellName, targetPosition)
	if typeof(spellName) ~= "string" or typeof(targetPosition) ~= "Vector3" then
		return
	end

	local spell = Config.Spells[spellName]
	if not spell or not SpellService.KnowsSpell(player, spellName) then
		return
	end
	if not hasWandEquipped(player) then
		return
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	local now = os.clock()
	lastCast[player] = lastCast[player] or {}
	if now - (lastCast[player][spellName] or 0) < spell.Cooldown then
		return
	end

	if getMana(player) < spell.Mana then
		Remotes.Notify:FireClient(player, "Mana insuficiente")
		return
	end
	player:SetAttribute("Mana", getMana(player) - spell.Mana)
	lastCast[player][spellName] = now
	Wand.glow(character, spell.Color)

	if spellName == "Lumen" then
		applyLumen(root)
		return
	end

	local origin = root.Position + Vector3.new(0, 1.5, 0)
	local direction = targetPosition - origin
	if direction.Magnitude < 0.5 then
		return
	end
	direction = direction.Unit

	local ignore = { character }

	local function onHit(result)
		local humanoid, targetModel = findHumanoid(result.Instance)
		if humanoid and targetModel and humanoid.Health > 0 then
			-- Guarda quem causou o último dano, para dar a recompensa na morte
			targetModel:SetAttribute("LastHitByUserId", player.UserId)
			targetModel:SetAttribute("LastHitAt", os.clock())
			applySpellEffect(spell, humanoid, targetModel, root)
		end
	end

	if spell.Speed then
		-- Feitiço com projétil: viaja e acerta o primeiro alvo no caminho
		Projectiles.Launch(origin, direction, {
			speed = spell.Speed,
			maxDistance = spell.Range,
			color = spell.Color,
			ignore = ignore,
			onHit = onHit,
		})
		return
	end

	-- Feitiço instantâneo (Repelo): acerta na hora
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore

	local result = Workspace:Raycast(origin, direction * spell.Range, params)
	local endPosition = if result then result.Position else origin + direction * spell.Range
	showBeam(origin, endPosition, spell.Color)

	if result then
		onHit(result)
	end
end

local function startManaRegen()
	task.spawn(function()
		while true do
			task.wait(0.25)
			for _, player in Players:GetPlayers() do
				local maxMana = player:GetAttribute("MaxMana") or Config.MaxMana
				local mana = getMana(player)
				if mana < maxMana then
					local regen = Config.ManaRegenPerSecond + (player:GetAttribute("ManaRegenBonus") or 0)
					player:SetAttribute("Mana", math.min(maxMana, mana + regen * 0.25))
				end
			end
		end
	end)
end

local function onCharacterAdded(player)
	player:SetAttribute("Mana", Config.MaxMana)
	local backpack = player:WaitForChild("Backpack")
	local wand = Wand.create()
	wand.Parent = backpack
end

local function setupPlayer(player)
	learned[player] = learned[player] or {}
	lastCast[player] = {}
	SpellService.LearnSpell(player, Config.StarterSpell)
	player:SetAttribute("MaxMana", Config.MaxMana)

	player.CharacterAdded:Connect(function()
		onCharacterAdded(player)
	end)
	if player.Character then
		onCharacterAdded(player)
	end
end

-- API de inicialização ----------------------------------------------------

function SpellService.Init()
	Remotes.CastSpell.OnServerEvent:Connect(function(player, spellName, targetPosition)
		castSpell(player, spellName, targetPosition)
	end)

	for _, player in Players:GetPlayers() do
		setupPlayer(player)
	end
	Players.PlayerAdded:Connect(setupPlayer)
	Players.PlayerRemoving:Connect(function(player)
		lastCast[player] = nil
	end)

	startManaRegen()
end

return SpellService
