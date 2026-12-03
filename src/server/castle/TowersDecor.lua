--// Enfeites das Torres das Ordens, das passarelas e do Observatório
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Orders = require(Shared:WaitForChild("Orders"))
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent:WaitForChild("Props"))
local Towers = require(script.Parent:WaitForChild("Towers"))

local TowersDecor = {}

local box, window, sign = Props.box, Props.window, Props.sign

local NEON = Enum.Material.Neon
local BRICK = Enum.Material.Brick
local SLATE = Enum.Material.Slate
local PLANKS = Enum.Material.WoodPlanks
local MARBLE = Enum.Material.Marble
local FABRIC = Enum.Material.Fabric
local METAL = Enum.Material.Metal
local GLASS = Enum.Material.Glass

local DARK_WOOD, GLOW, GOLD, ROOF = Props.DARK_WOOD, Props.GLOW, Props.GOLD, Props.ROOF
local LAMP = Props.LAMP
local STONE = Color3.fromRGB(160, 152, 145)
local DARK_STONE = Color3.fromRGB(115, 108, 105)
local FLOOR_WOOD = Color3.fromRGB(95, 68, 48)
local PAPER = Color3.fromRGB(235, 228, 205)
local WHITE = Color3.fromRGB(235, 238, 240)
local NIGHT = Color3.fromRGB(30, 36, 75)
local STAR = Color3.fromRGB(210, 225, 255)
local FIRE = Color3.fromRGB(255, 130, 40)

local random

local function lantern(parent, x, y, z, color, range)
	if range then
		Kit.lamp(parent, Vector3.new(x, y, z), color or GLOW, range, 1.1)
	end
	Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, y + 2.4, z), 1.4, color or GLOW, NEON))
end

local function pointedRoof(parent, base, radius, height, color)
	for _, part in Kit.cone(parent, base, radius, height, color, SLATE) do
		Kit.decor(part)
	end
end

---------------------------------------------------------------- Torres

local function towerOutside(parent, spec, levels, color)
	local side, zMin = spec.side, spec.zMin
	local zMax = zMin + Towers.Size
	local center = Vector3.new(side * 157, levels.HallTop + levels.Slab, (zMin + zMax) / 2)
	local order = Orders.List[spec.order]

	-- Coroamento redondo sobre o corpo quadrado, com a cor da Ordem
	Kit.decor(Kit.column(parent, "Coroa", center, 21, 8, STONE, BRICK))
	Kit.decor(Kit.column(parent, "FaixaDaOrdem", center + Vector3.new(0, 3, 0), 21.3, 2, color, FABRIC))
	Kit.decor(Kit.column(parent, "Beiral", center + Vector3.new(0, 8, 0), 23, 2, DARK_STONE, SLATE))
	pointedRoof(parent, center + Vector3.new(0, 10, 0), 23.5, 26, ROOF)
	local top = center + Vector3.new(0, 36, 0)
	Kit.decor(Kit.column(parent, "Mastro", top, 0.3, 9, DARK_WOOD, Enum.Material.Wood))
	box(parent, "Bandeira", top.X + 0.3, top.X + 7, top.Y + 5, top.Y + 9, top.Z - 0.1, top.Z + 0.1, color, FABRIC)
	for _, offset in { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) } do
		local spot = center + offset * 20.9 + Vector3.new(0, 1.5, 0)
		local half = Vector3.new(if offset.X ~= 0 then 0.3 else 1.2, 2, if offset.Z ~= 0 then 0.3 else 1.2)
		local low, high = spot + Vector3.new(0, 1.5, 0) - half, spot + Vector3.new(0, 1.5, 0) + half
		window(parent, low.X, high.X, low.Y, high.Y, low.Z, high.Z)
	end

	-- Torreões nos quatro cantos
	for _, x in { 134, 180 } do
		for _, z in { zMin, zMax } do
			local base = Vector3.new(side * x, 0, z)
			Kit.decor(Kit.column(parent, "Torreao", base, 2.6, 74, STONE, BRICK))
			Kit.decor(Kit.column(parent, "Beiral", base + Vector3.new(0, 74, 0), 3.2, 1.2, DARK_STONE, SLATE))
			pointedRoof(parent, base + Vector3.new(0, 75.2, 0), 3.4, 10, ROOF)
		end
	end

	-- Janelas e placas
	local function span(near, far)
		return math.min(side * near, side * far), math.max(side * near, side * far)
	end
	for _, y in { 8, 30, 52 } do
		for _, x in { 145, 157, 169 } do
			local minX, maxX = span(x - 2.5, x + 2.5)
			window(parent, minX, maxX, y, y + 10, zMin - 0.3, zMin)
			window(parent, minX, maxX, y, y + 10, zMax, zMax + 0.3)
		end
		for _, z in { zMin + 12, zMin + 23, zMin + 34 } do
			local minX, maxX = span(180, 180.3)
			window(parent, minX, maxX, y, y + 10, z - 2.5, z + 2.5)
		end
		local minX, maxX = span(133.7, 134)
		window(parent, minX, maxX, y, y + 10, zMin + 8, zMin + 13)
	end
	local minX, maxX = span(133.7, 134)
	local face = if side < 0 then Enum.NormalId.Right else Enum.NormalId.Left
	sign(parent, "PlacaTorre", minX, maxX, 15.4, 18.4, spec.door - 7, spec.door + 7, face, order.tower)
