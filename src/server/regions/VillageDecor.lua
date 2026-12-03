--// Enfeites da Vila do Candeeiro
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent.Parent:WaitForChild("castle"):WaitForChild("Props"))
local Village = require(script.Parent:WaitForChild("Village"))

local VillageDecor = {}

local box, sign, window = Props.box, Props.sign, Props.window

local NEON = Enum.Material.Neon
local PLANKS = Enum.Material.WoodPlanks
local WOOD = Enum.Material.Wood
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local FABRIC = Enum.Material.Fabric
local GLASS = Enum.Material.Glass

local DARK_WOOD, GLOW, GOLD = Props.DARK_WOOD, Props.GLOW, Props.GOLD
local IRON = Color3.fromRGB(45, 45, 52)
local PAPER = Color3.fromRGB(232, 224, 200)
local FIRE = Color3.fromRGB(255, 130, 40)
local ROOFS = {
	Color3.fromRGB(120, 62, 50),
	Color3.fromRGB(55, 70, 110),
	Color3.fromRGB(62, 88, 70),
	Color3.fromRGB(96, 70, 112),
}
local AWNINGS = {
	wands = Color3.fromRGB(88, 60, 140),
	books = Color3.fromRGB(50, 100, 90),
	potions = Color3.fromRGB(70, 115, 70),
	sweets = Color3.fromRGB(215, 95, 140),
	inn = Color3.fromRGB(150, 75, 40),
}

local random

