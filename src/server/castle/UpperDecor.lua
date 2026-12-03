--// Enfeites dos andares de cima das alas
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent:WaitForChild("Props"))

local UpperDecor = {}

local box, window, sign = Props.box, Props.window, Props.sign

local NEON = Enum.Material.Neon
local PLANKS = Enum.Material.WoodPlanks
local MARBLE = Enum.Material.Marble
local FABRIC = Enum.Material.Fabric
local METAL = Enum.Material.Metal
local GLASS = Enum.Material.Glass

local DARK_WOOD, GLOW, GOLD, PURPLE = Props.DARK_WOOD, Props.GLOW, Props.GOLD, Props.PURPLE
local LAMP = Props.LAMP
local FLOOR_WOOD = Color3.fromRGB(95, 68, 48)
local PAPER = Color3.fromRGB(235, 228, 205)
local IRON = Color3.fromRGB(50, 48, 55)
local BLUE = Color3.fromRGB(40, 60, 120)
local RED = Color3.fromRGB(110, 40, 45)
local GREEN = Color3.fromRGB(35, 90, 70)
local MAGIC = Color3.fromRGB(150, 220, 255)

local random

local function lantern(parent, x, y, z, color, range)
	-- Corredores e salas com luz neutra; a cor quente fica nas velas (Props.candle)
	Kit.lamp(parent, Vector3.new(x, y, z), color or LAMP, range or 32, 1.1)
	Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, y + 2.4, z), 1.5, color or LAMP, NEON))
end

-- Corredor de um andar de cima. side: -1 oeste, 1 leste.
-- rooms = { { z = porta, title = letreiro } } na parede das salas
local function corridor(parent, side, floor, runner, rooms, hallDoor, northDoor, southDoor)
	local center = side * 65
	box(parent, "Tapete", center - 3, center + 3, floor, floor + 0.12, -128, -42, runner, FABRIC)
	if southDoor then
		sign(parent, "PlacaPorta", center - 7, center + 7, floor + 14.8, floor + 17.8, -42.3, -42, Enum.NormalId.Front, southDoor)
	else
		window(parent, center - 6, center + 6, floor + 5, floor + 17, -42.3, -42)
	end
	if northDoor then
		sign(parent, "PlacaPorta", center - 7, center + 7, floor + 14.8, floor + 17.8, -128, -127.7, Enum.NormalId.Back, northDoor)
	else
		window(parent, center - 6, center + 6, floor + 5, floor + 17, -128, -127.7)
	end
	for _, z in { -108, -80, -54 } do
		lantern(parent, center, floor + 16, z)
	end

	local function doorSign(wallX, outward, z, title)
		local near, far = wallX, wallX + outward * 0.3
		local face = if outward > 0 then Enum.NormalId.Right else Enum.NormalId.Left
		sign(parent, "PlacaPorta", math.min(near, far), math.max(near, far), floor + 14.8, floor + 17.8, z - 6, z + 6, face, title)
	end
	for _, room in rooms do
		doorSign(side * 73, -side, room.z, room.title)
	end
	doorSign(side * 57, side, hallDoor, "Grande Escadaria")

	local function clear(z, doorZ)
		return math.abs(z - doorZ) >= 9
	end
	for _, z in { -118, -96, -74, -52 } do
		local free = true
		for _, room in rooms do
			free = free and clear(z, room.z)
		end
		if free then
			Props.painting(parent, random, side * 73, -side, z, floor + 9)
		end
		if clear(z, hallDoor) then
			Props.painting(parent, random, side * 57, side, z, floor + 9)
		end
	end
end