end

local function commonRoom(parent, spec, levels, color)
	local side, zMin = spec.side, spec.zMin
	local z0, z1 = zMin + 2, zMin + Towers.Size - 2
	local floor = levels.Ground
	local order = Orders.List[spec.order]
	local function b(name, near, far, minY, maxY, minZ, maxZ, tint, material)
		return box(parent, name, math.min(side * near, side * far), math.max(side * near, side * far), minY, maxY, minZ, maxZ, tint, material)
	end

	b("Assoalho", 136, 178, floor, floor + 0.06, z0, z1, FLOOR_WOOD, PLANKS)
	b("Tapete", 139, 163, floor, floor + 0.12, z0 + 5, z0 + 28, color:Lerp(Color3.new(0, 0, 0), 0.22), FABRIC)
	-- Lareira acesa, com o estandarte da Ordem acima
	b("Fornalha", 146, 152, floor + 0.5, floor + 5, z0 + 3, z0 + 3.2, Color3.fromRGB(25, 20, 18), SLATE)
	for _ = 1, 9 do
		local spot = Vector3.new(side * random:NextNumber(146.8, 151.2), floor + random:NextNumber(0.9, 2.8), z0 + 3.4)
		Kit.decor(Kit.ball(parent, "Chama", spot, random:NextNumber(0.5, 1.4), Color3.fromHSV(random:NextNumber(0.03, 0.12), 0.85, 1), NEON))
	end
	Kit.lamp(parent, Vector3.new(side * 149, floor + 3, z0 + 5), FIRE, 26, 1.4)
	local banner = b("Estandarte", 143, 155, floor + 10, floor + 19, z0, z0 + 0.3, color, FABRIC)
	Kit.sign(banner, Enum.NormalId.Back, "Ordem " .. (if order.name == "Maré" or order.name == "Brasa" then "da " else "do ") .. order.name)
	-- Almofadas, livros e velas
	for _, x in { 146.5, 149.5, 152 } do
		Kit.decor(Kit.ball(parent, "Almofada", Vector3.new(side * x, floor + 2.7, z0 + 9.5), 1.5, color, FABRIC))
	end
	for _, x in { 146, 151, 156 } do
		b("LivroAberto", x - 1, x + 1, floor + 3, floor + 3.15, z0 + 19.2, z0 + 20.8, PAPER)
		Props.candle(parent, Vector3.new(side * (x + 2), floor + 3, z0 + 20))
	end
	for _, x in { 145, 157 } do
		local minX, maxX = math.min(side * (x - 2.5), side * (x + 2.5)), math.max(side * (x - 2.5), side * (x + 2.5))
		window(parent, minX, maxX, floor + 7, floor + 16, z1 - 0.3, z1)
	end
	Props.chandelier(parent, Vector3.new(side * 150, floor + 14, z0 + 21), 4, 8, 6.4)
end