local function pick(list)
	return list[random:NextInteger(1, #list)]
end

-- Bola de luz; só ganha PointLight quando recebe um alcance (celular)
local function lantern(parent, x, y, z, range, color)
	Kit.decor(Kit.ball(parent, "Lanterna", Vector3.new(x, y, z), 1.1, color or GLOW, NEON))
	if range then
		Kit.lamp(parent, Vector3.new(x, y - 1, z), color or GLOW, range, 1.2)
	end
end

local function ball(parent, name, x, y, z, diameter, color, material)
	return Kit.decor(Kit.ball(parent, name, Vector3.new(x, y, z), diameter, color, material))
end

-- Telhado de duas águas com a cumeeira no sentido leste-oeste
local function roof(parent, minX, maxX, minZ, maxZ, baseY, height, color)
	local half = (maxZ - minZ) / 2
	for _, side in { -1, 1 } do
		local size = Vector3.new(maxX - minX, height, half)
		local cframe = CFrame.new((minX + maxX) / 2, baseY + height / 2, (minZ + maxZ) / 2 + side * half / 2)
			* CFrame.Angles(0, if side < 0 then 0 else math.pi, 0)
		Kit.decor(Kit.wedge(parent, "Telhado", size, cframe, color, SLATE))
	end
	Props.roofTrim(parent, "x", minX, maxX, minZ, maxZ, baseY, height, DARK_WOOD, WOOD)
end

local function streetLamp(parent, x, z, range)
	Kit.decor(Kit.column(parent, "PosteDeRua", Vector3.new(x, 0, z), 0.3, 9, IRON, METAL))
	box(parent, "Remate", x - 0.8, x + 0.8, 10.2, 10.6, z - 0.8, z + 0.8, IRON, METAL)
	lantern(parent, x, 9.6, z, range)
end

-- Faixa na frente de uma loja: face = coordenada da parede, out = lado de fora
local function front(shop)
	local middleX, middleZ = (shop.minX + shop.maxX) / 2, (shop.minZ + shop.maxZ) / 2
	if shop.door == "east" then
		return "x", shop.maxX, 1, middleZ, Enum.NormalId.Right
	elseif shop.door == "west" then
		return "x", shop.minX, -1, middleZ, Enum.NormalId.Left
	end
	return "z", shop.minZ, -1, middleX, Enum.NormalId.Front
end

local function facade(parent, shop)
	local floor = Village.Floor
	local axis, face, out, middle, normal = front(shop)
	local function slab(name, from, to, minY, maxY, depthFrom, depthTo, color, material)
		local a, b = face + out * depthFrom, face + out * depthTo
		local low, high = math.min(a, b), math.max(a, b)
		if axis == "x" then
			return box(parent, name, low, high, minY, maxY, from, to, color, material)
		end
		return box(parent, name, from, to, minY, maxY, low, high, color, material)
	end

	-- Letreiro sobre a porta e toldo listrado
	local panel = slab("Letreiro", middle - 8, middle + 8, floor + 11.6, floor + 14, 0.05, 0.4, DARK_WOOD, PLANKS)
	Kit.sign(panel, normal, shop.title)
	local color = AWNINGS[shop.id]
	local half = if shop.id == "inn" then 8 else 6
	for i = 0, half * 2 - 1, 2 do
		slab("Toldo", middle - half + i, middle - half + i + 1, floor + 11, floor + 11.4, 0, 2.6, color, FABRIC)
		slab("Toldo", middle - half + i + 1, middle - half + i + 2, floor + 11, floor + 11.4, 0, 2.6, PAPER, FABRIC)
	end
	-- Vitrines iluminadas dos dois lados da porta
	for _, side in { -1, 1 } do
		local center = middle + side * (if shop.id == "inn" then 20 else 8.8)
		local a, b = face, face + out * 0.2
		if axis == "x" then
			window(parent, math.min(a, b), math.max(a, b), floor + 3.5, floor + 9, center - 2.2, center + 2.2, true)
		else
			window(parent, center - 4, center + 4, floor + 3.5, floor + 9, math.min(a, b), math.max(a, b), true)
		end
		slab("Peitoril", center - 2.8, center + 2.8, floor + 3, floor + 3.5, 0, 0.7, DARK_WOOD, PLANKS)
	end
	if axis == "x" then
		lantern(parent, face + out * 1.2, floor + 9.5, middle - 5.4)
	end
end

-- Janelas acesas numa parede de fora: axis = eixo em que a parede é fina,
-- face = coordenada dela, out = lado de fora, centers = posições ao longo dela
local function wallWindows(parent, axis, face, out, centers, minY, maxY)
	local a, b = face, face + out * 0.2
	local low, high = math.min(a, b), math.max(a, b)
	for _, center in centers do
		if axis == "x" then
			window(parent, low, high, minY, maxY, center - 1.6, center + 1.6, true)
		else
			window(parent, center - 1.6, center + 1.6, minY, maxY, low, high, true)
		end
	end
end

-- Janelas nas paredes sem porta, para nenhuma loja mostrar um muro liso
local function shopWindows(parent, shop)
	local floor = Village.Floor
	local middleX, middleZ = (shop.minX + shop.maxX) / 2, (shop.minZ + shop.maxZ) / 2
	local rows = { { floor + 4, floor + 9 } }
	if shop.height >= 18 then
		table.insert(rows, { floor + 11.5, floor + 15.5 })
	end
	for _, row in rows do
		if shop.door == "north" then
			wallWindows(parent, "z", shop.maxZ, 1, { middleX - 22, middleX - 8, middleX + 8, middleX + 22 }, row[1], row[2])
			wallWindows(parent, "x", shop.minX, -1, { middleZ - 8, middleZ + 8 }, row[1], row[2])
			wallWindows(parent, "x", shop.maxX, 1, { middleZ - 8, middleZ + 8 }, row[1], row[2])
		else
			local back, out = shop.minX, -1
			if shop.door == "west" then
				back, out = shop.maxX, 1
			end
			if not shop.back then -- a parede dos fundos virou parede do depósito
				wallWindows(parent, "x", back, out, { middleZ - 6, middleZ + 6 }, row[1], row[2])
			end
			wallWindows(parent, "z", shop.minZ, -1, { middleX - 7, middleX + 7 }, row[1], row[2])
			wallWindows(parent, "z", shop.maxZ, 1, { middleX - 7, middleX + 7 }, row[1], row[2])
		end
	end
end

local function shell(parent, shop, index)
	local floor = Village.Floor
	local top = floor + shop.height + 1
	roof(parent, shop.minX - 1.5, shop.maxX + 1.5, shop.minZ - 1.5, shop.maxZ + 1.5, top, 9, ROOFS[(index % #ROOFS) + 1])
	for _, x in { shop.minX - 0.2, shop.maxX - 0.6 } do
		for _, z in { shop.minZ - 0.2, shop.maxZ - 0.6 } do
			box(parent, "Esteio", x, x + 0.8, 0, top, z, z + 0.8, DARK_WOOD, WOOD)
		end
	end
	box(parent, "Chamine", shop.maxX - 6, shop.maxX - 3, top + 3, top + 12, shop.maxZ - 6, shop.maxZ - 3, Color3.fromRGB(120, 80, 70), Enum.Material.Brick)
end

local function wandShop(parent, floor)
	for _, y in { 2.6, 5.2, 7.8 } do
		box(parent, "Tabua", -46, -45.2, floor + y - 0.25, floor + y, 401.5, 421, DARK_WOOD, PLANKS)
		for z = 403, 419, 1.7 do
			box(parent, "CaixaDeVarinha", -46, -45.3, floor + y, floor + y + 0.55, z, z + 1.2, Color3.fromHSV(random:NextNumber(), 0.5, 0.65), FABRIC)
		end
		for x = -44, -32, 1.8 do
			box(parent, "CaixaDeVarinha", x, x + 1.2, floor + y, floor + y + 0.55, 401.5, 402.2, Color3.fromHSV(random:NextNumber(), 0.5, 0.65), FABRIC)
		end
	end
	for i = 0, 2 do
		local z = 406 + i * 4
		box(parent, "Estojo", -39.8, -38.2, floor + 3.5, floor + 3.7, z, z + 2.4, Color3.fromRGB(70, 30, 90), FABRIC)
		box(parent, "Varinha", -39.1, -38.9, floor + 3.7, floor + 3.9, z + 0.2, z + 2.2, DARK_WOOD, WOOD)
		ball(parent, "Ponta", -39, floor + 3.8, z + 2.3, 0.3, Color3.fromHSV(i / 3, 0.6, 1), NEON)
	end
	lantern(parent, -33, floor + 12, 411, 26, Color3.fromRGB(190, 150, 255))
end

local function bookRow(parent, minX, maxX, face, out, floor, y)
	local x = minX + 0.3
	while x < maxX - 1 do
		local width = random:NextNumber(0.4, 0.9)
		local a, b = face, face + out * 0.25
		box(parent, "Livro", x, x + width, floor + y, floor + y + random:NextNumber(1.4, 2), math.min(a, b), math.max(a, b), pick(Props.BOOK_COLORS))
		x += width + 0.15
	end
end

local function bookShop(parent, floor)
	for _, y in { 0.8, 3.6, 6.4 } do
		bookRow(parent, 28, 48.5, 401.5, 1, floor, y)
		bookRow(parent, 28, 48.5, 420.5, -1, floor, y)
	end
	for _, y in { 0.8, 3.4, 5.6 } do
		for _, shelf in { { 405, -1 }, { 407, 1 }, { 415, -1 }, { 417, 1 } } do
			bookRow(parent, 34, 44, shelf[1], shelf[2], floor, y)
		end
	end
	for i = 0, 3 do
		box(parent, "Pilha", 45.5, 47.5, floor + i * 0.45, floor + i * 0.45 + 0.4, 409.5 + i * 0.15, 411.7, pick(Props.BOOK_COLORS))
	end
	lantern(parent, 31, floor + 12, 411, 26)
end

local function apothecary(parent, floor)
	for _, y in { 2.6, 5.4, 8.2 } do
		box(parent, "Tabua", -46, -45.2, floor + y - 0.25, floor + y, 499, 519, DARK_WOOD, PLANKS)
		for z = 500, 518, 1.9 do
			local jar = Kit.decor(Kit.column(parent, "Pote", Vector3.new(-45.6, floor + y, z), 0.45, random:NextNumber(0.8, 1.5), Color3.fromHSV(random:NextNumber(), 0.55, 0.85), GLASS))
			jar.Transparency = 0.2
		end
	end
	for z = 503.5, 515, 2.8 do
		ball(parent, "Frasco", -39, floor + 4.1, z, 1, Color3.fromHSV(random:NextNumber(0.25, 0.8), 0.65, 1), NEON)
	end
	for z = 500, 518, 3 do
		box(parent, "Fio", -34.1, -33.9, floor + 12, floor + 14, z - 0.06, z + 0.06, PAPER, FABRIC)
		ball(parent, "Erva", -34, floor + 11.4, z, random:NextNumber(1, 1.5), Color3.fromHSV(random:NextNumber(0.18, 0.4), 0.55, 0.55), Enum.Material.Grass)
	end
	lantern(parent, -30, floor + 11, 511, 24, Color3.fromRGB(160, 240, 170))
end

local function sweetShop(parent, floor)
	for z = 501, 508, 1.6 do
		for _, x in { 44.8, 46.2 } do
			ball(parent, "Doce", x, floor + 4, z, 0.9, Color3.fromHSV(random:NextNumber(), 0.55, 1), Enum.Material.SmoothPlastic)
		end
	end
	for _, z in { 500, 518 } do
		Kit.decor(Kit.column(parent, "Bolo", Vector3.new(27.5, floor + 2.8, z), 0.9, 0.8, Color3.fromRGB(240, 200, 170)))
		ball(parent, "Cereja", 27.5, floor + 3.9, z, 0.5, Color3.fromRGB(190, 40, 60), Enum.Material.SmoothPlastic)
	end
	for x = 24, 46, 5.5 do
		box(parent, "Bandeirola", x, x + 1.4, floor + 12.4, floor + 13.6, 508.9, 509.1, Color3.fromHSV(random:NextNumber(), 0.5, 1), FABRIC)
	end
	box(parent, "Cordao", 22, 48, floor + 13.6, floor + 13.7, 508.95, 509.05, PAPER, FABRIC)
	lantern(parent, 36, floor + 11, 505, 26, Color3.fromRGB(255, 200, 215))
end

local function inn(parent, floor)
	for _, x in { -24, 18 } do
		for _, z in { 552, 566 } do
			Props.candle(parent, Vector3.new(x + 3, floor + 3, z + 2), 0.45)
			for _, dx in { 1, 5 } do
				Kit.decor(Kit.column(parent, "Caneca", Vector3.new(x + dx, floor + 3, z + 1.2), 0.35, 0.8, Color3.fromRGB(150, 110, 70), WOOD))
			end
			for _, dz in { -1.8, 5 } do
				box(parent, "Banco", x, x + 6, floor + 1.2, floor + 1.7, z + dz, z + dz + 0.8, DARK_WOOD, PLANKS)
			end
		end
	end
	for x = -10, 10, 4 do
		Kit.decor(Kit.column(parent, "Barril", Vector3.new(x, floor, 576.8), 1.5, 3.6, Color3.fromRGB(110, 76, 46), PLANKS))
	end
	for x = -8, 8, 3.2 do
		ball(parent, "Garrafa", x, floor + 4.4, 573.2, 0.8, Color3.fromHSV(random:NextNumber(), 0.55, 0.7), GLASS)
	end
	-- Fogo na lareira, virado para o salão
	for _ = 1, 22 do
		ball(parent, "Chama", 29.2, floor + random:NextNumber(0.5, 3), random:NextNumber(558.5, 565.5), random:NextNumber(0.5, 1.4), Color3.fromHSV(random:NextNumber(0.03, 0.12), 0.85, 1), NEON)
	end
	Kit.lamp(parent, Vector3.new(26, floor + 4, 562), FIRE, 30, 1.6)
	box(parent, "Consolo", 28.6, 32.5, floor + 8, floor + 8.6, 555.4, 568.6, DARK_WOOD, PLANKS)
	box(parent, "Tapete", -6, 6, floor, floor + 0.06, 547, 570, Color3.fromRGB(120, 45, 55), FABRIC)
	lantern(parent, -14, floor + 13, 560, 34)
	lantern(parent, 12, floor + 13, 560)
end

local function houses(parent)
	for index, house in Village.Houses do
		local minX, maxX, minZ, maxZ = house[1], house[2], house[3], house[4]
		local middleX, middleZ = (minX + maxX) / 2, (minZ + maxZ) / 2
		roof(parent, minX - 1.5, maxX + 1.5, minZ - 1.5, maxZ + 1.5, 14, 8 + index % 3, ROOFS[((index * 3) % #ROOFS) + 1])
		box(parent, "Chamine", minX + 3, minX + 5.5, 16, 25, middleZ - 1.2, middleZ + 1.2, Color3.fromRGB(120, 80, 70), Enum.Material.Brick)

		-- Porta virada para a rua principal e janelas acesas em volta
		local face = if middleX < 0 then maxX else minX
		local out = if middleX < 0 then 1 else -1
		local a, b = face, face + out * 0.2
		box(parent, "Porta", math.min(a, b), math.max(a, b), 0, 7.5, middleZ - 2, middleZ + 2, DARK_WOOD, PLANKS)
		ball(parent, "Macaneta", face + out * 0.4, 3.6, middleZ + 1.2, 0.4, GOLD, METAL)
		for _, z in { middleZ - 7, middleZ + 7 } do
			window(parent, math.min(a, b), math.max(a, b), 3.5, 7.5, z - 1.6, z + 1.6, true)
			window(parent, math.min(a, b), math.max(a, b), 9.4, 12.2, z - 1.6, z + 1.6, true)
		end
		local back = if middleX < 0 then minX else maxX
		wallWindows(parent, "x", back, -out, { middleZ - 6, middleZ + 6 }, 5, 9)
		for _, side in { { minZ, -1 }, { maxZ, 1 } } do
			local c, d = side[1], side[1] + side[2] * 0.2
			for _, x in { middleX - 6, middleX + 6 } do
				window(parent, x - 1.6, x + 1.6, 5, 9, math.min(c, d), math.max(c, d), true)
			end
		end
		box(parent, "Viga", minX - 0.25, maxX + 0.25, 8.2, 8.8, minZ - 0.25, maxZ + 0.25, DARK_WOOD, WOOD)
		for _, x in { minX - 0.3, maxX - 0.4 } do
			for _, z in { minZ - 0.3, maxZ - 0.4 } do
				box(parent, "Esteio", x, x + 0.7, 0, 14, z, z + 0.7, DARK_WOOD, WOOD)
			end
		end
	end
end

local function streets(parent)
	-- Portal de entrada
	local panel = box(parent, "PlacaDaVila", -11, 11, 12, 15.6, 387.8, 388.2, DARK_WOOD, PLANKS)
	Kit.sign(panel, Enum.NormalId.Front, "Vila do Candeeiro")
	Kit.sign(panel, Enum.NormalId.Back, "Vila do Candeeiro")
	lantern(parent, -12, 17, 388, 30)
	lantern(parent, 12, 17, 388)

	for _, spot in {
		{ -9, 404 }, { 9, 432, 30 }, { -9, 446 }, { 9, 494 }, { -9, 530, 30 }, { 9, 536 },
		{ -56, 463, 30 }, { 56, 477, 30 }, { -100, 477 }, { 100, 463 },
	} do
		streetLamp(parent, spot[1], spot[2], spot[3])
	end

	-- O grande candeeiro da praça
	box(parent, "Base", -3, 3, 0.3, 1.6, 467, 473, Color3.fromRGB(140, 132, 122), SLATE)
	local glass = box(parent, "Vidro", -2.2, 2.2, 16, 20, 467.8, 472.2, GLOW, NEON)
	Kit.light(glass, GLOW, 56, 1.4)
	box(parent, "Chapeu", -3, 3, 20, 20.8, 467, 473, IRON, METAL)
	ball(parent, "Remate", 0, 21.6, 470, 1.4, GOLD, METAL)
	for _, z in { 456, 484 } do
		for _, x in { -18, 14 } do
			box(parent, "Banco", x, x + 4, 1.4, 1.9, z - 0.8, z + 0.8, DARK_WOOD, PLANKS)
			for _, dx in { 0.3, 3.3 } do
				box(parent, "Pe", x + dx, x + dx + 0.4, 0.3, 1.4, z - 0.6, z + 0.6, IRON, METAL)
			end
		end
	end
	for _, x in { -22, 22 } do
		for _, z in { 453, 487 } do
			Kit.decor(Kit.column(parent, "Vaso", Vector3.new(x, 0.3, z), 1.4, 1.6, Color3.fromRGB(150, 90, 65), SLATE))
			for _ = 1, 5 do
				ball(parent, "Flor", x + random:NextNumber(-0.8, 0.8), random:NextNumber(2.2, 3), z + random:NextNumber(-0.8, 0.8), random:NextNumber(0.5, 0.9), Color3.fromHSV(random:NextNumber(0.75, 1), 0.55, 0.95), Enum.Material.Grass)
			end
		end
	end
end

function VillageDecor.apply(parent)
	random = Random.new(41)
	local floor = Village.Floor
	streets(parent)
	for index, shop in Village.Shops do
		shell(parent, shop, index)
		facade(parent, shop)
		shopWindows(parent, shop)
	end
	wandShop(parent, floor)
	bookShop(parent, floor)
	apothecary(parent, floor)
	sweetShop(parent, floor)
	inn(parent, floor)
	houses(parent)
end

return VillageDecor
