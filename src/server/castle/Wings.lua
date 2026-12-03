--// Enfeites das alas: corredores, biblioteca e salas de aula. O que bloqueia
--// passagem (paredes, móveis, estantes) está em castle/Layout.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent:WaitForChild("Props"))

local Wings = {}

local box = Props.box
local window = Props.window
local sign = Props.sign

local NEON = Enum.Material.Neon
local PLANKS = Enum.Material.WoodPlanks
local MARBLE = Enum.Material.Marble
local FABRIC = Enum.Material.Fabric
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate

local DARK_WOOD = Props.DARK_WOOD
local GLOW = Props.GLOW
local FLOOR_WOOD = Color3.fromRGB(95, 68, 48)
local FLOOR_STONE = Color3.fromRGB(165, 158, 150)
local GOLD = Props.GOLD
local IRON = Color3.fromRGB(50, 48, 55)
local PAPER = Color3.fromRGB(235, 228, 205)
local RUNE = Color3.fromRGB(110, 225, 235)
local GREEN = Color3.fromRGB(35, 90, 70)
local BLUE = Color3.fromRGB(40, 60, 120)

local random

-- Livros nas faces de uma estante da planta
local function books(parent, shelf)
	local b = shelf.box
	for _, face in shelf.faces do
		local alongX = face == "minZ" or face == "maxZ"
		local from, to = b.minZ, b.maxZ
		if alongX then
			from, to = b.minX, b.maxX
		end
		local outward = if string.sub(face, 1, 3) == "max" then 1 else -1
		local surface = b[face]

		local function panel(name, a, c, minY, maxY, depth, color, material)
			local near, far = surface, surface + outward * depth
			local low, high = math.min(near, far), math.max(near, far)
			local part
			if alongX then
				part = box(parent, name, a, c, minY, maxY, low, high, color, material)
			else
				part = box(parent, name, low, high, minY, maxY, a, c, color, material)
			end
			part.CastShadow = false
		end

		local y = b.minY + 0.6
		while y + 2.4 <= b.maxY do
			panel("Prateleira", from, to, y - 0.3, y, 0.35, DARK_WOOD, PLANKS)
			local cursor = from + 0.2
			while cursor < to - 1.4 do
				local width = random:NextNumber(1.2, math.min(2.4, to - cursor - 0.2))
				local color = Props.BOOK_COLORS[random:NextInteger(1, #Props.BOOK_COLORS)]
				panel("LivroDaEstante", cursor, cursor + width, y, y + random:NextNumber(1.6, 2.3), 0.18, color)
				cursor += width + random:NextNumber(0.08, 0.35)
			end
			y += 2.8
		end
	end
end

local function outside(parent, levels)
	Props.roof(parent, -179, -57, -134, -36, levels.HallTop + levels.Slab, 20)
	Props.roof(parent, 57, 179, -134, -36, levels.HallTop + levels.Slab, 20)

	local function lit(x, minY, maxY, z)
		window(parent, x - 3, x + 3, minY, maxY, z[1], z[2])
	end
	local south, north = { -38, -37.7 }, { -132.3, -132 }
	for _, x in { -168, -150, -132, -114, -96, -80, 82, 100, 118, 136, 154, 170 } do
		-- Ao sul, os dois andares de baixo só têm fachada onde não há anexo encostado
		if math.abs(x) < 94 then
			lit(x, 7, 18, south)
			lit(x, 28, 40, south)
		end
		lit(x, 50, 62, south)
		-- Ao norte, o mesmo para a cozinha e a Galeria dos Fundadores (x 57..142)
		if x < 0 or x > 142 then
			lit(x, 7, 16, north)
			lit(x, 28, 40, north)
		end
		lit(x, 50, 62, north)
	end
end

local function corridors(parent, layout)
	local levels = layout.Levels
	local floor = levels.Ground
	local doors = layout.Doors

	for _, side in { -1, 1 } do
		local minX, maxX = math.min(side * 57, side * 73), math.max(side * 57, side * 73)
		local center = side * 65
		box(parent, "Assoalho", minX, maxX, floor, floor + 0.06, -128, -42, FLOOR_STONE, MARBLE)
		box(parent, "Tapete", center - 3, center + 3, floor, floor + 0.12, -128, -42, if side < 0 then GREEN else BLUE, FABRIC)
		-- Porta ao norte: claustro a oeste, cozinhas a leste
		sign(parent, "PlacaPorta", center - 6, center + 6, 15.4, 18.4, -128, -127.7, Enum.NormalId.Back, if side < 0 then "Claustro" else "Cozinhas")
		for _, z in { -112, -84, -56 } do
			Kit.lamp(parent, Vector3.new(center, 16, z), GLOW, 30, 1.1)
			Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(center, 19.6, z), 1.4, GLOW, NEON))
		end
		Props.armor(parent, side * 59.5, -48, floor)
		Props.armor(parent, side * 59.5, -124, floor)

		-- Letreiro sobre a porta do pátio, do lado de fora
		sign(parent, "PlacaAla", center - 7, center + 7, 15.4, 18.4, -38, -37.7, Enum.NormalId.Back, if side < 0 then "Biblioteca" else "Salas de Aula")
	end

	-- Quadros entre as portas
	for _, z in { -104, -62, -48 } do
		Props.painting(parent, random, -73, 1, z, 9)
	end
	for _, z in { -96, -72 } do
		Props.painting(parent, random, -57, -1, z, 9)
		Props.painting(parent, random, 57, 1, z, 9)
	end
	for _, z in { -86, -48 } do
		Props.painting(parent, random, 73, -1, z, 9)
	end

	local function doorSign(minX, maxX, base, z, face, text)
		sign(parent, "PlacaPorta", minX, maxX, base + 14.8, base + 17.8, z - 6, z + 6, face, text)
	end
	doorSign(-73, -72.7, floor, doors.library, Enum.NormalId.Right, "Biblioteca")
	doorSign(72.7, 73, floor, doors.charms, Enum.NormalId.Left, "Feitiços")
	doorSign(72.7, 73, floor, doors.runes, Enum.NormalId.Left, "Runas")

	-- Galeria oeste, no 1º andar
	local first = levels.First
	box(parent, "Tapete", -68, -62, first, first + 0.12, -128, -42, Props.PURPLE, FABRIC)
	window(parent, -71, -59, first + 5, first + 17, -42.3, -42)
	window(parent, -71, -59, first + 5, first + 17, -128, -127.7)
	for _, z in { -108, -86, -64 } do
		Kit.lamp(parent, Vector3.new(-65, first + 14, z), GLOW, 30, 1.1)
	end
	for _, z in { -100, -78, -56 } do
		Props.painting(parent, random, -73, 1, z, first + 9)
		Props.painting(parent, random, -57, -1, z + 6, first + 9)
	end
	doorSign(-73, -72.7, first, doors.libraryUpper, Enum.NormalId.Right, "Mezanino")
	doorSign(-57.3, -57, first, doors.hall, Enum.NormalId.Left, "Grande Escadaria")