local function dormitory(parent, spec, floor, color)
	local side, zMin = spec.side, spec.zMin
	local z0, z1 = zMin + 2, zMin + Towers.Size - 2
	local function span(near, far)
		return math.min(side * near, side * far), math.max(side * near, side * far)
	end
	local function b(name, near, far, minY, maxY, minZ, maxZ, tint, material)
		local minX, maxX = span(near, far)
		return box(parent, name, minX, maxX, minY, maxY, minZ, maxZ, tint, material)
	end

	b("Tapete", 140, 162, floor, floor + 0.1, z0 + 9, z0 + 16, color, FABRIC)
	local function bedding(x, from, to, pillowFrom, pillowTo)
		b("Coberta", x, x + 6, floor + 1.8, floor + 2.1, from, to, color, FABRIC)
		b("Travesseiro", x + 1, x + 5, floor + 1.8, floor + 2.5, pillowFrom, pillowTo, WHITE, FABRIC)
		-- Cabeceira e dossel
		b("Cabeceira", x, x + 6, floor + 1.8, floor + 5, pillowFrom - 0.3, pillowFrom, DARK_WOOD, PLANKS)
	end
	for _, x in { 137, 147 } do
		bedding(x, z0 + 3, z0 + 7.8, z0 + 0.5, z0 + 2.4)
	end
	for _, x in { 146, 155 } do
		bedding(x, z0 + 19.4, z0 + 23.8, z0 + 17.4, z0 + 19)
	end
	b("TampaDoBau", 137, 140, floor + 2.4, floor + 2.7, z0 + 11, z0 + 15, GOLD, METAL)
	Props.candle(parent, Vector3.new(side * 138.5, floor + 2.7, z0 + 13))
	for _, x in { 142, 154 } do
		local minX, maxX = span(x - 2.5, x + 2.5)
		window(parent, minX, maxX, floor + 8, floor + 17, z0, z0 + 0.3)
		window(parent, minX, maxX, floor + 7, floor + 16, z1 - 0.3, z1)
	end
	lantern(parent, side * 150, floor + 16, zMin + 31, LAMP, 38)
	lantern(parent, side * 171, floor + 14, zMin + 5, LAMP, 28)
end

---------------------------------------------------------------- Passarelas

local function bridges(parent, levels)
	local second = levels.Second
	local top = second + 15

	for _, side in { -1, 1 } do
		-- Colunetas ao longo das duas beiradas
		local function post(x, z)
			Kit.decor(Kit.column(parent, "Coluneta", Vector3.new(side * x, second, z), 0.45, 15, STONE, BRICK))
		end
		local function alongZ(x, from, to)
			for z = from, to, 12 do
				post(x, z)
			end
		end
		local function alongX(z, from, to)
			for x = from, to, 12 do
				post(x, z)
			end
		end
		alongZ(60.3, -240, -134)
		alongZ(73.7, -226, -134)
		alongX(-241.7, 60.3, 133)
		alongX(-228.3, 74, 133)
		alongZ(60.3, -36, 100)
		alongZ(73.7, -36, 86)
		alongX(101.7, 61, 133)
		alongX(88.3, 74, 133)

		local function slate(near, far, minZ, maxZ)
			box(parent, "Cumeeira", math.min(side * near, side * far), math.max(side * near, side * far), top + 1, top + 1.6, minZ, maxZ, ROOF, SLATE)
		end
		slate(59.5, 74.5, -228, -132)
		slate(59.5, 134, -242.5, -227.5)
		slate(59.5, 74.5, -38, 88)
		slate(59.5, 134, 87.5, 102.5)

		-- Lanternas penduradas; só algumas iluminam, para poupar o celular
		local function hang(x, z, lit)
			Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(side * x, top - 1.4, z), 1.2, GLOW, NEON))
			if lit then
				Kit.lamp(parent, Vector3.new(side * x, top - 3, z), GLOW, 40, 1)
			end
		end
		for index, z in { -150, -174, -198, -222 } do
			hang(67, z, index % 2 == 1)
		end
		hang(86, -235, false)
		hang(110, -235, true)
		for index, z in { -22, 6, 34, 62, 90 } do
			hang(67, z, index % 2 == 1)
		end
		hang(86, 95, false)
		hang(112, 95, true)

		-- Pátios dos fundos e do sul: postes junto ao caminho das torres
		for _, spot in { { 118, -222 }, { 118, 82 } } do
			Kit.column(parent, "Poste", Vector3.new(side * spot[1], levels.Ground, spot[2]), 0.35, 8, DARK_WOOD, Enum.Material.Wood)
			local flame = Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(side * spot[1], levels.Ground + 8.7, spot[2]), 1.4, GLOW, NEON))
			Kit.light(flame, GLOW, 30, 1.2)
		end
	end
end

---------------------------------------------------------------- Observatório

local function stars(parent, minX, maxX, y, minZ, maxZ, count)
	for _ = 1, count do
		local spot = Vector3.new(random:NextNumber(minX, maxX), y, random:NextNumber(minZ, maxZ))
		local star = Kit.decor(Kit.ball(parent, "Estrela", spot, random:NextNumber(0.2, 0.55), STAR, NEON))
		star.CastShadow = false
	end
end

