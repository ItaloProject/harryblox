--// Paisagem: terreno, montanhas, caminhos, ruínas, floresta e iluminação. O que
--// muda no terreno em cada região vem da planta em regions/
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))
local Ambience = require(script.Parent:WaitForChild("Ambience"))
local Flora = require(script.Parent:WaitForChild("Flora"))

local NatureBuilder = {}

local NEON = Enum.Material.Neon
local WOOD = Color3.fromRGB(110, 75, 48)

local random
local paths = {} -- { { a = Vector3, b = Vector3 } }

-- A superfície do terreno liso aparece 2 studs acima do topo do bloco preenchido.
-- Preenchendo até aqui, o chão fica em y = 0, onde os objetos são apoiados.
local GROUND_TOP = -2

-- Sem as folhas altas do material Grass, que encobriam os pés e os inimigos
local GRASS = Enum.Material.LeafyGrass

local function distanceToPaths(point)
	local best = math.huge
	for _, path in paths do
		local a, b = path.a, path.b
		local ab = b - a
		local t = math.clamp((point - a):Dot(ab) / ab:Dot(ab), 0, 1)
		best = math.min(best, (point - (a + ab * t)).Magnitude)
	end
	return best
end

-- Troca a grama por outro material num círculo, sem alterar o relevo
local function paintDisc(ground, center, radius, material)
	for x = math.floor((center.X - radius) / 4) * 4, center.X + radius, 4 do
		local offset = x + 2 - center.X
		local half = math.sqrt(math.max(radius * radius - offset * offset, 0))
		local from = math.floor((center.Z - half) / 4) * 4
		local to = math.ceil((center.Z + half) / 4) * 4
		if to > from then
			local region = Region3.new(Vector3.new(x, -8, from), Vector3.new(x + 4, 4, to))
			ground:ReplaceMaterial(region, 4, GRASS, material)
		end
	end
end

-- Aplica uma operação de terreno pedida pela planta das regiões
local function apply(ground, op)
	local material = Enum.Material[op.material]
	if op.kind == "box" then
		local size = Vector3.new(op.maxX - op.minX, op.maxY - op.minY, op.maxZ - op.minZ)
		local center = Vector3.new(op.minX + op.maxX, op.minY + op.maxY, op.minZ + op.maxZ) / 2
		ground:FillBlock(CFrame.new(center), size, material)
	elseif op.kind == "ball" then
		ground:FillBall(Vector3.new(op.x, op.y, op.z), op.radius, material)
	elseif op.kind == "cylinder" then
		ground:FillCylinder(CFrame.new(op.x, op.y, op.z), op.height, op.radius, material)
	elseif op.kind == "paint" then
		paintDisc(ground, Vector3.new(op.x, 0, op.z), op.radius, material)
	end
end

local function terrain(plan, clearing)
	local ground = Workspace.Terrain
	local size = Config.World.Size
	ground:Clear()
	-- Em quatro partes, para não preencher um bloco grande demais de uma vez
	local quarter = size / 2
	for _, x in { -quarter / 2, quarter / 2 } do
		for _, z in { -quarter / 2, quarter / 2 } do
			ground:FillBlock(CFrame.new(x, GROUND_TOP - 12, z), Vector3.new(quarter, 24, quarter), GRASS)
		end
	end

	-- Montanhas em volta, fechando o horizonte: base larga, corpo mais estreito e
	-- ponta escalonada, para a silhueta não ler como bola lisa
	local function ridge(center, radius, detailed)
		local tangent = Vector3.new(-center.Z, 0, center.X).Unit
		ground:FillBall(center, radius, Enum.Material.Rock)
		if detailed then
			-- Um ombro de cada lado alonga a crista; sem eles a montanha vira bola
			local side = if random:NextNumber() < 0.5 then 1 else -1
			ground:FillBall(center + tangent * radius * 0.55 * side, radius * 0.55, Enum.Material.Rock)
			ground:FillBall(center + Vector3.new(0, radius * 0.55, 0), radius * 0.55, Enum.Material.Rock)
		else
			ground:FillBall(center + Vector3.new(0, radius * 0.5, 0), radius * 0.5, Enum.Material.Rock)
		end
		ground:FillBall(center + Vector3.new(0, radius * 1.05, 0), radius * 0.34, Enum.Material.Snow)
		if detailed then
			-- Pico angular: bloco estreito de neve, em vez da bola lisa
			local top = center + Vector3.new(0, radius * 1.35, 0)
			ground:FillBlock(CFrame.new(top), Vector3.new(radius * 0.42, radius * 0.55, radius * 0.42), Enum.Material.Snow)
		end
	end
	local count = 72
	for i = 0, count - 1 do
		local angle = i / count * math.pi * 2
		local distance = random:NextNumber(940, 1000)
		local radius = random:NextNumber(80, 170)
		local center = Vector3.new(math.cos(angle) * distance, random:NextNumber(-30, 0), math.sin(angle) * distance)
		ridge(center, radius, true)
	end
	-- Anel mais perto e mais baixo, com as mesmas camadas, para dar profundidade.
	-- Longe o bastante para não levantar o chão da floresta nem das trilhas
	for i = 0, 47 do
		local angle = i / 48 * math.pi * 2 + random:NextNumber(-0.04, 0.04)
		local distance = random:NextNumber(820, 900)
		local radius = random:NextNumber(40, 75)
		local center = Vector3.new(math.cos(angle) * distance, random:NextNumber(-20, 0), math.sin(angle) * distance)
		ridge(center, radius, false)
	end

	for _, op in plan.terrain do
		apply(ground, op)
	end

	for _, path in paths do
		local a, b = path.a, path.b
		local length = (b - a).Magnitude
		for step = 0, math.ceil(length / 3) do
			local point = a:Lerp(b, math.min(step * 3 / length, 1))
			-- Alinhado à grade de 4 studs do terreno; fora dela a grama não é trocada
			local x = math.round(point.X / 4) * 4
			local z = math.round(point.Z / 4) * 4
			-- raso: o túnel secreto corre por baixo das estradas
			ground:FillBlock(CFrame.new(x, GROUND_TOP - plan.pathDepth / 2, z), Vector3.new(8, plan.pathDepth, 8), Enum.Material.Cobblestone)
		end
	end

	-- Sob o castelo não há terreno: ali ficam o piso térreo e o subsolo
	-- O vão fica dentro do piso do castelo (x -180..180, z -250..120), na grade de 4
	ground:FillBlock(CFrame.new(0, -12, -66), Vector3.new(352, 24, 364), Enum.Material.Air)

	paintDisc(ground, clearing, 26, Enum.Material.Slate)
