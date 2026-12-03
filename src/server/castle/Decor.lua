--// Enfeites do castelo: torres, telhados, janelas, mobília leve e luzes
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent:WaitForChild("Props"))
local Cellar = require(script.Parent:WaitForChild("Cellar"))

local Decor = {}

local STONE = Color3.fromRGB(160, 152, 145)
local DARK_STONE = Color3.fromRGB(115, 108, 105)
local MARBLE = Color3.fromRGB(225, 220, 210)
local ROOF = Color3.fromRGB(55, 50, 100)
local WOOD = Color3.fromRGB(100, 66, 40)
local DARK_WOOD = Props.DARK_WOOD
local GLOW = Props.GLOW
local LAMP = Props.LAMP
local PURPLE = Props.PURPLE

local BRICK = Enum.Material.Brick
local SLATE = Enum.Material.Slate
local PLANKS = Enum.Material.WoodPlanks
local NEON = Enum.Material.Neon
local MARBLE_STONE = Enum.Material.Marble
local FABRIC = Enum.Material.Fabric

-- Ordens, na mesma ordem das cores das vestes (Config.Outfit.TrimColors)
local ORDERS = { "Sol", "Maré", "Bosque", "Brasa" }

local random

local box = Props.box
local window = Props.window

-- base: altura em que a torre começa (as que ficam sobre um telhado ganham apoio)
local function tower(parent, x, z, radius, height, base)
	base = base or 0
	Kit.column(parent, "Torre", Vector3.new(x, base, z), radius, height - base, STONE, BRICK)
	if base > 0 then
		for i = 1, 3 do
			Kit.decor(Kit.column(parent, "Misula", Vector3.new(x, base - i * 1.4, z), radius - i * 1.8, 1.4, DARK_STONE, SLATE))
		end
	end
	Kit.column(parent, "Beiral", Vector3.new(x, height, z), radius + 1.5, 3, DARK_STONE, SLATE)
	Kit.cone(parent, Vector3.new(x, height + 3, z), radius + 2, radius * 2.2, ROOF, SLATE)

	local edge = radius - 0.1
	for y = math.max(18, base + 8), height - 10, 18 do
		window(parent, x + edge - 0.3, x + edge + 0.2, y, y + 7, z - 1.5, z + 1.5)
		window(parent, x - edge - 0.2, x - edge + 0.3, y, y + 7, z - 1.5, z + 1.5)
		window(parent, x - 1.5, x + 1.5, y, y + 7, z + edge - 0.3, z + edge + 0.2)
		window(parent, x - 1.5, x + 1.5, y, y + 7, z - edge - 0.2, z - edge + 0.3)
	end
end

-- Telhado de duas águas com a cumeeira no sentido norte-sul
local function roof(parent, halfWidth, baseY, height, minZ, maxZ)
	for _, side in { -1, 1 } do
		local size = Vector3.new(maxZ - minZ, height, halfWidth)
		local cframe = CFrame.new(side * halfWidth / 2, baseY + height / 2, (minZ + maxZ) / 2)
			* CFrame.Angles(0, math.rad(-90 * side), 0)
		Kit.wedge(parent, "Telhado", size, cframe, ROOF, SLATE)
	end
	Props.roofTrim(parent, "z", minZ, maxZ, -halfWidth, halfWidth, baseY, height, Props.FRAME, Enum.Material.Limestone)
end