end

local function library(parent, layout, plan)
	local levels = layout.Levels
	local floor, first = levels.Ground, levels.First

	box(parent, "Assoalho", -176, -75, floor, floor + 0.06, -128, -42, FLOOR_WOOD, PLANKS)
	box(parent, "Tapete", -146, -92, floor, floor + 0.12, -110, -74, GREEN, FABRIC)

	for _, shelf in plan.shelves do
		books(parent, shelf)
	end

	-- Grade da Seção Reservada (a parede que bloqueia é invisível, na planta)
	local gates = { -119, -50 }
	for z = -127.5, -42.5, 1.5 do
		local open = false
		for _, gate in gates do
			open = open or math.abs(z - gate) < 5
		end
		if not open then
			Kit.decor(Kit.column(parent, "Barra", Vector3.new(-150, first, z), 0.18, 21, IRON, METAL))
		end
	end
	for _, y in { first + 14, first + 20.7 } do
		box(parent, "Travessa", -150.3, -149.7, y, y + 0.4, -128, -42, IRON, METAL)
	end
	for _, z in gates do
		sign(parent, "PlacaReservada", -149.7, -149.4, first + 14.6, first + 17.6, z - 5, z + 5, Enum.NormalId.Right, "Seção Reservada")
	end

	-- Livros abertos e velas nas mesas de leitura
	for _, z in { -101, -84 } do
		for _, x in { -136, -125, -114 } do
			local top = floor + 3.2
			box(parent, "LivroAberto", x - 1.1, x - 0.05, top, top + 0.18, z - 0.8, z + 0.8, PAPER)
			box(parent, "LivroAberto", x + 0.05, x + 1.1, top, top + 0.18, z - 0.8, z + 0.8, PAPER)
			Props.candle(parent, Vector3.new(x + 4, top, z))
		end
		Kit.lamp(parent, Vector3.new(-125, floor + 8, z), GLOW, 22, 1)
	end

	-- Balcão: pilha de livros e um globo
	for i = 0, 3 do
		box(parent, "Pilha", -88.6, -86.6, floor + 3.6 + i * 0.4, floor + 4 + i * 0.4, -102.4, -100.6, Props.BOOK_COLORS[i + 1])
	end
	Kit.decor(Kit.column(parent, "Suporte", Vector3.new(-87.5, floor + 3.6, -95), 0.2, 0.8, GOLD, METAL))
	Kit.decor(Kit.ball(parent, "Globo", Vector3.new(-87.5, floor + 5.2, -95), 1.8, Color3.fromRGB(70, 130, 180), MARBLE))

	-- Livros que flutuam sobre o vão central
	for _ = 1, 14 do
		local position = Vector3.new(random:NextNumber(-142, -96), random:NextNumber(26, 36), random:NextNumber(-106, -72))
		local cover = Props.BOOK_COLORS[random:NextInteger(1, #Props.BOOK_COLORS)]
		local frame = CFrame.new(position) * CFrame.Angles(random:NextNumber(-0.5, 0.5), random:NextNumber(0, 6), random:NextNumber(-0.5, 0.5))
		Kit.decor(Kit.block(parent, "LivroVoador", Vector3.new(1.8, 0.35, 1.3), frame, cover))
		Kit.decor(Kit.block(parent, "Folhas", Vector3.new(1.65, 0.22, 1.35), frame, PAPER))
	end

	Props.chandelier(parent, Vector3.new(-122, 36, -88), 6, 12, 7.1)
	for _, spot in {
		{ -160, 15, -118 }, { -112, 15, -122 }, { -160, 15, -66 }, { -112, 15, -48 }, { -92, 15, -50 },
		{ -160, 34, -112 }, { -163, 34, -56 }, { -112, 34, -119 }, { -90, 34, -119 }, { -112, 34, -50 }, { -90, 34, -50 },
		{ -90, 16, -85 },
	} do
		Kit.lamp(parent, Vector3.new(spot[1], spot[2], spot[3]), GLOW, 28, 1)
	end

	-- Janelas: na muralha (Seção Reservada) e no alto das paredes norte e sul
	for _, z in { -118, -97, -83, -69, -52 } do
		window(parent, -176, -175.7, first + 5, first + 18, z - 2.5, z + 2.5)
	end
	for _, x in { -138, -118, -98 } do
		window(parent, x - 3, x + 3, first + 11, first + 19, -128, -127.7)
		window(parent, x - 3, x + 3, first + 11, first + 19, -42.3, -42)
	end
end

-- Runa traçada com barras de luz (as fontes do Roblox não desenham esses sinais).
-- right = direção horizontal da superfície onde ela está
local function rune(parent, center, right)
	local base = CFrame.fromMatrix(center, right, Vector3.yAxis)
	local function stroke(offset, angle, length)
		local frame = base * CFrame.new(offset) * CFrame.Angles(0, 0, angle)
		local part = Kit.decor(Kit.block(parent, "Sinal", Vector3.new(0.2, length, 0.15), frame, RUNE, NEON))
		part.CastShadow = false
	end
	stroke(Vector3.new(-0.3, 0, 0), 0, 1.8)
	for _ = 1, 2 do
		local tilt = if random:NextInteger(1, 2) == 1 then math.rad(48) else math.rad(-48)
		stroke(Vector3.new(0.05, random:NextNumber(-0.55, 0.55), 0), tilt, 0.95)
	end
end

local function charmsRoom(parent, layout)
	local floor = layout.Levels.Ground
	box(parent, "Assoalho", 75, 158, floor, floor + 0.06, -128, -86, FLOOR_WOOD, PLANKS)
	box(parent, "Tapete", 88, 150, floor, floor + 0.12, -113, -101, BLUE, FABRIC)
	Props.board(parent, 176, -1, floor + 1, -107, "Feitiços\nrespire, aponte, solte")

	for _, x in { 94, 110, 126, 142 } do
		window(parent, x - 2.5, x + 2.5, floor + 7, floor + 16, -128, -127.7)
		window(parent, x - 2.5, x + 2.5, floor + 7, floor + 16, -86.3, -86)
	end
	-- Livro e pena em cada carteira
	for _, x in { 99, 113, 127, 141 } do
		for _, row in { { -118, 3 }, { -124, 4 }, { -96, 3 }, { -90, 4 } } do
			local top = floor + row[2]
			box(parent, "Caderno", x - 2.6, x - 1.2, top, top + 0.2, row[1] - 0.6, row[1] + 0.6, PAPER)
			Kit.decor(Kit.block(parent, "Pena", Vector3.new(0.12, 1.4, 0.35), CFrame.new(x + 1.5, top + 0.65, row[1]) * CFrame.Angles(0, 0, math.rad(-35)), PAPER))
		end
	end
	-- Penas e centelhas que flutuam durante a prática
	for _ = 1, 26 do
		local position = Vector3.new(random:NextNumber(92, 154), random:NextNumber(8, 17), random:NextNumber(-118, -96))
		if random:NextNumber() < 0.5 then
			local frame = CFrame.new(position) * CFrame.Angles(random:NextNumber(-1, 1), random:NextNumber(0, 6), random:NextNumber(-1, 1))
			Kit.decor(Kit.block(parent, "PenaFlutuante", Vector3.new(0.15, 1.5, 0.45), frame, PAPER))
		else
			Kit.decor(Kit.ball(parent, "Centelha", position, 0.35, Color3.fromHSV(random:NextNumber(0.1, 0.18), 0.6, 1), NEON))
		end
	end
	for _, x in { 96, 122, 148, 168 } do
		Kit.lamp(parent, Vector3.new(x, 17, -107), GLOW, 34, 1.2)
		Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, 19.6, -107), 1.6, GLOW, NEON))
	end
