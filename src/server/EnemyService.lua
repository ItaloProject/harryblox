--// Inimigos (Espreitadores): vagam pelo mundo, perseguem e atacam jogadores próximos
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Enemy = Config.Enemy
local RewardService = require(script.Parent:WaitForChild("RewardService"))
local Costume = require(script.Parent:WaitForChild("Costume"))

local EnemyService = {}

local random = Random.new()
local enemies = {} -- registros dos inimigos
local folder
local pickSpot -- função que devolve um ponto aleatório no chão
local safeZones -- onde os jogadores estão protegidos

local CLOAK = Color3.fromRGB(32, 22, 48)
local SHADOW = Color3.fromRGB(14, 10, 22)
local EYES = Color3.fromRGB(255, 45, 45)

-- Aparência de assombração encapuzada. É só enfeite: a área de acerto continua
-- sendo o corpo (root) e a cabeça.
local function dressCreature(root, head)
	Costume.attach(root, "Ombros", Vector3.new(2.8, 0.5, 1.6), CFrame.new(0, 0.85, 0), CLOAK)
	for i = 0, 2 do
		local size = Vector3.new(2.2 + i * 0.4, 0.45, 1.25 + i * 0.35)
		Costume.attach(root, "Manto", size, CFrame.new(0, -0.05 - i * 0.37, 0), CLOAK)
	end

	Costume.attach(head, "Capuz", Vector3.new(2, 0.3, 1.8), CFrame.new(0, 0.85, 0.05), CLOAK)
	Costume.attach(head, "Capuz", Vector3.new(2, 1.8, 0.3), CFrame.new(0, 0.05, 0.85), CLOAK)
	for _, side in { -1, 1 } do
		Costume.attach(head, "Capuz", Vector3.new(0.25, 1.8, 1.55), CFrame.new(side * 0.9, 0.05, -0.05), CLOAK)

		local eye = Vector3.new(0.3, 0.2, 0.2)
		Costume.attach(head, "Olho", eye, CFrame.new(side * 0.32, 0.08, -0.78), EYES, Enum.Material.Neon)

		local arm = CFrame.new(side * 1.55, 0.05, -0.2) * CFrame.Angles(math.rad(30), 0, math.rad(side * 16))
		Costume.attach(root, "Braco", Vector3.new(0.45, 1.8, 0.45), arm, CLOAK)
		Costume.attach(root, "Garra", Vector3.new(0.3, 0.5, 0.3), arm * CFrame.new(0, -1.1, 0), EYES, Enum.Material.Neon)
	end
	Costume.attach(head, "Ponta", Vector3.new(0.9, 0.5, 0.9), CFrame.new(0, 1.15, 0.5) * CFrame.Angles(math.rad(35), 0, 0), CLOAK)

	local glow = Instance.new("PointLight")
	glow.Color = EYES
	glow.Range = 8
	glow.Brightness = 1.2
	glow.Parent = head
end

local function createModel(position)
	local model = Instance.new("Model")
	model.Name = Enemy.Name

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Color = CLOAK
	root.Material = Enum.Material.Fabric
	root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.6, 1.6, 1.4)
	head.Color = SHADOW -- rosto escondido na sombra do capuz
	head.CFrame = root.CFrame * CFrame.new(0, 1.8, 0)
	head.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = head
	weld.Parent = root

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = Enemy.MaxHealth
	humanoid.Health = Enemy.MaxHealth
	humanoid.WalkSpeed = Enemy.WalkSpeed
	humanoid.DisplayName = Enemy.Name
	humanoid.Parent = model

	dressCreature(root, head)

	model.PrimaryPart = root
	return model, humanoid, root
end

local KILL_CREDIT_WINDOW = 10 -- segundos após o último acerto para contar como abate