local function history(parent, floor)
	box(parent, "Assoalho", 75, 176, floor, floor + 0.06, -128, -86, FLOOR_WOOD, PLANKS)
	box(parent, "Tapete", 90, 158, floor, floor + 0.12, -112, -102, RED, FABRIC)
	Props.board(parent, 176, -1, floor, -107, "História da Magia\nquem lembra, aprende")
	for _, x in { 94, 110, 126, 142, 158 } do
		window(parent, x - 2.5, x + 2.5, floor + 7, floor + 16, -128, -127.7)
	end
	-- Linha do tempo na parede interna
	for _, x in { 96, 112, 128, 144 } do
		box(parent, "Moldura", x - 4, x + 4, floor + 6, floor + 12, -86.3, -86, GOLD, METAL)
		box(parent, "Gravura", x - 3.4, x + 3.4, floor + 6.6, floor + 11.4, -86.4, -86.3, Color3.fromRGB(190, 170, 130), FABRIC)
	end
	for _, x in { 99, 115, 131, 147 } do
		for _, z in { -120, -94 } do
			box(parent, "Caderno", x - 2.9, x - 1.4, floor + 2.8, floor + 3, z - 1, z + 1, PAPER)
		end
	end
	Kit.decor(Kit.column(parent, "Suporte", Vector3.new(158, floor, -92), 0.4, 3, DARK_WOOD, Enum.Material.Wood))
	Kit.decor(Kit.ball(parent, "Globo", Vector3.new(158, floor + 5, -92), 4, Color3.fromRGB(70, 130, 180), MARBLE))
	for _, x in { 96, 122, 148, 168 } do
		lantern(parent, x, floor + 16, -107)
	end
end

local function creatures(parent, floor)
	box(parent, "Assoalho", 75, 176, floor, floor + 0.06, -84, -42, Color3.fromRGB(105, 95, 70), PLANKS)
	Props.board(parent, 176, -1, floor, -63, "Criaturas\nobserve antes de tocar")
	for _, x in { 94, 110, 126, 142, 158 } do
		window(parent, x - 2.5, x + 2.5, floor + 9, floor + 17, -42.3, -42)
	end
	-- Barras dos viveiros (a parede que bloqueia é invisível, na planta)
	for index, x in { 96, 116, 136, 156 } do
		for offset = 0, 10, 1.25 do
			Kit.decor(Kit.column(parent, "Barra", Vector3.new(x + offset, floor, -52), 0.14, 8, IRON, METAL))
		end
		for z = -50.5, -43, 1.5 do
			Kit.decor(Kit.column(parent, "Barra", Vector3.new(x, floor, z), 0.14, 8, IRON, METAL))
			Kit.decor(Kit.column(parent, "Barra", Vector3.new(x + 10, floor, z), 0.14, 8, IRON, METAL))
		end
		box(parent, "Tampa", x, x + 10, floor + 8, floor + 8.4, -52, -43, IRON, METAL)
		box(parent, "Palha", x + 0.3, x + 9.7, floor, floor + 0.4, -51.7, -43.3, Color3.fromRGB(190, 160, 90), Enum.Material.Grass)
		-- Um bicho encolhido em cada viveiro, de olhos acesos
		local color = Color3.fromHSV(index / 5, 0.45, 0.55)
		local body = Vector3.new(x + 5, floor + 1.7, -47)
		Kit.decor(Kit.ball(parent, "Criatura", body, 2.8, color, FABRIC))
		Kit.decor(Kit.ball(parent, "Cabeca", body + Vector3.new(0, 1.4, -1), 1.6, color, FABRIC))
		for _, side in { -0.35, 0.35 } do
			Kit.decor(Kit.ball(parent, "Olho", body + Vector3.new(side, 1.6, -1.72), 0.3, Color3.fromRGB(255, 220, 90), NEON))
		end
	end
	-- Ninho com ovos junto à parede da porta
	Kit.decor(Kit.column(parent, "Ninho", Vector3.new(84, floor, -48), 2.6, 0.8, Color3.fromRGB(110, 85, 50), Enum.Material.Grass))
	for _, offset in { Vector3.new(-0.9, 1.4, 0), Vector3.new(0.8, 1.4, 0.4), Vector3.new(0, 1.4, -0.9) } do
		Kit.decor(Kit.ball(parent, "Ovo", Vector3.new(84, floor, -48) + offset, 1.3, Color3.fromRGB(200, 230, 215), MARBLE))
	end
	for _, x in { 96, 122, 148, 168 } do
		lantern(parent, x, floor + 16, -64, Color3.fromRGB(215, 240, 170))
	end