local function observatory(parent, layout)
	local levels = layout.Levels
	local base = levels.Ground + 2
	local terrace = Towers.Terrace
	local wingTop = levels.Ground + 24

	-- Portas no fundo do Salão Principal
	for _, side in { -1, 1 } do
		local x = side * layout.Doors.observatory
		sign(parent, "PlacaPorta", x - 6, x + 6, 16.8, 18.4, -246, -245.7, Enum.NormalId.Back, "Observatório")
	end

	-- Salas dos lados
	box(parent, "Assoalho", -43, -15, base, base + 0.06, -278, -250, NIGHT, MARBLE)
	box(parent, "Assoalho", 15, 43, base, base + 0.06, -278, -250, FLOOR_WOOD, PLANKS)
	for _, side in { -1, 1 } do
		local minX, maxX = math.min(side * 15, side * 43), math.max(side * 15, side * 43)
		stars(parent, minX + 1, maxX - 1, wingTop - 0.4, -277, -251, 45)
		lantern(parent, side * 24, base + 14, -262, Color3.fromRGB(180, 200, 255), 34)
		lantern(parent, side * 38, base + 14, -258, GLOW, 28)
		Props.roof(parent, math.min(side * 14, side * 46), math.max(side * 14, side * 46), -282, -248, wingTop + levels.Slab, 10)
		for _, x in { 22, 36 } do
			window(parent, side * x - 3, side * x + 3, 9, 19, -280.3, -280)
		end
		window(parent, side * 45 - 0.15, side * 45 + 0.15, 9, 19, -270, -262)
	end
	sign(parent, "PlacaSala", -38, -22, base + 14, base + 18, -278, -277.7, Enum.NormalId.Back, "Sala de Astronomia")
	sign(parent, "PlacaSala", 22, 38, base + 14, base + 18, -278, -277.7, Enum.NormalId.Back, "Mapas Celestes")
	-- Cartas do céu nas paredes
	for _, x in { -36, -24, 24, 36 } do
		box(parent, "Carta", x - 4.5, x + 4.5, base + 5, base + 12.5, -278, -277.8, NIGHT, FABRIC)
		stars(parent, x - 3.8, x + 3.8, base + random:NextNumber(6.5, 11), -277.7, -277.6, 7)
	end
	-- Astronomia: instrumentos sobre a mesa e um planetário no pedestal
	box(parent, "Papeis", -38, -35, base + 3, base + 3.15, -273.5, -270.5, PAPER)
	Kit.decor(Kit.block(parent, "Luneta", Vector3.new(4, 0.5, 0.5), CFrame.new(-29, base + 3.6, -272) * CFrame.Angles(0, 0.4, 0.15), GOLD, METAL))
	Props.candle(parent, Vector3.new(-26, base + 3, -270.5))
	local sun = Vector3.new(-20, base + 5.6, -273)
	Kit.decor(Kit.ball(parent, "Sol", sun, 1.6, GLOW, NEON))
	for index, radius in { 1.6, 2.4, 3.2 } do
		local angle = index * 2.1
		local spot = sun + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius * 0.6)
		Kit.decor(Kit.ball(parent, "Astro", spot, 0.5 + index * 0.18, Color3.fromHSV(index / 4, 0.5, 0.9), MARBLE))
	end
	-- Mapas: o céu aberto sobre a mesa e rolos no armário
	box(parent, "MapaDoCeu", 23, 37, base + 3, base + 3.12, -274, -266, NIGHT, FABRIC)
	stars(parent, 24, 36, base + 3.2, -273, -267, 22)
	for y = 2, 8, 3 do
		for z = -274, -264, 2.5 do
			box(parent, "Rolo", 38.4, 39, base + y, base + y + 0.8, z - 0.9, z + 0.9, PAPER)
		end
	end

	-- Dentro da torre: lanternas e janelas ao longo da subida
	local corners = { Vector3.new(-9.5, 0, -274.5), Vector3.new(9.5, 0, -274.5), Vector3.new(9.5, 0, -255.5), Vector3.new(-9.5, 0, -255.5) }
	for i = 1, 9 do
		local corner = corners[(i - 1) % 4 + 1]
		local y = base + i * 10 + 4
		Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(corner.X * 1.3, y, corner.Z), 1, GLOW, NEON))
		if i % 2 == 1 then
			Kit.lamp(parent, Vector3.new(corner.X, y, corner.Z), GLOW, 30, 1.1)
		end
	end
	lantern(parent, 0, base + 9, -255.5, GLOW, 24)
	-- Janelas por fora e por dentro; ao sul o telhado do Salão cobre a parte de baixo
	-- As de dentro param antes da laje, para não aparecerem no piso do terraço
	local ceiling = terrace - levels.Slab - 0.5
	local function inside(minX, maxX, y, minZ, maxZ)
		window(parent, minX, maxX, y, math.min(y + 7, ceiling), minZ, maxZ)
	end
	for y = 34, 90, 14 do
		window(parent, -3, 3, y, y + 7, -280.3, -280)
		inside(-3, 3, y + 3, -278, -277.7)
		window(parent, -15.3, -15, y, y + 7, -268, -262)
		inside(-13, -12.7, y + 5, -268, -262)
		window(parent, 15, 15.3, y, y + 7, -268, -262)
		inside(12.7, 13, y + 7, -268, -262)
		if y > 74 then
			window(parent, -3, 3, y, y + 7, -250, -249.7)
		end
	end
	Kit.decor(Kit.box(parent, "Cinta", -16, 16, terrace - 3, terrace - 1.6, -281, -280, DARK_STONE, SLATE))
	Kit.decor(Kit.box(parent, "Cinta", -16, 16, terrace - 3, terrace - 1.6, -250, -249, DARK_STONE, SLATE))
	for _, x in { -16, 15 } do
		Kit.decor(Kit.box(parent, "Cinta", x, x + 1, terrace - 3, terrace - 1.6, -280, -250, DARK_STONE, SLATE))
	end

	-- Terraço: cúpula sobre colunas, luneta e a rosa dos ventos
	local center = Vector3.new(0, terrace + 14, -265)
	Kit.decor(Kit.column(parent, "Beiral", center, 21.5, 1.4, DARK_STONE, SLATE))
	pointedRoof(parent, center + Vector3.new(0, 1.4, 0), 21, 15, ROOF)
	local orb = Kit.decor(Kit.ball(parent, "EstrelaDoTopo", center + Vector3.new(0, 18, 0), 2.4, STAR, NEON))
	Kit.light(orb, STAR, 24, 1.2)
	stars(parent, -12, 12, terrace + 13.7, -277, -253, 40)
	for i = 1, 32 do
		local angle = i / 32 * math.pi * 2
		local spot = Vector3.new(math.cos(angle) * 6, terrace + 0.12, -261 + math.sin(angle) * 6)
		local mark = Kit.decor(Kit.block(parent, "Traco", Vector3.new(0.3, 0.1, 0.9), CFrame.new(spot) * CFrame.Angles(0, -angle, 0), GOLD, NEON))
		mark.CastShadow = false
	end
	local pivot = CFrame.new(0, terrace + 5.2, -265) * CFrame.Angles(math.rad(28), 0, 0)
	local function tube(name, radius, length, offset, tint, material)
		local part = Kit.decor(Kit.block(parent, name, Vector3.new(length, radius * 2, radius * 2), pivot, tint, material))
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(length, radius * 2, radius * 2)
		part.CFrame = pivot * CFrame.new(0, 0, offset) * CFrame.Angles(0, math.rad(90), 0)
		return part
	end
	tube("LunetaGrande", 1, 10, -1, GOLD, METAL)
	tube("Aro", 1.35, 1, -6, DARK_WOOD, METAL)
	tube("Ocular", 0.5, 2, 4.8, DARK_WOOD, METAL)
	local lens = tube("Lente", 1.1, 0.2, -6.6, STAR, GLASS)
	lens.Transparency = 0.3
	Kit.decor(Kit.column(parent, "Suporte", Vector3.new(0, terrace + 2.5, -265), 0.5, 2.4, DARK_WOOD, Enum.Material.Wood))
	Kit.lamp(parent, Vector3.new(0, terrace + 10, -257), Color3.fromRGB(190, 205, 255), 34, 1)
end

function TowersDecor.apply(parent, layout)
	random = Random.new(Config.World.Seed + 4)
	local levels = layout.Levels
	for _, spec in Towers.List do
		local color = Config.Outfit.TrimColors[spec.order]
		towerOutside(parent, spec, levels, color)
		commonRoom(parent, spec, levels, color)
		-- Ao pé da escada, no térreo
		lantern(parent, spec.side * 171, levels.Ground + 14, spec.zMin + 41, GLOW, 28)
		dormitory(parent, spec, levels.First, color)
		dormitory(parent, spec, levels.Second, color)
	end
	bridges(parent, levels)
	observatory(parent, layout)
end

return TowersDecor