local function exterior(parent, layout)
	-- As Torres das Ordens e o Observatório vêm de castle/Towers e TowersDecor
	for _, x in { -70, 70 } do
		tower(parent, x, -256, 10, 76)
	end
	-- Sobre os telhados das alas, para não tapar as portas do pátio
	for _, x in { -62, 62 } do
		tower(parent, x, -40, 7, 96, layout.Levels.HallTop + layout.Levels.Slab)
	end
	for _, x in { -20, 20 } do
		tower(parent, x, 119, 7, 42)
	end

	roof(parent, 59, layout.Levels.HallTop + 1.5, 26, -134, -36)
	roof(parent, 59, layout.Levels.GreatTop + 1.5, 30, -249, -132)

	-- Ameias sobre a muralha
	local top = layout.Levels.Ground + 30
	for x = -120, 120, 12 do
		if math.abs(x) > 30 then
			box(parent, "Ameia", x - 3, x + 3, top, top + 3.5, 116, 120, DARK_STONE, BRICK)
		end
		box(parent, "Ameia", x - 3, x + 3, top, top + 3.5, -250, -246, DARK_STONE, BRICK)
	end
	for z = -216, 60, 12 do
		box(parent, "Ameia", -180, -176, top, top + 3.5, z - 3, z + 3, DARK_STONE, BRICK)
		box(parent, "Ameia", 176, 180, top, top + 3.5, z - 3, z + 3, DARK_STONE, BRICK)
	end

	-- Nome da escola sobre o portão, dos dois lados
	local outer = box(parent, "PlacaPortao", -12, 12, 22, 28, 120, 120.3, DARK_WOOD, PLANKS)
	Kit.sign(outer, Enum.NormalId.Back, Config.World.SchoolName)
	local inner = box(parent, "PlacaPortao", -12, 12, 22, 28, 115.7, 116, DARK_WOOD, PLANKS)
	Kit.sign(inner, Enum.NormalId.Front, Config.World.SchoolName)

	-- Fachada da escadaria, virada para o pátio
	for _, x in { -40, -24, 24, 40 } do
		for _, y in { 8, 30, 50 } do
			window(parent, x - 3, x + 3, y, y + 12, -38.1, -37.8)
		end
	end
	window(parent, -8, 8, 30, 62, -38.1, -37.8)
end

local function lampPost(parent, x, z, floor)
	Kit.column(parent, "Poste", Vector3.new(x, floor, z), 0.35, 8, DARK_WOOD, Enum.Material.Wood)
	local flame = Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, floor + 8.7, z), 1.4, GLOW, NEON))
	Kit.light(flame, GLOW, 28, 1.2)
end

local function courtyard(parent, layout)
	local floor = layout.Levels.Ground

	Kit.column(parent, "Fonte", Vector3.new(0, floor, 30), 9, 1.6, MARBLE, Enum.Material.Marble)
	local water = Kit.column(parent, "Agua", Vector3.new(0, floor + 1.6, 30), 8, 0.2, Color3.fromRGB(80, 160, 220), Enum.Material.Glass)
	water.Transparency = 0.3
	Kit.column(parent, "Pilar", Vector3.new(0, floor, 30), 1.4, 8, MARBLE, Enum.Material.Marble)
	local crystalFrame = CFrame.new(0, floor + 11, 30) * CFrame.Angles(math.rad(45), 0, math.rad(45))
	local crystal = Kit.decor(Kit.block(parent, "Cristal", Vector3.new(2.4, 2.4, 2.4), crystalFrame, Color3.fromRGB(150, 220, 255), NEON))
	Kit.light(crystal, crystal.Color, 34, 1.5)

	-- Arcadas dos dois lados do pátio
	for _, x in { -90, 90 } do
		for z = -24, 104, 16 do
			Kit.column(parent, "Coluna", Vector3.new(x, floor, z), 1.5, 16, MARBLE, Enum.Material.Marble)
		end
		Kit.box(parent, "Arcada", x - 2, x + 2, floor + 16, floor + 19, -26, 106, STONE, BRICK)
		for z = -16, 96, 32 do
			local flame = Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, floor + 14.4, z), 1.2, GLOW, NEON))
			Kit.light(flame, GLOW, 24, 1)
		end
	end

	for _, x in { -24, 24 } do
		for _, z in { -12, 52, 96 } do
			lampPost(parent, x, z, floor)
		end
	end

	box(parent, "Calcada", -8, 8, floor, floor + 0.08, 40, 118, DARK_STONE, SLATE)
	box(parent, "Calcada", -8, 8, floor, floor + 0.08, -38, 20, DARK_STONE, SLATE)
end