end

local function runeRoom(parent, layout)
	local floor = layout.Levels.Ground
	box(parent, "Assoalho", 75, 160, floor, floor + 0.06, -84, -42, Color3.fromRGB(95, 92, 105), SLATE)
	Props.board(parent, 176, -1, floor + 1, -63, "Runas\nescute a pedra")

	-- Círculo traçado no chão, no corredor entre as carteiras
	for _, radius in { 7, 5 } do
		for i = 1, 24 do
			local angle = i / 24 * math.pi * 2
			local position = Vector3.new(121 + math.cos(angle) * radius, floor + 0.15, -63 + math.sin(angle) * radius)
			local mark = Kit.decor(Kit.block(parent, "Traco", Vector3.new(0.35, 0.12, 1.1), CFrame.new(position) * CFrame.Angles(0, -angle, 0), RUNE, NEON))
			mark.CastShadow = false
		end
	end
	Kit.lamp(parent, Vector3.new(121, floor + 3, -63), RUNE, 26, 1.2)

	-- Sinais nas pedras, nas paredes e em painéis
	for _, z in { -81.5, -44.5 } do
		for _, y in { 3.5, 7.5 } do
			rune(parent, Vector3.new(85.1, floor + y, z), Vector3.zAxis)
		end
		Kit.lamp(parent, Vector3.new(87, floor + 8, z), RUNE, 18, 0.9)
	end
	for _, z in { -80, -46 } do
		for _, y in { 6, 9, 12 } do
			rune(parent, Vector3.new(175.8, floor + y, z), Vector3.zAxis)
		end
	end
	for _, x in { 94, 110, 126, 142 } do
		window(parent, x - 2.5, x + 2.5, floor + 7, floor + 16, -42.3, -42)
		box(parent, "PainelRunico", x - 3.2, x + 3.2, floor + 8, floor + 13, -84, -83.8, DARK_WOOD, PLANKS)
		for _, offset in { -1.8, 0, 1.8 } do
			rune(parent, Vector3.new(x + offset, floor + 10.5, -83.7), Vector3.xAxis)
		end
	end
	for _, x in { 96, 122, 148, 168 } do
		Kit.lamp(parent, Vector3.new(x, 17, -63), Color3.fromRGB(190, 170, 255), 32, 1.1)
		Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, 19.6, -63), 1.6, Color3.fromRGB(190, 170, 255), NEON))
	end
end

function Wings.apply(parent, layout, plan)
	random = Random.new(Config.World.Seed + 1)
	outside(parent, layout.Levels)
	corridors(parent, layout)
	library(parent, layout, plan)
	charmsRoom(parent, layout)
	runeRoom(parent, layout)
end

return Wings