end

local function ruins(parent, clearing)
	local stone = Color3.fromRGB(175, 170, 160)
	for i = 0, 9 do
		local angle = i / 10 * math.pi * 2
		local base = clearing + Vector3.new(math.cos(angle) * 21, 0, math.sin(angle) * 21)
		-- Deixa livre o lado por onde o caminho chega
		if distanceToPaths(base) > 8 then
			local height = random:NextNumber(4, 16)
			Kit.column(parent, "Ruina", base, 1.8, height, stone, Enum.Material.Marble)
			Kit.box(parent, "Capitel", base.X - 2.4, base.X + 2.4, height, height + 1, base.Z - 2.4, base.Z + 2.4, stone, Enum.Material.Marble)
		end
	end
	local rune = Kit.decor(Kit.column(parent, "Runa", clearing, 6, 0.2, Color3.fromRGB(180, 120, 255), NEON))
	rune.Transparency = 0.4
	Kit.light(rune, rune.Color, 30, 1.2)

	local signX = clearing.X + 50
	local signZ = clearing.Z + 32
	local sign = Kit.box(parent, "Placa", signX, signX + 0.4, 4, 7, signZ, signZ + 10, WOOD, Enum.Material.WoodPlanks)
	Kit.sign(sign, Enum.NormalId.Right, "Bosque Sussurrante")
	Kit.column(parent, "Poste", Vector3.new(signX + 0.2, 0, signZ + 5), 0.35, 4, WOOD, Enum.Material.Wood)
end

local function mushroom(parent, position)
	local color = if random:NextInteger(1, 2) == 1 then Color3.fromRGB(90, 230, 220) else Color3.fromRGB(210, 130, 255)
	local height = random:NextNumber(0.8, 1.8)
	Kit.decor(Kit.column(parent, "Haste", position, 0.25, height, Color3.fromRGB(225, 220, 200)))
	Kit.decor(Kit.ball(parent, "Cogumelo", position + Vector3.new(0, height, 0), height * 0.9, color, NEON))
end

local function randomPoint(zone)
	return Vector3.new(random:NextNumber(zone.MinX, zone.MaxX), 0, random:NextNumber(zone.MinZ, zone.MaxZ))
end

-- Retorna a posição dos troncos, para os inimigos não nascerem dentro deles
local function forest(parent, plan, clearing)
	local trunks = {}
	local zones = Config.World.ForestZones

	local function isFree(point, spacing)
		if distanceToPaths(point) < 12 or (point - clearing).Magnitude < 32 then
			return false
		end
		for _, zone in plan.noTrees do
			-- folga para a copa não avançar sobre o lugar
			if point.X > zone.minX - 6 and point.X < zone.maxX + 6 and point.Z > zone.minZ - 6 and point.Z < zone.maxZ + 6 then
				return false
			end
		end
		for _, other in trunks do
			if (point - other).Magnitude < spacing then
				return false
			end
		end
		return true
	end

	local attempts = 0
	while #trunks < Config.World.TreeCount and attempts < Config.World.TreeCount * 5 do
		attempts += 1
		local point = randomPoint(zones[random:NextInteger(1, #zones)])
		if isFree(point, 12) then
			Flora.tree(parent, random, point)
			table.insert(trunks, point)
		end
	end

	for _ = 1, 200 do
		local point = randomPoint(zones[random:NextInteger(1, #zones)])
		if isFree(point, 3) then
			mushroom(parent, point)
		end
	end

	return trunks
end

-- plan = resultado de regions/Map. Retorna a posição dos troncos
function NatureBuilder.Build(folder, plan)
	random = Random.new(Config.World.Seed)
	local clearing = Vector3.new(plan.clearing.x, 0, plan.clearing.z)
	paths = {}
	for _, path in plan.paths do
		table.insert(paths, { a = Vector3.new(path[1][1], 0, path[1][2]), b = Vector3.new(path[2][1], 0, path[2][2]) })
	end

	local nature = Instance.new("Folder")
	nature.Name = "Natureza"
	nature.Parent = folder

	terrain(plan, clearing)
	ruins(nature, clearing)
	local trunks = forest(nature, plan, clearing)
	-- Sorteio próprio, para o enfeite do campo não mudar o lugar das árvores
	Flora.decorate(nature, Random.new(Config.World.Seed + 91), plan)
	Ambience.apply()

	return trunks
end

return NatureBuilder