end

local function direction(parent, floor)
	local dais = floor + 1
	box(parent, "Assoalho", -152, -75, floor, floor + 0.06, -126, -88, FLOOR_WOOD, PLANKS)
	box(parent, "Tapete", -150, -80, floor, floor + 0.12, -112, -102, PURPLE, FABRIC)
	for _, z in { -122, -92 } do
		window(parent, -176, -175.7, floor + 6, floor + 18, z - 3.5, z + 3.5)
	end
	for _, z in { -113, -101 } do
		Props.painting(parent, random, -176, 1, z, floor + 12)
	end
	-- Sobre a mesa: pergaminho, vela e esfera de vidro
	box(parent, "Pergaminho", -165.6, -163.6, dais + 3, dais + 3.2, -111, -108, PAPER)
	Props.candle(parent, Vector3.new(-164.5, dais + 3, -103))
	local orb = Kit.decor(Kit.ball(parent, "Esfera", Vector3.new(-164.5, dais + 4, -106), 1.8, MAGIC, GLASS))
	orb.Transparency = 0.25
	Kit.light(orb, MAGIC, 14, 1)
	-- Planetário: astros em volta de um sol
	local center = Vector3.new(-120, floor + 6.5, -117)
	local sun = Kit.decor(Kit.ball(parent, "Sol", center, 2.2, GLOW, NEON))
	Kit.light(sun, GLOW, 18, 1)
	for index, radius in { 2.4, 3.6, 4.8, 6 } do
		local angle = index * 1.9
		local position = center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		Kit.decor(Kit.ball(parent, "Astro", position, 0.5 + index * 0.15, Color3.fromHSV(index / 5, 0.5, 0.9), MARBLE))
		for i = 1, 20 do
			local a = i / 20 * math.pi * 2
			local dot = Kit.decor(Kit.ball(parent, "Orbita", center + Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius), 0.14, GOLD, NEON))
			dot.CastShadow = false
		end
	end
	Props.chandelier(parent, Vector3.new(-112, floor + 13, -107), 5, 10, 9)
	for _, x in { -168, -136, -86 } do
		Kit.lamp(parent, Vector3.new(x, floor + 14, -107), GLOW, 34, 1.1)
	end
end

local function trophies(parent, floor)
	box(parent, "Assoalho", -176, -75, floor, floor + 0.06, -84, -42, Color3.fromRGB(170, 160, 150), MARBLE)
	box(parent, "Tapete", -170, -80, floor, floor + 0.12, -67, -59, RED, FABRIC)
	for _, x in { -160, -140, -120, -100 } do
		for _, z in { -75, -51 } do
			local top = floor + 4
			local glass = box(parent, "Vidro", x - 2.7, x + 2.7, top, top + 4, z - 2.7, z + 2.7, Color3.fromRGB(200, 225, 235), GLASS)
			glass.Transparency = 0.8
			Kit.decor(Kit.column(parent, "Haste", Vector3.new(x, top, z), 0.35, 1.2, GOLD, METAL))
			Kit.decor(Kit.column(parent, "Taca", Vector3.new(x, top + 1.2, z), 1, 1.4, GOLD, METAL))
			Kit.decor(Kit.ball(parent, "Gema", Vector3.new(x, top + 3.1, z), 0.7, Config.Outfit.TrimColors[random:NextInteger(1, 4)], NEON))
		end
		Kit.lamp(parent, Vector3.new(x, floor + 12, -63), GLOW, 30, 1)
	end
	-- Estandartes das quatro Ordens, ao sul; janelas ao norte
	for index, x in { -160, -135, -110, -85 } do
		box(parent, "Estandarte", x - 5, x + 5, floor + 8, floor + 20, -42.3, -42, Config.Outfit.TrimColors[index], FABRIC)
		window(parent, x - 3, x + 3, floor + 8, floor + 18, -84, -83.7)
	end