-- Parede norte da escadaria: relógio, estandartes, quadros e vitrais
local function northWall(parent, levels)
	local face = -128
	local first, second = levels.First, levels.Second

	-- Térreo: armaduras ao lado da porta e quadros
	for _, side in { -1, 1 } do
		Props.armor(parent, side * 12, -126.4, levels.Ground)
		for _, x in { 22, 34, 46 } do
			Props.paintingAcross(parent, random, face, 1, side * x, 9)
			Props.paintingAcross(parent, random, face, 1, side * x, first + 8)
		end
		Props.paintingAcross(parent, random, face, 1, side * 11, first + 8)
		window(parent, side * 46 - 3, side * 46 + 3, second + 8, second + 19, face, face + 0.3)
	end

	-- Estandartes das quatro Ordens
	for index, x in { -34, -21, 21, 34 } do
		local color = Config.Outfit.TrimColors[index]
		box(parent, "Haste", x - 4.6, x + 4.6, second + 17, second + 17.6, face, face + 0.6, DARK_WOOD, PLANKS)
		local banner = box(parent, "Estandarte", x - 4, x + 4, second - 1, second + 17, face, face + 0.3, color, FABRIC)
		Kit.sign(banner, Enum.NormalId.Back, ORDERS[index])
	end

	-- Relógio grande no centro
	local center = Vector3.new(0, second + 9, face)
	local function disc(name, radius, depth, color, material)
		local frame = CFrame.new(center + Vector3.new(0, 0, depth / 2)) * CFrame.Angles(0, math.rad(90), 0)
		local part = Kit.decor(Kit.block(parent, name, Vector3.new(depth, radius * 2, radius * 2), frame, color, material))
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(depth, radius * 2, radius * 2)
		return part
	end
	disc("Aro", 11, 0.4, Props.GOLD, Enum.Material.Metal)
	disc("Mostrador", 10, 0.6, Color3.fromRGB(235, 228, 205), MARBLE_STONE)
	local function bar(angle, from, to, width, color)
		local frame = CFrame.new(center + Vector3.new(0, 0, 0.8)) * CFrame.Angles(0, 0, angle)
			* CFrame.new(0, (from + to) / 2, 0)
		Kit.decor(Kit.block(parent, "Ponteiro", Vector3.new(width, to - from, 0.2), frame, color, Enum.Material.Metal))
	end
	for hour = 1, 12 do
		bar(math.rad(-30 * hour), 8, 9.4, if hour % 3 == 0 then 0.7 else 0.35, DARK_WOOD)
	end
	bar(math.rad(-300), -1, 5.2, 0.8, DARK_WOOD) -- horas
	bar(math.rad(-48), -1.4, 7.8, 0.5, DARK_WOOD) -- minutos
	Kit.decor(Kit.ball(parent, "Pino", center + Vector3.new(0, 0, 1), 1.2, Props.GOLD, Enum.Material.Metal))
	Kit.lamp(parent, center + Vector3.new(0, 4, 8), LAMP, 36, 1.1)
end

local function staircaseHall(parent, layout)
	local levels = layout.Levels

	local rect = { minX = -53, maxX = 53, minY = levels.Ground, maxY = levels.Ground + 0.06, minZ = -128, maxZ = -42 }
	Props.floor(parent, "Assoalho", rect, { Cellar.Holes.hall }, Color3.fromRGB(175, 168, 160), Enum.Material.Marble)
	box(parent, "Tapete", -5, 5, levels.Ground, levels.Ground + 0.12, -128, -42, PURPLE, FABRIC)

	Props.chandelier(parent, Vector3.new(0, 46, -80), 8, 16)
	for _, x in { -30, 30 } do
		Kit.lamp(parent, Vector3.new(x, 14, -114), LAMP, 40, 1.2)
		Kit.lamp(parent, Vector3.new(x, 34, -114), LAMP, 40, 1.1)
		Kit.lamp(parent, Vector3.new(x, 14, -60), LAMP, 40, 1)
		Kit.lamp(parent, Vector3.new(x, 56, -60), LAMP, 40, 1.2)
	end

	-- Vitrais nas paredes laterais
	for _, x in { -52.9, 52.6 } do
		for _, z in { -100, -80, -60 } do
			window(parent, x, x + 0.3, 48, 62, z - 3, z + 3)
		end
	end

	local great = box(parent, "PlacaSalao", -9, 9, 18.8, 20.8, -128, -127.7, DARK_WOOD, PLANKS)
	Kit.sign(great, Enum.NormalId.Back, "Salão Principal")
	local entry = box(parent, "PlacaEscadaria", -10, 10, 19.2, 23, -38, -37.7, DARK_WOOD, PLANKS)
	Kit.sign(entry, Enum.NormalId.Back, "Grande Escadaria")

	-- Letreiros das portas das alas
	local z = layout.Doors.hall
	Props.sign(parent, "PlacaAla", -53, -52.7, 15.4, 18.4, z - 6, z + 6, Enum.NormalId.Right, "Biblioteca")
	Props.sign(parent, "PlacaAla", 52.7, 53, 15.4, 18.4, z - 6, z + 6, Enum.NormalId.Left, "Salas de Aula")
	Props.sign(parent, "PlacaAla", -53, -52.7, 37.4, 40.4, z - 6, z + 6, Enum.NormalId.Right, "Mezanino da Biblioteca")
	Props.sign(parent, "PlacaAla", 52.7, 53, 37.4, 40.4, z - 6, z + 6, Enum.NormalId.Left, "História e Criaturas")
	local upper = layout.Doors.hallSecond
	local y = levels.Second + 14.8
	Props.sign(parent, "PlacaAla", -53, -52.7, y, y + 3, upper - 6, upper + 6, Enum.NormalId.Right, "Direção e Troféus")
	Props.sign(parent, "PlacaAla", 52.7, 53, y, y + 3, upper - 6, upper + 6, Enum.NormalId.Left, "Encantamentos")

	-- Recanto de leitura no 2º andar, onde fica o primeiro livro (as estantes vêm da planta)
	Kit.lamp(parent, Vector3.new(40, levels.Second + 10, -47), LAMP, 24, 1.2)

	northWall(parent, levels)

	-- Soleiras das duas portas, para o tapete não se interromper
	for _, z in { -130, -40 } do
		box(parent, "Soleira", -8, 8, levels.Ground, levels.Ground + 0.06, z - 2, z + 2, Color3.fromRGB(175, 168, 160), Enum.Material.Marble)
		box(parent, "Tapete", -5, 5, levels.Ground, levels.Ground + 0.12, z - 2, z + 2, PURPLE, FABRIC)
	end
