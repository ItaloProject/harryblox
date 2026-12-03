--// Enfeites do desfiladeiro, do Bosque Sussurrante e dos Picos de Geada
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent.Parent:WaitForChild("castle"):WaitForChild("Props"))
local Gorge = require(script.Parent:WaitForChild("Gorge"))
local Woods = require(script.Parent:WaitForChild("Woods"))
local Peaks = require(script.Parent:WaitForChild("Peaks"))

local WildsDecor = {}

local box, sign = Props.box, Props.sign

local NEON = Enum.Material.Neon
local PLANKS = Enum.Material.WoodPlanks
local WOOD = Enum.Material.Wood
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local GRASS = Enum.Material.Grass
local ICE = Enum.Material.Ice
local COBBLE = Enum.Material.Cobblestone

local DARK_WOOD, GLOW = Props.DARK_WOOD, Props.GLOW
local STONE = Color3.fromRGB(118, 114, 104)
local ROCK = Color3.fromRGB(90, 84, 80)
local MOSS = Color3.fromRGB(75, 110, 60)
local IRON = Color3.fromRGB(45, 45, 52)
local SNOW = Color3.fromRGB(235, 240, 248)
local FROST = Color3.fromRGB(150, 215, 255)
local RUNE = Color3.fromRGB(180, 120, 255)
local TEAL = Color3.fromRGB(90, 230, 220)

local random

local function ball(parent, name, x, y, z, diameter, color, material)
	return Kit.decor(Kit.ball(parent, name, Vector3.new(x, y, z), diameter, color, material))
end

local function lantern(parent, x, y, z, range, color)
	ball(parent, "Lanterna", x, y, z, 1.1, color or GLOW, NEON)
	if range then
		Kit.lamp(parent, Vector3.new(x, y + 0.8, z), color or GLOW, range, 1.2)
	end
end

-- Placa sobre um poste; face = lado em que o texto aparece
local function signpost(parent, x, y, z, width, along, face, text)
	Kit.decor(Kit.column(parent, "Poste", Vector3.new(x, y, z), 0.35, 5, DARK_WOOD, WOOD))
	if along == "x" then
		sign(parent, "Placa", x - width / 2, x + width / 2, y + 5, y + 8, z - 0.2, z + 0.2, face, text)
	else
		sign(parent, "Placa", x - 0.2, x + 0.2, y + 5, y + 8, z - width / 2, z + width / 2, face, text)
	end
end

local function gorge(parent)
	local rect, floor, deck = Gorge.Rect, Gorge.Floor, Gorge.Deck

	-- Riacho no fundo, pedras ao pé das paredes e cristais que clareiam o caminho de volta
	local water = box(parent, "Riacho", rect.minX + 2, rect.maxX - 2, floor, floor + 0.15, 307, 315, Color3.fromRGB(70, 150, 190), Enum.Material.Glass)
	water.Transparency = 0.25
	for _ = 1, 150 do
		local x = random:NextNumber(rect.minX + 4, rect.maxX - 4)
		local z = if random:NextInteger(1, 2) == 1 then random:NextNumber(282, 285) else random:NextNumber(335, 338)
		if not (x > 30 and x < 114 and z < 310) then
			ball(parent, "Pedra", x, floor + 0.5, z, random:NextNumber(1.5, 4.5), ROCK, SLATE)
		end
	end
	for _, spot in { { -200, 283 }, { -120, 337 }, { -50, 283 }, { 28, 283 }, { 130, 337 }, { 205, 283 } } do
		ball(parent, "Cristal", spot[1], floor + 2.4, spot[2], 1.8, TEAL, NEON)
	end
	lantern(parent, 36, floor + 6, 292.5, 40, TEAL)
	lantern(parent, 105, deck + 6, 277, 26)
	Kit.decor(Kit.column(parent, "Poste", Vector3.new(105, deck, 277), 0.25, 5.5, IRON, METAL))

	-- Ponte Velha: lampiões, arcos por baixo e musgo
	for _, z in { 273, 347 } do
		for _, x in { -8.5, 8.5 } do
			box(parent, "Pilarete", x - 0.8, x + 0.8, deck, deck + 6, z - 0.8, z + 0.8, STONE, COBBLE)
			lantern(parent, x, deck + 6.8, z, if x > 0 then 30 else nil)
		end
	end
	for _, span in { { 272, 297 }, { 303, 317 }, { 323, 348 } } do
		local middle, half = (span[1] + span[2]) / 2, (span[2] - span[1]) / 2
		local function point(i)
			local angle = i / 10 * math.pi
			return Vector3.new(0, -3 - (1 - math.sin(angle)) * 9, middle - math.cos(angle) * half)
		end
		-- Aduelas inclinadas, emendadas uma na outra
		for i = 0, 9 do
			local a, b = point(i), point(i + 1)
			Kit.decor(Kit.block(parent, "Arco", Vector3.new(15, 2.2, (b - a).Magnitude + 0.8), CFrame.lookAt((a + b) / 2, b), STONE, COBBLE))
		end
	end
	for _ = 1, 40 do
		local x = if random:NextInteger(1, 2) == 1 then -9.1 else 9.1
		ball(parent, "Musgo", x, random:NextNumber(-0.8, 3.2), random:NextNumber(276, 344), random:NextNumber(0.5, 1.3), MOSS, GRASS)
	end
	signpost(parent, 13, 0, 266, 12, "x", Enum.NormalId.Front, "Ponte Velha")
	signpost(parent, -13, 0, 354, 18, "x", Enum.NormalId.Back, "Academia Lumária")
