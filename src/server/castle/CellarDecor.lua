--// Enfeites do subsolo, da passagem secreta e da saída perto do lago
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent:WaitForChild("Props"))
local Cellar = require(script.Parent:WaitForChild("Cellar"))

local CellarDecor = {}

local box, sign = Props.box, Props.sign

local NEON = Enum.Material.Neon
local PLANKS = Enum.Material.WoodPlanks
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local FABRIC = Enum.Material.Fabric
local GLASS = Enum.Material.Glass
local MARBLE = Enum.Material.Marble
local WOOD = Enum.Material.Wood

local DARK_WOOD, GLOW, GOLD = Props.DARK_WOOD, Props.GLOW, Props.GOLD
local STONE = Color3.fromRGB(120, 112, 108)
local TILE = Color3.fromRGB(105, 100, 105)
local EARTH = Color3.fromRGB(100, 82, 66)
local IRON = Color3.fromRGB(45, 45, 50)
local PAPER = Color3.fromRGB(225, 215, 185)
local BREW = Color3.fromRGB(120, 230, 140)
local CRYSTAL = Color3.fromRGB(175, 120, 255)
local TORCH = Color3.fromRGB(255, 175, 90)
local BOTTLE = { Color3.fromRGB(90, 30, 45), Color3.fromRGB(45, 80, 50), Color3.fromRGB(110, 70, 30) }

local random

-- Lanterna na parede ou no teto; sem range, só brilha (não pesa no celular)
local function lantern(parent, x, y, z, color, range)
	Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, y, z), 1.2, color or TORCH, NEON))
	if range then
		Kit.lamp(parent, Vector3.new(x, y - 1.2, z), color or TORCH, range, 1.2)
	end
end

-- Cilindro deitado ao longo de "x" ou "z"
local function rod(parent, name, center, length, diameter, axis, color, material)
	local turn = if axis == "z" then CFrame.Angles(0, math.rad(90), 0) else CFrame.new()
	local part = Kit.block(parent, name, Vector3.new(length, diameter, diameter), CFrame.new(center) * turn, color, material)
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(length, diameter, diameter)
	return Kit.decor(part)
end

local function jar(parent, position)
	local color = Color3.fromHSV(random:NextNumber(), 0.5, 0.85)
	local glass = Kit.decor(Kit.column(parent, "Pote", position, 0.42, random:NextNumber(0.9, 1.5), color, GLASS))
	glass.Transparency = 0.2
end

-- Tábuas com potes na frente de uma estante; face = x ou z da frente, side = lado
local function jars(parent, axis, face, side, from, to, floor)
	local near, far = math.min(face, face + side * 0.9), math.max(face, face + side * 0.9)
	for _, y in { 3, 6.2 } do
		if axis == "z" then
			box(parent, "Tabua", near, far, floor + y - 0.25, floor + y, from, to, DARK_WOOD, PLANKS)
		else
			box(parent, "Tabua", from, to, floor + y - 0.25, floor + y, near, far, DARK_WOOD, PLANKS)
		end
		for along = from + 1.2, to - 1, 3.2 do
			local across = face + side * 0.45
			jar(parent, if axis == "z" then Vector3.new(across, floor + y, along) else Vector3.new(along, floor + y, across))
		end
	end
end

local function floors(parent, floor)
	local function tile(minX, maxX, minZ, maxZ, color, material)
		box(parent, "Assoalho", minX, maxX, floor, floor + 0.06, minZ, maxZ, color, material or SLATE)
	end
	tile(14, 56, -126, -76, TILE)
	tile(58, 152, -122, -106, STONE, MARBLE)
	tile(58, 124, -104, -42, Color3.fromRGB(75, 90, 80))
	tile(126, 170, -104, -42, EARTH, PLANKS)
	tile(92, 118, -144, -124, Color3.fromRGB(65, 55, 80))
	tile(124, 138, -148, -124, EARTH, PLANKS)
	tile(62, 138, -214, -150, Color3.fromRGB(115, 80, 65))
	tile(140, 208, -196, -182, EARTH, Enum.Material.Ground)
	tile(194, 208, -182, 160, EARTH, Enum.Material.Ground)
