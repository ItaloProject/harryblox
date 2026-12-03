--// Enfeites do claustro, das cozinhas, da Galeria dos Fundadores e dos blocos
--// dos dois lados do pátio
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent:WaitForChild("Props"))
local Cellar = require(script.Parent:WaitForChild("Cellar"))

local GroundsDecor = {}

local box, window, sign = Props.box, Props.window, Props.sign

local NEON = Enum.Material.Neon
local PLANKS = Enum.Material.WoodPlanks
local MARBLE = Enum.Material.Marble
local FABRIC = Enum.Material.Fabric
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local GLASS = Enum.Material.Glass

local DARK_WOOD, GOLD = Props.DARK_WOOD, Props.GOLD
local LAMP = Props.LAMP
local FLOOR_WOOD = Color3.fromRGB(95, 68, 48)
local FLOOR_STONE = Color3.fromRGB(165, 158, 150)
local PAPER = Color3.fromRGB(235, 228, 205)
local IRON = Color3.fromRGB(45, 45, 50)
local FIRE = Color3.fromRGB(255, 130, 40)
local WHITE = Color3.fromRGB(235, 238, 240)
local TEAL = Color3.fromRGB(70, 160, 150)
local LEAVES = { Color3.fromRGB(60, 120, 65), Color3.fromRGB(85, 135, 60), Color3.fromRGB(45, 100, 80) }

-- Quem deu nome às quatro Ordens, na ordem das cores das vestes
local FOUNDERS = { "Íris do Sol", "Teodora da Maré", "Álvaro do Bosque", "Rubem da Brasa" }

local random

local function lantern(parent, x, y, z, color, range)
	-- Luz neutra nas salas; o quente fica nas lareiras (FIRE) e nas velas
	Kit.lamp(parent, Vector3.new(x, y, z), color or LAMP, range or 32, 1.1)
	Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, y + 2.4, z), 1.5, color or LAMP, NEON))
end

local function flames(parent, minX, maxX, floor, minZ, maxZ, count)
	for _ = 1, count do
		local position = Vector3.new(random:NextNumber(minX, maxX), floor + random:NextNumber(0.6, 2.6), random:NextNumber(minZ, maxZ))
		Kit.decor(Kit.ball(parent, "Chama", position, random:NextNumber(0.5, 1.6), Color3.fromHSV(random:NextNumber(0.03, 0.12), 0.85, 1), NEON))
	end
	Kit.lamp(parent, Vector3.new((minX + maxX) / 2, floor + 3, (minZ + maxZ) / 2 + 1.5), FIRE, 28, 1.5)
end