-- Dá a recompensa a quem acertou o inimigo por último, se foi recentemente
local function awardKill(model)
	local userId = model:GetAttribute("LastHitByUserId")
	local hitAt = model:GetAttribute("LastHitAt") or 0
	if not userId or os.clock() - hitAt > KILL_CREDIT_WINDOW then
		return
	end

	local killer = Players:GetPlayerByUserId(userId)
	if killer then
		RewardService.Grant(killer, Enemy.Reward, Enemy.Name .. " derrotado")
	end
end

local spawnEnemy

spawnEnemy = function(position)
	local model, humanoid, root = createModel(position)
	model.Parent = folder
	-- A física do inimigo fica sempre no servidor; senão o jogador próximo
	-- assume o controle e o empurrão do Repelo se perde
	root:SetNetworkOwner(nil)

	local enemy = {
		model = model,
		humanoid = humanoid,
		root = root,
		home = position,
		lastAttack = 0,
		nextWander = 0,
		dead = false,
	}
	table.insert(enemies, enemy)

	humanoid.Died:Connect(function()
		enemy.dead = true
		awardKill(model)
		task.delay(3, function()
			model:Destroy()
		end)
		task.delay(Enemy.RespawnTime, function()
			spawnEnemy(pickSpot() or enemy.home)
		end)
	end)
end

-- Dentro das muralhas, na vila e nas estufas o jogador está protegido
local function isSafe(position)
	for _, zone in safeZones do
		if position.X > zone.minX and position.X < zone.maxX and position.Z > zone.minZ and position.Z < zone.maxZ then
			return true
		end
	end
	return false
end

-- Jogador vivo mais próximo dentro do alcance de percepção
local function nearestPlayer(position, range)
	local bestCharacter, bestDistance = nil, range
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 and not isSafe(root.Position) then
			local distance = (root.Position - position).Magnitude
			if distance < bestDistance then
				bestCharacter = character
				bestDistance = distance
			end
		end
	end
	return bestCharacter
end

local function updateEnemy(enemy, now)
	local humanoid, root = enemy.humanoid, enemy.root
	if humanoid.Health <= 0 then
		return
	end

	-- Glacio deixa o inimigo lento
	local slowedUntil = enemy.model:GetAttribute("SlowedUntil") or 0
	humanoid.WalkSpeed = if now < slowedUntil then Enemy.WalkSpeed * 0.4 else Enemy.WalkSpeed

	local target = nearestPlayer(root.Position, Enemy.AggroRange)
	if not target then
		-- Sem alvo: vaga perto de onde nasceu
		if now >= enemy.nextWander then
			enemy.nextWander = now + random:NextNumber(4, 8)
			local offset = Vector3.new(random:NextNumber(-12, 12), 0, random:NextNumber(-12, 12))
			humanoid:MoveTo(enemy.home + offset)
		end
		return
	end

	local targetRoot = target:FindFirstChild("HumanoidRootPart")
	humanoid:MoveTo(targetRoot.Position)

	local distance = (targetRoot.Position - root.Position).Magnitude
	if distance <= Enemy.AttackRange and now - enemy.lastAttack >= Enemy.AttackCooldown then
		enemy.lastAttack = now
		local targetHumanoid = target:FindFirstChildOfClass("Humanoid")
		if targetHumanoid then
			targetHumanoid:TakeDamage(Enemy.AttackDamage)
		end
	end
end

local function updateAll()
	local now = os.clock()
	for i = #enemies, 1, -1 do
		local enemy = enemies[i]
		if enemy.dead then
			table.remove(enemies, i)
		else
			updateEnemy(enemy, now)
		end
	end
end

-- world: o que WorldService.Build devolve
function EnemyService.Init(world)
	safeZones = world.SafeZones
	folder = Instance.new("Folder")
	folder.Name = "Inimigos"
	folder.Parent = world.Folder
	pickSpot = world.RandomEnemyPosition

	for _ = 1, Enemy.Count do
		local position = pickSpot()
		if position then
			spawnEnemy(position)
		end
	end

	task.spawn(function()
		while true do
			updateAll()
			task.wait(0.2)
		end
	end)
end

return EnemyService
