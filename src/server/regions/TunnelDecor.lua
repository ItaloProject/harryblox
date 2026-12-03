--// Enfeites do caminho secreto: lanternas, escoras, cristais, galeria e depósito
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent.Parent:WaitForChild("castle"):WaitForChild("Props"))
local Tunnel = require(script.Parent:WaitForChild("Tunnel"))

local TunnelDecor = {}

local box = Props.box

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local WOOD = Enum.Material.Wood
local PLANKS = Enum.Material.WoodPlanks
local SLATE = Enum.Material.Slate
local GLASS = Enum.Material.Glass

local DARK_WOOD, GLOW, GOLD = Props.DARK_WOOD, Props.GLOW, Props.GOLD
local IRON = Color3.fromRGB(45, 45, 52)
local STONE = Color3.fromRGB(110, 104, 98)
local ROOF = Color3.fromRGB(96, 70, 112)

local CRYSTALS = {
	Color3.fromRGB(110, 220, 235),
	Color3.fromRGB(190, 130, 255),
	Color3.fromRGB(140, 235, 170),
}

local FLOOR, TOP = Tunnel.Floor, Tunnel.Top

local function lantern(parent, x, y, z, range, color)
	Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, y, z), 0.9, color or GLOW, NEON))
	Kit.lamp(parent, Vector3.new(x, y - 0.8, z), color or GLOW, range, 1.2)
end

-- Escoras e viga num trecho que corre norte-sul
local function beam(parent, z)
	for _, x in { -6, 5.2 } do
		box(parent, "Escora", x, x + 0.8, FLOOR, TOP, z - 0.4, z + 0.4, DARK_WOOD, WOOD)
	end
	box(parent, "Viga", -6, 6, TOP - 0.7, TOP, z - 0.4, z + 0.4, DARK_WOOD, WOOD)
end

-- Cristal inclinado nascendo do chão ou do teto
local function crystal(parent, random, x, y, z, height)
	local color = CRYSTALS[random:NextInteger(1, #CRYSTALS)]
	local width = height * random:NextNumber(0.22, 0.34)
	local tilt = CFrame.Angles(math.rad(random:NextNumber(-24, 24)), math.rad(random:NextNumber(0, 90)), math.rad(random:NextNumber(-24, 24)))
	local part = Kit.block(parent, "Cristal", Vector3.new(width, height, width), CFrame.new(x, y, z) * tilt, color, NEON)
	Kit.decor(part).Transparency = 0.15
	part.CastShadow = false
end

local function grotto(parent, random)
	-- cachos de cristais junto às paredes, deixando o meio livre
	for _, spot in { { -15, 156 }, { 15, 158 }, { -14, 194 }, { 15, 190 }, { 14, 172 }, { -15, 186 } } do
		for _ = 1, 5 do
			local height = random:NextNumber(1.4, 4.6)
			crystal(parent, random, spot[1] + random:NextNumber(-2, 2), FLOOR + height * 0.4, spot[2] + random:NextNumber(-2, 2), height)
		end
	end
	for _ = 1, 14 do
		local height = random:NextNumber(0.8, 2.4)
		crystal(parent, random, random:NextNumber(-16, 16), TOP - height * 0.4, random:NextNumber(155, 197), height)
	end
	for _ = 1, 22 do
		local x = if random:NextInteger(1, 2) == 1 then random:NextNumber(-17.6, -15) else random:NextNumber(15, 17.6)
		local z = random:NextNumber(153, 167)
		Kit.decor(Kit.ball(parent, "Pedra", Vector3.new(x, FLOOR + 0.3, z), random:NextNumber(0.8, 2.2), STONE, SLATE))
	end
	Kit.lamp(parent, Vector3.new(-10, FLOOR + 4, 188), CRYSTALS[2], 30, 1.4)
	Kit.lamp(parent, Vector3.new(10, FLOOR + 4, 162), CRYSTALS[1], 30, 1.4)
	-- Nicho: tampa e fecho do baú, moedas e uma vela
	box(parent, "Tampa", -28.1, -26.4, FLOOR + 2, FLOOR + 2.6, 172.4, 175.6, DARK_WOOD, PLANKS)
	box(parent, "Fecho", -26.5, -26.3, FLOOR + 1.2, FLOOR + 2.2, 173.7, 174.3, GOLD, METAL)
	for _ = 1, 14 do
		local x, z = random:NextNumber(-26, -23), random:NextNumber(171, 177)
		box(parent, "Moeda", x, x + 0.5, FLOOR, FLOOR + 0.12, z, z + 0.5, GOLD, METAL)
	end
	Props.candle(parent, Vector3.new(-27, FLOOR, 171), 0.6)
end

local function gallery(parent)
	for _, z in Tunnel.Windows do
		for _, x in { -5.9, 5.7 } do
			for _, offset in { -2, 0, 2 } do
				box(parent, "Grade", x, x + 0.2, FLOOR + 3.5, FLOOR + 7.5, z + offset - 0.1, z + offset + 0.1, IRON, METAL)
			end
			box(parent, "Peitoril", x - 0.1, x + 0.3, FLOOR + 3.1, FLOOR + 3.5, z - 3.4, z + 3.4, STONE, SLATE)
		end
	end
	for _, z in { 280.4, 300, 320, 339.6 } do
		beam(parent, z)
	end
	lantern(parent, 0, TOP - 1.4, 300, 26)
	lantern(parent, 0, TOP - 1.4, 320, 26)
end

local function store(parent, random)
	local room = Tunnel.Store
	local floor = room.floor
	-- prateleiras de potes na parede leste, ao sul dos caixotes
	for _, y in { 3, 5.6, 8.2 } do
		box(parent, "Tabua", 66.4, 67.5, floor + y - 0.25, floor + y, 495, 519, DARK_WOOD, PLANKS)
		for z = 496, 518, 2.2 do
			local jar = Kit.decor(Kit.column(parent, "Pote", Vector3.new(66.9, floor + y, z), 0.45, random:NextNumber(0.8, 1.5), Color3.fromHSV(random:NextNumber(), 0.55, 0.95), GLASS))
			jar.Transparency = 0.2
		end
	end
	Props.sack(parent, 66, floor, 492, 2.4, Color3.fromRGB(190, 165, 120))
	lantern(parent, 58, floor + 11, 512, 26, Color3.fromRGB(255, 200, 215))
	lantern(parent, 58, floor + 9, 484, 24)
	Props.roof(parent, room.minX, room.maxX + 1, room.minZ - 1, room.maxZ + 1, room.top + 1, 5)
	for _, z in { 488, 506 } do
		Props.window(parent, 69, 69.2, floor + 4, floor + 9, z - 2, z + 2, true)
	end
end

function TunnelDecor.apply(parent)
	local random = Random.new(41)
	for _, z in { 212, 236, 260, 356, 382, 408, 434, 458 } do
		beam(parent, z)
	end
	for _, z in { 224, 250, 369, 421 } do
		lantern(parent, 5.4, TOP - 2.4, z, 30)
	end
	lantern(parent, 0, TOP - 1.4, 473, 30)
	lantern(parent, 36, TOP - 1.4, 473, 30)
	-- placa discreta para quem chega vindo do castelo
	Props.sign(parent, "PlacaDoce", 62.7, 63, FLOOR + 5, FLOOR + 7, 469, 477, Enum.NormalId.Left, "Cheiro de açúcar")
	grotto(parent, random)
	gallery(parent)
	store(parent, random)
end

return TunnelDecor