local function plant(parent, position, size)
	Kit.decor(Kit.ball(parent, "Planta", position, size, LEAVES[random:NextInteger(1, #LEAVES)], Enum.Material.Grass))
end

local function cloister(parent, floor)
	box(parent, "Gramado", -126, -71, floor, floor + 0.06, -201, -146, Color3.fromRGB(90, 135, 65), Enum.Material.Grass)
	box(parent, "Calcada", -140, -57, floor, floor + 0.05, -215, -201, FLOOR_STONE, MARBLE)
	box(parent, "Calcada", -140, -57, floor, floor + 0.05, -146, -132, FLOOR_STONE, MARBLE)
	box(parent, "Calcada", -140, -126, floor, floor + 0.05, -201, -146, FLOOR_STONE, MARBLE)
	box(parent, "Calcada", -71, -57, floor, floor + 0.05, -201, -146, FLOOR_STONE, MARBLE)

	for _, x in { -121, -93 } do
		for _, z in { -196, -167 } do
			for _ = 1, 14 do
				local base = Vector3.new(x + random:NextNumber(1.5, 15.5), floor + 1.2, z + random:NextNumber(1.5, 14.5))
				plant(parent, base, random:NextNumber(1, 2.2))
				if random:NextNumber() < 0.35 then
					Kit.decor(Kit.ball(parent, "Flor", base + Vector3.new(0, 1, 0), 0.5, Color3.fromHSV(random:NextNumber(0.7, 1), 0.5, 1), NEON))
				end
			end
			local trunk = Vector3.new(x + 8.5, floor + 0.8, z + 8)
			Kit.decor(Kit.column(parent, "Tronco", trunk, 0.6, 7, DARK_WOOD, Enum.Material.Wood))
			plant(parent, trunk + Vector3.new(0, 8.5, 0), 6)
		end
	end
	local water = box(parent, "Agua", -101.3, -95.7, floor + 2.4, floor + 2.55, -176.3, -170.7, Color3.fromRGB(80, 160, 220), GLASS)
	water.Transparency = 0.3
	Kit.lamp(parent, Vector3.new(-98.5, floor + 5, -173.5), Color3.fromRGB(140, 210, 255), 26, 1.2)

	for _, spot in { { -133, -208 }, { -99, -208 }, { -64, -208 }, { -133, -173 }, { -64, -173 }, { -133, -139 }, { -99, -139 }, { -64, -150 } } do
		lantern(parent, spot[1], floor + 13, spot[2], LAMP, 26)
	end
end

local function kitchen(parent, floor)
	local rect = { minX = 57, maxX = 140, minY = floor, maxY = floor + 0.06, minZ = -215, maxZ = -132 }
	Props.floor(parent, "Ladrilho", rect, { Cellar.Holes.pantry }, Color3.fromRGB(170, 120, 90), SLATE)
	for _, x in { 115.5, 126.5 } do -- correntes da placa da adega, presas ao teto
		box(parent, "Corrente", x - 0.1, x + 0.1, floor + 15.6, floor + 20.5, -178, -177.8, IRON, METAL)
	end
	box(parent, "Fornalha", 73, 97, floor + 0.5, floor + 5, -209.2, -208.9, Color3.fromRGB(25, 20, 18), SLATE)
	flames(parent, 75, 95, floor, -208.6, -208.2, 14)
	box(parent, "Chamine", 76, 94, floor + 9, floor + 20.5, -215, -211, Color3.fromRGB(120, 110, 105), Enum.Material.Brick)
	for _, x in { 79, 91 } do
		Kit.decor(Kit.column(parent, "Panela", Vector3.new(x, floor + 9, -210), 1.6, 2.2, IRON, METAL))
	end

	-- Comida sobre as bancadas
	local food = { Color3.fromRGB(200, 150, 90), Color3.fromRGB(180, 50, 45), Color3.fromRGB(110, 150, 55), Color3.fromRGB(230, 195, 70) }
	for _, z in { -189.5, -169.5 } do
		for x = 77, 100, 3.5 do
			Kit.decor(Kit.column(parent, "Prato", Vector3.new(x, floor + 3.4, z), 1.1, 0.15, WHITE, MARBLE))
			Kit.decor(Kit.ball(parent, "Comida", Vector3.new(x, floor + 4.1, z), random:NextNumber(0.8, 1.3), food[random:NextInteger(1, #food)]))
		end
	end
	-- Panelas penduradas
	box(parent, "Varao", 74, 102, floor + 15, floor + 15.3, -180.2, -179.8, IRON, METAL)
	for x = 76, 100, 4 do
		box(parent, "Cabo", x - 0.1, x + 0.1, floor + 12.8, floor + 15, -180.1, -179.9, IRON, METAL)
		Kit.decor(Kit.ball(parent, "Frigideira", Vector3.new(x, floor + 12.2, -180), 1.8, Color3.fromRGB(170, 100, 60), METAL))
	end

	-- Despensa: potes nas prateleiras e sacos
	for _, y in { 2.5, 5.5, 8.5 } do
		box(parent, "Tabua", 116, 138, floor + y - 0.3, floor + y, -212, -210.7, DARK_WOOD, PLANKS)
		for x = 117.5, 136.5, 2.4 do
			local jar = Kit.decor(Kit.column(parent, "Pote", Vector3.new(x, floor + y, -211.4), 0.65, 1.6, Color3.fromHSV(random:NextNumber(), 0.45, 0.8), GLASS))
			jar.Transparency = 0.2
		end
	end
	for _, spot in { { 117, -137 }, { 121, -136 }, { 137, -137 } } do
		Props.sack(parent, spot[1], floor, spot[2], 3.2, Color3.fromRGB(170, 145, 100))
	end

	for _, spot in { { 70, -145 }, { 98, -145 }, { 70, -200 }, { 100, -200 }, { 126, -150 }, { 126, -195 } } do
		lantern(parent, spot[1], floor + 16, spot[2], LAMP, 34)
	end
end

local function statue(parent, x, z, floor, color)
	local stone = Color3.fromRGB(200, 198, 192)
	box(parent, "Tunica", x - 1.4, x + 1.4, floor, floor + 5, z - 1, z + 1, stone, MARBLE)
	box(parent, "Faixa", x - 0.3, x + 0.3, floor + 0.2, floor + 4.9, z + 1, z + 1.15, color, FABRIC)
	box(parent, "Bracos", x - 2, x + 2, floor + 3.4, floor + 4.3, z - 0.5, z + 0.5, stone, MARBLE)
	Kit.decor(Kit.ball(parent, "Cabeca", Vector3.new(x, floor + 5.9, z), 1.8, stone, MARBLE))
	for i, radius in { 1.2, 0.8, 0.4 } do
		Kit.decor(Kit.column(parent, "Chapeu", Vector3.new(x, floor + 6 + i * 0.7, z), radius, 0.7, stone, MARBLE))
	end
	local gem = Kit.decor(Kit.ball(parent, "Gema", Vector3.new(x + 2.4, floor + 4.6, z + 0.6), 0.9, color, NEON))
	Kit.light(gem, color, 14, 1.2)
end

-- Miniatura do castelo sobre a mesa de mármore
local function model(parent, center, top)
	local stone, roof = Color3.fromRGB(190, 182, 170), Props.ROOF
	local function block(minX, maxX, height, minZ, maxZ)
		box(parent, "Maquete", center.X + minX, center.X + maxX, top, top + height, center.Z + minZ, center.Z + maxZ, stone, MARBLE)
		box(parent, "Maquete", center.X + minX - 0.2, center.X + maxX + 0.2, top + height, top + height + 0.5, center.Z + minZ - 0.2, center.Z + maxZ + 0.2, roof, SLATE)
	end
	box(parent, "Maquete", center.X - 9, center.X + 9, top, top + 0.15, center.Z - 7, center.Z + 7, Color3.fromRGB(80, 125, 65), Enum.Material.Grass)
	block(-7, 7, 2.6, -2.4, 0.2) -- alas
	block(-2.6, 2.6, 2, -5.4, -2.6) -- salão principal
	block(-7, -4.4, 1.5, 0.4, 4) -- anexos
	block(4.4, 7, 1.5, 0.4, 4)
	for _, spot in { { -7.6, -5.6, 4 }, { 7.6, -5.6, 4 }, { -7.6, 5, 4 }, { 7.6, 5, 4 }, { 0, -6.3, 5.4 } } do
		local base = Vector3.new(center.X + spot[1], top, center.Z + spot[2])
		Kit.decor(Kit.column(parent, "Maquete", base, 0.75, spot[3], stone, MARBLE))
		for i, radius in { 0.9, 0.6, 0.3 } do
			Kit.decor(Kit.column(parent, "Maquete", base + Vector3.new(0, spot[3] + (i - 1) * 0.5, 0), radius, 0.5, roof, SLATE))
		end
	end
	local gate = Kit.decor(Kit.ball(parent, "Maquete", Vector3.new(center.X, top + 1, center.Z + 3), 0.6, Color3.fromRGB(150, 220, 255), NEON))
	Kit.light(gate, gate.Color, 16, 1.2)
end

local function founders(parent, floor)
	box(parent, "Assoalho", 57, 140, floor, floor + 0.06, -215, -132, Color3.fromRGB(180, 172, 165), MARBLE)
	box(parent, "Tapete", 62, 68, floor, floor + 0.12, -194, -132, Props.PURPLE, FABRIC)
	box(parent, "Tapete", 62, 132, floor, floor + 0.12, -200, -194, Props.PURPLE, FABRIC)
	for index, x in { 72, 90, 108, 126 } do
		local color = Config.Outfit.TrimColors[index]
		statue(parent, x, -210, floor + 3, color)
		box(parent, "Estandarte", x - 4, x + 4, floor + 5, floor + 19, -215, -214.7, color, FABRIC)
		sign(parent, "Placa", x - 7.5, x + 7.5, floor + 14.5, floor + 17.5, -214.7, -214.4, Enum.NormalId.Back, FOUNDERS[index])
	end
	model(parent, Vector3.new(99, 0, -170), floor + 3)
	box(parent, "Tapete", 80, 118, floor, floor + 0.1, -186, -150, Color3.fromRGB(110, 40, 45), FABRIC)
	-- Relíquias de cada fundador sob redomas
	local relics = { { 68, -164 }, { 68, -184 }, { 128, -164 }, { 128, -184 } }
	for index, spot in relics do
		local x, z, top = spot[1], spot[2], floor + 3.5
		local glass = box(parent, "Redoma", x - 2.2, x + 2.2, top, top + 3.4, z - 2.2, z + 2.2, Color3.fromRGB(200, 225, 235), GLASS)
		glass.Transparency = 0.8
		local color = Config.Outfit.TrimColors[index]
		if index == 1 then
			Kit.decor(Kit.column(parent, "Cetro", Vector3.new(x, top, z), 0.18, 2.4, GOLD, METAL))
			Kit.decor(Kit.ball(parent, "Joia", Vector3.new(x, top + 2.7, z), 0.8, color, NEON))
		elseif index == 2 then
			Kit.decor(Kit.ball(parent, "Perola", Vector3.new(x, top + 1.3, z), 1.8, color, GLASS))
			Kit.decor(Kit.column(parent, "Apoio", Vector3.new(x, top, z), 0.8, 0.4, GOLD, METAL))
		elseif index == 3 then
			Kit.decor(Kit.column(parent, "Vaso", Vector3.new(x, top, z), 0.7, 0.8, Color3.fromRGB(150, 90, 60), SLATE))
			Kit.decor(Kit.ball(parent, "Muda", Vector3.new(x, top + 1.8, z), 1.8, color, Enum.Material.Grass))
		else
			Kit.decor(Kit.ball(parent, "Brasa", Vector3.new(x, top + 1, z), 1.5, color, NEON))
			Kit.decor(Kit.column(parent, "Taca", Vector3.new(x, top, z), 1, 0.4, GOLD, METAL))
		end
	end
	for _, z in { -196, -176, -156 } do
		Props.painting(parent, random, 140, -1, z, floor + 10)
		window(parent, 57, 57.3, floor + 6, floor + 16, z + 6, z + 12)
	end
	for _, x in { 72, 100, 126 } do
		lantern(parent, x, floor + 16, -196)
		lantern(parent, x, floor + 16, -152)
	end
end

local function lounge(parent, floor)
	box(parent, "Assoalho", -176, -96, floor, floor + 0.06, -38, 9, FLOOR_WOOD, PLANKS)
	box(parent, "Tapete", -170, -100, floor, floor + 0.12, -24, 2, Color3.fromRGB(110, 40, 45), FABRIC)
	box(parent, "Fornalha", -172, -171.7, floor + 0.5, floor + 5, -14, -6, Color3.fromRGB(25, 20, 18), SLATE)
	flames(parent, -171.6, -171.2, floor, -12.8, -7.2, 10)
	box(parent, "Encosto", -161, -160, floor + 2, floor + 4.5, -18, -2, Color3.fromRGB(95, 35, 45), FABRIC)
	for x = -135, -119, 8 do
		Kit.decor(Kit.column(parent, "Xicara", Vector3.new(x, floor + 3, -9), 0.5, 0.7, WHITE, MARBLE))
		box(parent, "Papeis", x + 2, x + 4, floor + 3, floor + 3.15, -10.5, -8, PAPER)
	end
	sign(parent, "Mural", -140, -118, floor + 6, floor + 13, 8.7, 9, Enum.NormalId.Front, "Mural\nrondas e avisos da semana")
	for _, x in { -162, -150, -106 } do
		window(parent, x - 3, x + 3, floor + 7, floor + 16, 8.8, 9)
	end
	for _, x in { -162, -134, -106 } do
		lantern(parent, x, floor + 16, -12)
	end
end

local function bedrooms(parent, floor)
	box(parent, "Assoalho", -176, -96, floor, floor + 0.06, -15, 58, FLOOR_WOOD, PLANKS)
	box(parent, "Tapete", -138, -134, floor, floor + 0.12, -26, 58, Color3.fromRGB(40, 60, 120), FABRIC)
	local doorsByZ = { { 4, "Prof. Venn", "Mestre Ferraz" }, { 40, "Prof. Monteluz", "Dalva Rocha" } }
	for _, entry in doorsByZ do
		local z = entry[1]
		sign(parent, "PlacaQuarto", -143, -142.7, floor + 14.6, floor + 17.4, z - 6, z + 6, Enum.NormalId.Right, entry[2])
		sign(parent, "PlacaQuarto", -129.3, -129, floor + 14.6, floor + 17.4, z - 6, z + 6, Enum.NormalId.Left, entry[3])
	end
	for _, z in { -8, 30 } do
		for _, x in { { -175, -167 }, { -105, -97 } } do
			box(parent, "Coberta", x[1], x[2], floor + 1.8, floor + 2.1, z + 2, z + 6, Color3.fromHSV(random:NextNumber(), 0.5, 0.55), FABRIC)
			box(parent, "Travesseiro", x[1] + 1.5, x[2] - 1.5, floor + 1.8, floor + 2.5, z + 0.3, z + 1.8, WHITE, FABRIC)
			Props.candle(parent, Vector3.new((x[1] + x[2]) / 2, floor + 8, z + 19.5))
		end
	end
	for _, z in { 4, 40 } do
		window(parent, -176, -175.7, floor + 7, floor + 16, z - 3, z + 3)
		window(parent, -96.3, -96, floor + 7, floor + 16, z - 3, z + 3)
		for _, x in { -160, -136, -112 } do
			lantern(parent, x, floor + 16, z, LAMP, 26)
		end
	end
	lantern(parent, -156, floor + 16, -26)
	lantern(parent, -104, floor + 16, -22)
end

local function infirmary(parent, floor)
	box(parent, "Assoalho", -176, -96, floor, floor + 0.06, 11, 58, Color3.fromRGB(215, 218, 215), MARBLE)
	local function dress(x, pillowMin, pillowMax, sheetMin, sheetMax)
		box(parent, "Travesseiro", x + 1, x + 5, floor + 1.8, floor + 2.5, pillowMin, pillowMax, WHITE, FABRIC)
		box(parent, "Coberta", x, x + 6, floor + 1.8, floor + 2.05, sheetMin, sheetMax, TEAL, FABRIC)
	end
	for _, x in { -172, -156, -140, -124 } do
		dress(x, 55.5, 57.7, 49, 54)
	end
	for _, x in { -172, -156, -140 } do
		dress(x, 11.3, 13.5, 15, 20)
	end
	-- Biombos entre os leitos
	for _, x in { -161, -145, -129 } do
		box(parent, "Biombo", x - 0.2, x + 0.2, floor + 0.6, floor + 7, 49, 57, WHITE, FABRIC)
	end
	for _, y in { 2, 4.5, 7 } do
		box(parent, "Tabua", -102, -96, floor + y - 0.75, floor + y - 0.5, 49.9, 51, DARK_WOOD, PLANKS)
		for x = -101.3, -96.7, 1.3 do
			local flask = Kit.decor(Kit.ball(parent, "Frasco", Vector3.new(x, floor + y, 50.4), 0.9, Color3.fromHSV(random:NextNumber(), 0.6, 1), GLASS))
			flask.Transparency = 0.15
		end
	end
	for _, x in { -164, -140, -112 } do
		window(parent, x - 3, x + 3, floor + 7, floor + 16, 57.7, 58)
		lantern(parent, x, floor + 16, 34, Color3.fromRGB(225, 245, 255), 36)
	end
end

local function duelHall(parent, floor, top)
	box(parent, "Assoalho", 96, 176, floor, floor + 0.06, -38, 58, Color3.fromRGB(75, 60, 55), PLANKS)
	local deck = floor + 1
	box(parent, "Passarela", 117, 155, deck, deck + 0.1, 10, 22, Color3.fromRGB(110, 35, 40), FABRIC)
	for _, x in { 118, 128, 144, 154 } do
		box(parent, "Marca", x - 0.2, x + 0.2, deck + 0.1, deck + 0.16, 10, 22, GOLD, METAL)
	end
	for i = 1, 28 do
		local angle = i / 28 * math.pi * 2
		local position = Vector3.new(136 + math.cos(angle) * 5, deck + 0.2, 16 + math.sin(angle) * 5)
		local mark = Kit.decor(Kit.block(parent, "Traco", Vector3.new(0.35, 0.1, 1.1), CFrame.new(position) * CFrame.Angles(0, -angle, 0), Color3.fromRGB(255, 190, 90), NEON))
		mark.CastShadow = false
	end
	for _, z in { -12, 38 } do
		Kit.decor(Kit.ball(parent, "CabecaBoneco", Vector3.new(172, floor + 7, z), 2.2, Color3.fromRGB(190, 160, 110), FABRIC))
		box(parent, "BracosBoneco", 171.6, 172.4, floor + 4, floor + 4.7, z - 2.5, z + 2.5, DARK_WOOD, PLANKS)
		box(parent, "Alvo", 170.8, 171, floor + 2.5, floor + 5, z - 0.8, z + 0.8, Color3.fromRGB(190, 55, 50), FABRIC)
	end
	for index, z in { -26, -6, 36, 50 } do
		box(parent, "Estandarte", 175.7, 176, floor + 10, floor + 26, z - 4, z + 4, Config.Outfit.TrimColors[index], FABRIC)
	end
	for _, x in { 108, 132, 156 } do
		window(parent, x - 3, x + 3, floor + 15, floor + 26, 57.7, 58)
		window(parent, x - 3, x + 3, floor + 8, floor + 18, -38, -37.7)
	end
	for _, x in { 120, 152 } do
		Props.chandelier(parent, Vector3.new(x, top - 9, 16), 4, 10, 9)
		Kit.lamp(parent, Vector3.new(x, 18, -20), LAMP, 34, 1)
		Kit.lamp(parent, Vector3.new(x, 18, 42), LAMP, 34, 1)
	end
end

-- Telhados, janelas e letreiros do lado de fora
local function outside(parent, layout)
	local levels, doors = layout.Levels, layout.Doors
	Props.roof(parent, -179, -93, -38, 61, levels.Second, 16)
	Props.roof(parent, 93, 179, -38, 61, levels.WallTop + levels.Slab, 14)
	Props.roof(parent, 75, 143, -218, -132, levels.Second, 14) -- a passarela passa a oeste

	for _, z in { -4, 18, 46 } do
		window(parent, -94, -93.7, 28, 39, z - 3, z + 3)
	end
	for _, z in { -24, -4, 36, 52 } do
		window(parent, 93.7, 94, 20, 28, z - 3, z + 3)
	end
	for _, x in { -164, -144, -124, -104, 104, 124, 144, 164 } do
		window(parent, x - 3, x + 3, 9, 18, 60, 60.3)
	end

	local function doorSign(minX, maxX, z, half, face, text)
		sign(parent, "PlacaPorta", minX, maxX, 15.2, 18.2, z - half, z + half, face, text)
	end
	doorSign(-94, -93.7, doors.lounge, 7, Enum.NormalId.Right, "Sala dos Professores")
	doorSign(-94, -93.7, doors.infirmary, 7, Enum.NormalId.Right, "Enfermaria")
	doorSign(93.7, 94, doors.duel, 9, Enum.NormalId.Left, "Salão de Duelos")

	-- Saídas para as Torres do norte
	local cloisterDoor, pantryDoor = doors.cloisterYard, doors.pantryYard
	sign(parent, "PlacaPorta", cloisterDoor - 6, cloisterDoor + 6, 14.9, 17, -215, -214.7, Enum.NormalId.Back, "Torre do Sol")
	sign(parent, "PlacaPorta", pantryDoor - 5.5, pantryDoor + 5.5, 15.4, 18.4, -215, -214.7, Enum.NormalId.Back, "Torre da Maré")
end

function GroundsDecor.apply(parent, layout)
	random = Random.new(Config.World.Seed + 3)
	local levels = layout.Levels
	local floor, first = levels.Ground, levels.First
	outside(parent, layout)
	cloister(parent, floor)
	kitchen(parent, floor)
	founders(parent, first)
	lounge(parent, floor)
	bedrooms(parent, first)
	infirmary(parent, floor)
	duelHall(parent, floor, levels.WallTop)
end

return GroundsDecor