end

local function woods(parent)
	-- Verga do arco antigo, atravessada no caminho
	local a, b = Vector3.new(-376.5, 13.8, 92.5), Vector3.new(-383.5, 13.8, 107.5)
	local middle = (a + b) / 2
	Kit.decor(Kit.block(parent, "Verga", Vector3.new(3.4, 2.2, (a - b).Magnitude + 4), CFrame.lookAt(middle, b), STONE, COBBLE))
	for _, base in { a, b } do
		for _, y in { 3.5, 7, 10 } do
			ball(parent, "RunaDoArco", base.X + 1.7, y, base.Z, 0.7, RUNE, NEON)
		end
	end

	local tower = Woods.Tower
	for _ = 1, 46 do
		local x = random:NextNumber(tower.minX - 3, tower.maxX + 6)
		local z = random:NextNumber(tower.minZ - 3, tower.maxZ + 3)
		local inside = x > tower.minX - 1 and x < tower.maxX + 1 and z > tower.minZ - 1 and z < tower.maxZ + 1
		if not inside and not (x > tower.maxX and z > 10 and z < 28) then
			ball(parent, "PedraCaida", x, 0.4, z, random:NextNumber(1, 3.6), STONE, SLATE)
		end
	end
	for _ = 1, 36 do
		ball(parent, "Hera", tower.minX + 2.1, random:NextNumber(1, 22), random:NextNumber(tower.minZ + 2, tower.maxZ - 2), random:NextNumber(0.8, 2), MOSS, GRASS)
	end
	for i = 0, 4 do
		ball(parent, "RunaDaTorre", tower.minX + 2.2, 5 + math.sin(i * 1.4) * 1.5, 10 + i * 4, 0.9, RUNE, NEON)
	end
	box(parent, "VigaCaida", -496, -480, 12, 13, 14, 15.2, DARK_WOOD, WOOD)
	Kit.lamp(parent, Vector3.new(-494, 7, 18), RUNE, 34, 1.4)
	signpost(parent, -470, 0, 34, 12, "z", Enum.NormalId.Right, "Torre Caída")

	-- Poço dos Sussurros
	local well = Woods.Well
	local water = Kit.decor(Kit.column(parent, "AguaDoPoco", Vector3.new(well.x, 3, well.z), 2.4, 0.2, TEAL, NEON))
	water.Transparency = 0.3
	for _, dx in { -3, 2.4 } do
		box(parent, "Esteio", well.x + dx, well.x + dx + 0.6, 3, 9, well.z - 0.3, well.z + 0.3, DARK_WOOD, WOOD)
	end
	box(parent, "TelhadoDoPoco", well.x - 4, well.x + 4, 9, 9.7, well.z - 3.6, well.z + 3.6, DARK_WOOD, PLANKS)
	Kit.lamp(parent, Vector3.new(well.x, 5, well.z), TEAL, 22, 1.2)

	for _ = 1, 90 do
		local x = random:NextNumber(-500, -440)
		local z = random:NextNumber(0, 120)
		local inside = x > tower.minX - 1 and x < tower.maxX + 1 and z > tower.minZ - 1 and z < tower.maxZ + 1
		if not inside then
			local color = if random:NextInteger(1, 2) == 1 then TEAL else RUNE
			ball(parent, "Cogumelo", x, 0.7, z, random:NextNumber(0.3, 0.9), color, NEON)
		end
	end
end