end

local function greatHall(parent, layout)
	local floor = layout.Levels.Ground

	box(parent, "Assoalho", -53, 53, floor, floor + 0.06, -246, -132, DARK_WOOD, PLANKS)
	box(parent, "Tapete", -5, 5, floor, floor + 0.12, -226, -132, PURPLE, FABRIC)

	-- Janelas altas e estandartes
	for _, x in { -52.9, 52.6 } do
		for _, z in { -224, -198, -172, -146 } do
			window(parent, x, x + 0.3, 12, 36, z - 4, z + 4)
		end
		for _, z in { -211, -185, -159 } do
			box(parent, "Estandarte", x, x + 0.3, 16.2, 34, z - 3, z + 3, PURPLE, FABRIC)
		end
	end
	window(parent, -9, 9, 12, 40, -245.9, -245.6)
	local side = layout.Doors.greatHall
	Props.sign(parent, "PlacaPorta", -53, -52.6, 14.8, 16, side - 5, side + 5, Enum.NormalId.Right, "Claustro")
	Props.sign(parent, "PlacaPorta", 52.6, 53, 14.8, 16, side - 5, side + 5, Enum.NormalId.Left, "Cozinhas")

	for index, x in { -36, -16, 16, 36 } do
		local color = Config.Outfit.TrimColors[index]
		local banner = box(parent, "Estandarte", x - 6, x + 6, 19, 35, -245.9, -245.6, color, FABRIC)
		Kit.sign(banner, Enum.NormalId.Back, ORDERS[index])
		box(parent, "Passadeira", x - 1, x + 1, floor + 3.2, floor + 3.28, -216, -150, color, FABRIC)
	end

	-- Cadeiras dos mestres
	for x = -22, 22, 11 do
		box(parent, "Cadeira", x - 1.5, x + 1.5, floor + 2, floor + 4.2, -244, -241.5, DARK_WOOD, PLANKS)
		box(parent, "Encosto", x - 1.5, x + 1.5, floor + 4.2, floor + 9, -244, -243.5, DARK_WOOD, PLANKS)
	end

	-- Cadeiras dos alunos nas quatro mesas das Ordens, de frente para a mesa
	for _, x in { -36, -16, 16, 36 } do
		for z = -213, -153, 5 do
			Props.chair(parent, x - 5, floor, z, "px")
			Props.chair(parent, x + 5, floor, z, "nx")
		end
	end

	-- Velas flutuantes
	for _ = 1, 90 do
		Props.candle(parent, Vector3.new(random:NextNumber(-44, 44), random:NextNumber(22, 34), random:NextNumber(-222, -144)))
	end
	for _, x in { -28, 28 } do
		for _, z in { -228, -196, -164, -138 } do
			Kit.lamp(parent, Vector3.new(x, 18, z), LAMP, 42, 1.2)
		end
	end
end

function Decor.apply(parent, layout)
	random = Random.new(Config.World.Seed)
	exterior(parent, layout)
	courtyard(parent, layout)
	staircaseHall(parent, layout)
	greatHall(parent, layout)
end

return Decor