end

local function vestibule(parent, floor, levels)
	local hole = Cellar.Holes.hall
	-- Aviso sobre o vão, para quem está no saguão
	for _, x in { hole.minX - 0.3, hole.maxX - 0.3 } do
		box(parent, "Poste", x - 0.3, x + 0.3, levels.Ground, levels.Ground + 14, hole.maxZ - 0.3, hole.maxZ + 0.3, DARK_WOOD, WOOD)
	end
	sign(parent, "PlacaSubsolo", hole.minX, hole.maxX - 0.6, levels.Ground + 11.5, levels.Ground + 14, hole.maxZ - 0.1, hole.maxZ + 0.2, Enum.NormalId.Back, "Subsolo")
	sign(parent, "PlacaPorta", 55.7, 56, floor + 14.8, floor + 17.4, -121, -107, Enum.NormalId.Left, "Laboratório e Adega")
	lantern(parent, 20, floor + 14, -102, TORCH, 34)
	lantern(parent, 48, floor + 14, -100, TORCH, 34)
	for _, spot in { { 17.5, -122.5 }, { 17, -79.5 } } do
		Props.sack(parent, spot[1] + 4, floor, spot[2], 2.6, Color3.fromRGB(170, 145, 100))
	end
end

local function corridor(parent, floor, doorHeight)
	local top = floor + doorHeight
	local function over(x, title, northSide)
		if northSide then
			sign(parent, "PlacaPorta", x - 7, x + 7, top + 0.4, top + 3, -122, -121.7, Enum.NormalId.Back, title)
		else
			sign(parent, "PlacaPorta", x - 7, x + 7, top + 0.4, top + 3, -106.3, -106, Enum.NormalId.Front, title)
		end
	end
	over(90, "Laboratório de Poções", false)
	over(139, "Depósito", false)
	over(105, "Sala Trancada", true)
	over(131, "Adega", true)
	lantern(parent, 72, floor + 17, -114, TORCH, 36)
	lantern(parent, 122, floor + 17, -114, TORCH, 36)
	lantern(parent, 150, floor + 14, -119)
end