end

local function enchantments(parent, floor)
	box(parent, "Assoalho", 75, 176, floor, floor + 0.06, -128, -42, Color3.fromRGB(90, 75, 110), PLANKS)
	for _, x in { 90, 108, 126, 144, 162 } do
		window(parent, x - 3, x + 3, floor + 6, floor + 18, -128, -127.7)
		window(parent, x - 3, x + 3, floor + 6, floor + 18, -42.3, -42)
	end
	Props.board(parent, 176, -1, floor, -85, "Encantamentos\nnada aqui fica parado")
	-- Círculo de treino no meio da sala
	for _, radius in { 12, 9 } do
		for i = 1, 36 do
			local angle = i / 36 * math.pi * 2
			local position = Vector3.new(126 + math.cos(angle) * radius, floor + 0.15, -85 + math.sin(angle) * radius)
			local mark = Kit.decor(Kit.block(parent, "Traco", Vector3.new(0.35, 0.12, 1.3), CFrame.new(position) * CFrame.Angles(0, -angle, 0), MAGIC, NEON))
			mark.CastShadow = false
		end
	end
	-- Almofadas, livros e luzes que flutuam
	for i = 1, 36 do
		local position = Vector3.new(random:NextNumber(88, 168), floor + random:NextNumber(7, 17), random:NextNumber(-120, -50))
		local frame = CFrame.new(position) * CFrame.Angles(random:NextNumber(-0.5, 0.5), random:NextNumber(0, 6), random:NextNumber(-0.5, 0.5))
		if i % 3 == 0 then
			Kit.decor(Kit.ball(parent, "Centelha", position, 0.6, Color3.fromHSV(random:NextNumber(), 0.45, 1), NEON))
		elseif i % 3 == 1 then
			Kit.decor(Kit.block(parent, "Almofada", Vector3.new(2.2, 0.8, 2.2), frame, Color3.fromHSV(random:NextNumber(), 0.55, 0.6), FABRIC))
		else
			Kit.decor(Kit.block(parent, "LivroVoador", Vector3.new(1.7, 0.35, 1.2), frame, Props.BOOK_COLORS[random:NextInteger(1, #Props.BOOK_COLORS)]))
		end
	end
	for _, x in { 100, 126, 152 } do
		for _, z in { -115, -55 } do
			Props.candle(parent, Vector3.new(x, floor + 3, z))
		end
		lantern(parent, x, floor + 18, -85, Color3.fromRGB(200, 180, 255), 44)
	end
end

function UpperDecor.apply(parent, layout)
	random = Random.new(Config.World.Seed + 2)
	local levels, doors = layout.Levels, layout.Doors
	local first, second = levels.First, levels.Second

	corridor(parent, 1, first, BLUE, {
		{ z = doors.charms, title = "História" }, { z = doors.runes, title = "Criaturas" },
	}, doors.hall, "Galeria dos Fundadores")
	corridor(parent, 1, second, PURPLE, { { z = doors.enchantments, title = "Encantamentos" } }, doors.hallSecond,
		"Torre da Maré", "Torre da Brasa")
	corridor(parent, -1, second, GREEN, {
		{ z = doors.direction, title = "Direção" }, { z = doors.trophies, title = "Troféus" },
	}, doors.hallSecond, "Torre do Sol", "Torre do Bosque")

	history(parent, first)
	creatures(parent, first)
	direction(parent, second)
	trophies(parent, second)
	enchantments(parent, second)
end

return UpperDecor