local function peaks(parent)
	local ledge, half, cave = Peaks.Ledge, Peaks.Half, Peaks.Cave
	signpost(parent, 90, 0, -706, 14, "x", Enum.NormalId.Back, "Picos de Geada")

	for _, spot in { { 8, half, -724 }, { 76, ledge, -736 }, { -16, ledge, -754 } } do
		Kit.decor(Kit.column(parent, "Tocha", Vector3.new(spot[1], spot[2], spot[3]), 0.25, 4.5, DARK_WOOD, WOOD))
		lantern(parent, spot[1], spot[2] + 5.1, spot[3], 30)
	end
	-- Bandeira na ponta da saliência
	Kit.decor(Kit.column(parent, "Mastro", Vector3.new(78, ledge, -754), 0.2, 12, IRON, METAL))
	box(parent, "Bandeira", 78.2, 84, ledge + 8.5, ledge + 11.8, -754.1, -753.9, Props.PURPLE, Enum.Material.Fabric)
	-- Pedras soltas e saliências dos dois lados, para as rampas parecerem rocha
	local CLIFF = Color3.fromRGB(104, 106, 114)
	for _ = 1, 52 do
		local band = if random:NextInteger(1, 2) == 1 then 1 else 2
		local x = random:NextNumber(16, 66)
		local z = if band == 1 then random:NextNumber(-706.5, -704.5) else random:NextNumber(-721.5, -719.5)
		ball(parent, "Pedregulho", x, 0.4, z, random:NextNumber(1.5, 4.5), CLIFF, SLATE)
	end
	for _ = 1, 30 do
		local x = random:NextNumber(16, 66)
		ball(parent, "Pedregulho", x, 0.4, random:NextNumber(-728.5, -726.5), random:NextNumber(1.5, 4), CLIFF, SLATE)
	end
	-- Contrafortes dos dois lados das rampas, para lerem como alvenaria e não como bloco liso
	local function buttress(x, face, top)
		box(parent, "Contraforte", x - 1, x + 1, -1, top, face, face + 0.9, STONE, COBBLE)
		box(parent, "Capa", x - 1.4, x + 1.4, top, top + 0.6, face, face + 1.2, ROCK, SLATE)
	end
	for x = 20, 64, 11 do
		buttress(x, -708, (70 - x) / 56 * half - 1.2)
		buttress(x, -718.9, (70 - x) / 56 * half - 1.2)
	end
	for x = 24, 68, 11 do
		buttress(x, -730, half + (x - 14) / 56 * (ledge - half) - 1.2)
		buttress(x, -740.9, half + (x - 14) / 56 * (ledge - half) - 1.2)
	end
	buttress(76, -730, ledge - 1)
	-- Neve acumulada ao pé das rampas
	for _ = 1, 70 do
		ball(parent, "Neve", random:NextNumber(-30, 100), 0.2, random:NextNumber(-706, -694), random:NextNumber(1, 3.4), SNOW, Enum.Material.Snow)
	end

	-- Caverna: cristais nas laterais, lago congelado e pingentes de gelo
	for _ = 1, 44 do
		local side = if random:NextInteger(1, 2) == 1 then -1 else 1
		local x = side * random:NextNumber(12, 17)
		local z = random:NextNumber(cave.minZ + 4, cave.maxZ - 6)
		local height = random:NextNumber(1.5, 5)
		local cframe = CFrame.new(x, ledge + height / 2 - 0.4, z)
			* CFrame.Angles(random:NextNumber(-0.35, 0.35), random:NextNumber(0, 3), random:NextNumber(-0.35, 0.35))
		local crystal = Kit.decor(Kit.block(parent, "CristalDeGelo", Vector3.new(0.9, height, 0.9), cframe, FROST, NEON))
		crystal.Transparency = 0.25
	end
	local pool = box(parent, "LagoCongelado", -9, 9, ledge, ledge + 0.06, -812, -796, FROST, ICE)
	pool.Reflectance = 0.3
	for _ = 1, 40 do
		local x, z = random:NextNumber(-15, 15), random:NextNumber(cave.minZ + 3, cave.maxZ - 4)
		local length = random:NextNumber(1, 3.5)
		box(parent, "Pingente", x - 0.25, x + 0.25, ledge + 18 - length, ledge + 18.4, z - 0.25, z + 0.25, SNOW, ICE)
	end
	-- Coração da geada, no fundo
	local heart = Kit.decor(Kit.block(parent, "CoracaoDaGeada", Vector3.new(3, 5, 3),
		CFrame.new(0, ledge + 6, -813) * CFrame.Angles(math.rad(45), math.rad(45), 0), FROST, NEON))
	Kit.light(heart, FROST, 40, 1.8)
	Kit.lamp(parent, Vector3.new(0, ledge + 10, -778), FROST, 34, 1.1)
end

function WildsDecor.apply(parent)
	random = Random.new(53)
	gorge(parent)
	woods(parent)
	peaks(parent)
end

return WildsDecor