local function lockedRoom(parent, floor, doorHeight)
	for x = 100.6, 109.5, 1.45 do
		box(parent, "Barra", x - 0.18, x + 0.18, floor, floor + doorHeight, -123.2, -122.8, IRON, METAL)
	end
	for _, y in { 2.5, 7.5, 12.5 } do
		box(parent, "Travessa", 100, 110, floor + y, floor + y + 0.35, -123.3, -122.7, IRON, METAL)
	end
	box(parent, "Cadeado", 104.1, 105.9, floor + 5.2, floor + 7, -122.7, -122.1, GOLD, METAL)
	box(parent, "Fechadura", 104.8, 105.2, floor + 5.6, floor + 6.4, -122.1, -122, IRON, METAL)

	-- O que se vê lá dentro: um cristal sobre o pedestal e livros esquecidos
	local crystal = Kit.decor(Kit.block(parent, "Cristal", Vector3.new(1.6, 2.6, 1.6),
		CFrame.new(105, floor + 5.2, -136) * CFrame.Angles(math.rad(45), math.rad(45), 0), CRYSTAL, NEON))
	Kit.light(crystal, CRYSTAL, 22, 1.4)
	for i = 1, 14 do
		local x, z = random:NextNumber(93, 98), random:NextNumber(-143, -128)
		if i > 7 then
			x = random:NextNumber(112, 117)
		end
		local color = Props.BOOK_COLORS[random:NextInteger(1, #Props.BOOK_COLORS)]
		Kit.decor(Kit.block(parent, "LivroCaido", Vector3.new(1.6, 0.4, 1.1),
			CFrame.new(x, floor + 0.3 + random:NextNumber(0, 0.5), z) * CFrame.Angles(0, random:NextNumber(0, 3), 0), color))
	end
end

local function laboratory(parent, floor)
	for _, x in { 72, 98 } do
		for _, z in { -92, -72, -52 } do
			local top = floor + 3
			for i = 0, 2 do
				local spot = Vector3.new(x + 2 + i * 3.4, top, z + random:NextNumber(1, 3))
				local color = Color3.fromHSV(random:NextNumber(), 0.65, 1)
				Kit.decor(Kit.ball(parent, "Frasco", spot + Vector3.new(0, 0.5, 0), 1, color, if i == 1 then NEON else GLASS))
				Kit.decor(Kit.column(parent, "Gargalo", spot + Vector3.new(0, 0.9, 0), 0.18, 0.6, PAPER, GLASS))
			end
			box(parent, "Receita", x + 10, x + 11.6, top, top + 0.08, z + 1, z + 3, PAPER)
		end
	end
	jars(parent, "x", -44, -1, 70, 110, floor)
	Props.board(parent, 58, 1, floor, -80, "Poções\nmexa devagar,\nespere o cheiro mudar")
	-- Ervas penduradas secando
	for _, z in { -94, -66 } do
		box(parent, "Varal", 64, 118, floor + 17, floor + 17.2, z - 0.1, z + 0.1, DARK_WOOD, WOOD)
		for x = 67, 115, 6 do
			box(parent, "Fio", x - 0.06, x + 0.06, floor + 15.6, floor + 17, z - 0.06, z + 0.06, PAPER, FABRIC)
			Kit.decor(Kit.ball(parent, "Erva", Vector3.new(x, floor + 14.9, z), random:NextNumber(1.1, 1.7),
				Color3.fromHSV(random:NextNumber(0.18, 0.4), 0.6, 0.55), Enum.Material.Grass))
		end
	end
	-- Névoa verde ao pé dos dois caldeirões
	for _, z in { -90, -74 } do
		local ring = Kit.decor(Kit.column(parent, "Circulo", Vector3.new(116, floor + 0.07, z), 3.2, 0.05, BREW, NEON))
		ring.Transparency = 0.75
	end
	lantern(parent, 84, floor + 15, -62, GLOW, 36)
	lantern(parent, 84, floor + 15, -90, GLOW, 36)
	lantern(parent, 110, floor + 15, -52, BREW, 30)
end

local function storeroom(parent, floor)
	for _, x in { 144, 156 } do
		jars(parent, "z", x, -1, -94, -58, floor)
		jars(parent, "z", x + 3, 1, -94, -58, floor)
	end
	jars(parent, "z", 167, -1, -102, -44, floor)
	jars(parent, "x", -45, -1, 146, 165, floor)
	for _, spot in { { 129, -97 }, { 133, -99 }, { 129, -92 }, { 130, -70 }, { 164, -99 } } do
		Props.sack(parent, spot[1], floor, spot[2], 3, Color3.fromRGB(165, 140, 95))
	end
	Kit.decor(Kit.column(parent, "Tampa", Vector3.new(131, floor + 4, -46), 2.6, 0.3, DARK_WOOD, PLANKS))
	lantern(parent, 136, floor + 15, -76, TORCH, 34)
	lantern(parent, 163, floor + 15, -76, TORCH, 28)
end

local function winery(parent, floor, levels)
	for _, x in { 70, 84, 98 } do
		for _, face in { { x, -1 }, { x + 3, 1 } } do
			for _, y in { 2, 4.6, 7.2 } do
				local across = face[1] + face[2] * 0.3
				box(parent, "Apoio", math.min(face[1], across), math.max(face[1], across), floor + y - 0.75, floor + y - 0.55, -199.5, -162.5, DARK_WOOD, PLANKS)
				for z = -198, -164, 3.4 do
					rod(parent, "Garrafa", Vector3.new(face[1] + face[2] * 0.35, floor + y, z), 0.7, 1, "x", BOTTLE[random:NextInteger(1, #BOTTLE)], GLASS)
				end
			end
		end
	end
	-- Tampas e aros na frente dos barris
	for _, x in { 71, 81, 91, 101 } do
		rod(parent, "Aro", Vector3.new(x, floor + 2.5, -156.1), 0.2, 5, "z", IRON, METAL)
		rod(parent, "Tampa", Vector3.new(x, floor + 2.5, -156.25), 0.2, 4.4, "z", Color3.fromRGB(120, 82, 50), PLANKS)
		rod(parent, "Torneira", Vector3.new(x, floor + 1.4, -156.7), 0.8, 0.35, "z", GOLD, METAL)
	end
	-- Estante falsa na frente da passagem: parece parede de garrafas, mas atravessa-se
	local height = Cellar.PassageTop - floor
	local panel = box(parent, "EstanteFalsa", 138.05, 138.35, floor, floor + height, -196, -182, Color3.fromRGB(60, 38, 25), WOOD)
	panel.CastShadow = false
	for _, y in { 1.4, 3.8, 6.2, 8.6 } do
		box(parent, "Apoio", 137.6, 138.05, floor + y - 0.75, floor + y - 0.55, -196, -182, DARK_WOOD, PLANKS)
		for z = -194.6, -183, 2.3 do
			rod(parent, "Garrafa", Vector3.new(137.75, floor + y, z), 0.55, 1, "x", BOTTLE[random:NextInteger(1, #BOTTLE)], GLASS)
		end
	end
	-- A pista: uma vela acesa e riscos no chão de tanto a estante ser atravessada
	Props.candle(parent, Vector3.new(136.8, floor, -181), 0.6)
	for z = -193, -185, 2 do
		box(parent, "Risco", 133.5, 137.4, floor + 0.07, floor + 0.09, z, z + 0.18, Color3.fromRGB(190, 175, 150), SLATE)
	end
	local pantry = Cellar.Holes.pantry
	sign(parent, "PlacaAdega", pantry.minX + 1, pantry.maxX - 1, levels.Ground + 13, levels.Ground + 15.6, pantry.maxZ - 0.1, pantry.maxZ + 0.2, Enum.NormalId.Back, "Adega")
	lantern(parent, 77, floor + 15, -180, TORCH, 32)
	lantern(parent, 110, floor + 15, -196, TORCH, 36)
	lantern(parent, 131, floor + 15, -156)
end

local function passage(parent, floor)
	local top = Cellar.PassageTop
	local function beamAcross(z) -- trecho que corre norte-sul
		for _, x in { 194, 207.2 } do
			box(parent, "Escora", x, x + 0.8, floor, top, z - 0.4, z + 0.4, DARK_WOOD, WOOD)
		end
		box(parent, "Viga", 194, 208, top - 0.8, top, z - 0.4, z + 0.4, DARK_WOOD, WOOD)
	end
	for z = -170, 140, 26 do
		beamAcross(z)
	end
	for _, x in { 152, 176 } do
		for _, z in { -196, -182.8 } do
			box(parent, "Escora", x - 0.4, x + 0.4, floor, top, z, z + 0.8, DARK_WOOD, WOOD)
		end
		box(parent, "Viga", x - 0.4, x + 0.4, top - 0.8, top, -196, -182, DARK_WOOD, WOOD)
	end
	lantern(parent, 158, top - 1.4, -189, TORCH, 34)
	lantern(parent, 196, top - 1.4, -189, TORCH, 34)
	for _, z in { -144, -92, -40, 12, 64, 116 } do
		lantern(parent, 201, top - 1.4, z, TORCH, 40)
	end
	-- Cogumelos que brilham, cada vez mais perto da saída
	for _ = 1, 60 do
		local t = random:NextNumber()
		local z = 160 - 220 * t * t
		local x = if random:NextInteger(1, 2) == 1 then random:NextNumber(194.4, 195.6) else random:NextNumber(206.4, 207.6)
		local color = if random:NextInteger(1, 2) == 1 then Color3.fromRGB(90, 230, 220) else Color3.fromRGB(210, 130, 255)
		Kit.decor(Kit.ball(parent, "Cogumelo", Vector3.new(x, floor + 0.6, z), random:NextNumber(0.4, 0.9), color, NEON))
	end
	-- Pedras caídas encostadas na parede
	for _ = 1, 16 do
		local spot = Vector3.new(random:NextNumber(194.3, 195.3), floor + 0.3, random:NextNumber(-176, 140))
		Kit.decor(Kit.ball(parent, "Pedra", spot, random:NextNumber(0.8, 1.8), STONE, SLATE))
	end
end

-- Caminho secreto até a Doceria: barris falsos na entrada, que se atravessam, e
-- escoras e lanternas até o limite do castelo
local function secretWay(parent, floor)
	local top = Cellar.PassageTop
	box(parent, "ParedeFalsa", 43, 53, floor, top, -74.9, -74.6, Color3.fromRGB(58, 38, 25), WOOD).CastShadow = false
	for row, count in { 3, 3, 2 } do
		for i = 1, count do
			local x = 43 + (i - 0.5) * 10 / 3 + (if count == 2 then 10 / 6 else 0)
			local y = floor + 1.65 + (row - 1) * 3.2
			rod(parent, "BarrilFalso", Vector3.new(x, y, -75.8), 1.6, 3.2, "z", Color3.fromRGB(110, 74, 46), PLANKS)
			rod(parent, "TampaFalsa", Vector3.new(x, y, -76.65), 0.15, 2.6, "z", Color3.fromRGB(128, 90, 56), PLANKS)
		end
	end
	local function beamAcross(z)
		for _, x in { -6, 5.2 } do
			box(parent, "Escora", x, x + 0.8, floor, top, z - 0.4, z + 0.4, DARK_WOOD, WOOD)
		end
		box(parent, "Viga", -6, 6, top - 0.7, top, z - 0.4, z + 0.4, DARK_WOOD, WOOD)
	end
	for z = -34, 144, 25 do
		beamAcross(z)
	end
	lantern(parent, 48, top - 1.4, -67, TORCH, 24)
	lantern(parent, 22, top - 1.4, -54, TORCH, 28)
	for _, z in { -20, 20, 62, 104, 142 } do
		lantern(parent, 4.8, top - 2.2, z, TORCH, 30)
	end
end

-- Saída a céu aberto, entre o castelo e o Lago Espelhado
local function dock(parent, levels)
	local ground = levels.Ground
	for _, z in { 143, 163 } do
		Kit.decor(Kit.column(parent, "Pilar", Vector3.new(237, ground, z), 0.9, 12, STONE, SLATE))
		Kit.decor(Kit.ball(parent, "Remate", Vector3.new(237, ground + 12.6, z), 1.8, STONE, SLATE))
	end
	sign(parent, "PlacaSaida", 236.8, 237.2, ground + 9, ground + 12, 144, 162, Enum.NormalId.Right, "Ancoradouro do Lago")
	lantern(parent, 238.5, ground + 8, 144.5, TORCH, 30)
	-- Pedras disfarçando o poço, do lado do castelo
	for _ = 1, 40 do
		local z = if random:NextInteger(1, 2) == 1 then random:NextNumber(138.5, 142) else random:NextNumber(163, 166)
		local spot = Vector3.new(random:NextNumber(204, 232), ground + 0.4, z)
		Kit.decor(Kit.ball(parent, "Rocha", spot, random:NextNumber(1.2, 3.4), STONE, SLATE))
	end
	-- Pedras de passo até o píer
	for i = 0, 8 do
		local x = 242 + i * 4
		local z = 153 + i * 0.8 + random:NextNumber(-0.7, 0.7)
		box(parent, "Passo", x - 1.3, x + 1.3, 0, 0.25, z - 1.4, z + 1.4, STONE, SLATE)
	end
end

function CellarDecor.apply(parent, layout)
	random = Random.new(23)
	local levels = layout.Levels
	local floor = Cellar.Floor
	local doorHeight = layout.WingDoor.height
	floors(parent, floor)
	vestibule(parent, floor, levels)
	corridor(parent, floor, doorHeight)
	lockedRoom(parent, floor, doorHeight)
	laboratory(parent, floor)
	storeroom(parent, floor)
	winery(parent, floor, levels)
	passage(parent, floor)
	secretWay(parent, floor)
	dock(parent, levels)
end

return CellarDecor
