--// Vila do Candeeiro: rua principal, praça, quatro lojas, estalagem e casas.
--// Luau puro; os enfeites usam as mesmas listas.
local Village = {}

Village.Floor = 0.6 -- topo do piso das construções
Village.Wall = 1.5 -- espessura das paredes
Village.Zone = { minX = -150, maxX = 150, minZ = 346, maxZ = 610 }

-- door = lado da porta: "east", "west" ou "north"
Village.Shops = {
	{ id = "wands", title = "Ateliê de Varinhas", minX = -50, maxX = -20, minZ = 398, maxZ = 424, door = "east", height = 14 },
	{ id = "books", title = "Livraria Pergaminho", minX = 20, maxX = 50, minZ = 398, maxZ = 424, door = "west", height = 14 },
	{ id = "potions", title = "Boticário da Lua", minX = -50, maxX = -20, minZ = 496, maxZ = 522, door = "east", height = 14 },
	{ id = "sweets", title = "Doces do Candeeiro", minX = 20, maxX = 50, minZ = 496, maxZ = 522, door = "west", height = 14, back = { side = "east", center = 515, width = 7 } },
	{ id = "inn", title = "Estalagem do Candeeiro", minX = -34, maxX = 34, minZ = 544, maxZ = 580, door = "north", height = 18 },
}

-- Casas fechadas: { minX, maxX, minZ, maxZ }
Village.Houses = {
	{ -96, -70, 396, 420 }, { 70, 96, 396, 420 },
	{ -96, -70, 432, 456 }, { 70, 96, 432, 456 },
	{ -128, -104, 434, 456 }, { 104, 128, 434, 456 },
	{ -96, -70, 484, 508 }, { 70, 96, 484, 508 },
	{ -128, -104, 484, 506 }, { 104, 128, 484, 506 },
	{ -90, -62, 530, 556 }, { 62, 90, 530, 556 },
}

local function building(ctx, shop)
	local add, wall = ctx.add, ctx.wall
	local floor, t = Village.Floor, Village.Wall
	local top = floor + shop.height

	add("PisoLoja", "planks", shop.minX, shop.maxX, -1, floor, shop.minZ, shop.maxZ)
	add("Forro", "timber", shop.minX, shop.maxX, top, top + 1, shop.minZ, shop.maxZ)

	local middleX, middleZ = (shop.minX + shop.maxX) / 2, (shop.minZ + shop.maxZ) / 2
	local function side(name, axis, from, to, at, doorAt)
		local openings = nil
		if shop.door == name then
			openings = { { center = doorAt, width = if name == "north" then 10 else 8, height = 11, leaf = "ask", title = "Loja" } }
		end
		if shop.back and shop.back.side == name then -- porta para o depósito
			openings = { { center = shop.back.center, width = shop.back.width, height = 11, leaf = "auto" } }
		end
		wall("ParedeLoja", "plaster", axis, from, to, at, t, floor, top, openings)
	end
	side("north", "x", shop.minX, shop.maxX, shop.minZ + t / 2, middleX)
	side("south", "x", shop.minX, shop.maxX, shop.maxZ - t / 2, middleX)
	side("west", "z", shop.minZ + t, shop.maxZ - t, shop.minX + t / 2, middleZ)
	side("east", "z", shop.minZ + t, shop.maxZ - t, shop.maxX - t / 2, middleZ)
end

local function furniture(ctx)
	local floor = Village.Floor
	local function piece(name, style, minX, maxX, height, minZ, maxZ)
		ctx.add(name, style, minX, maxX, floor, floor + height, minZ, maxZ)
	end

	-- Ateliê: balcão e prateleiras de caixinhas
	piece("Balcao", "desk", -40, -38, 3.5, 404, 418)
	piece("Prateleira", "shelf", -48.5, -46, 10, 400, 422)
	piece("Prateleira", "shelf", -46, -30, 10, 399.5, 401.5)

	-- Livraria: estantes nas paredes e duas no meio
	piece("Estante", "shelf", 28, 48.5, 10, 399.5, 401.5)
	piece("Estante", "shelf", 28, 48.5, 10, 420.5, 422.5)
	piece("Estante", "shelf", 34, 44, 8, 405, 407)
	piece("Estante", "shelf", 34, 44, 8, 415, 417)

	-- Boticário
	piece("Balcao", "desk", -40, -38, 3.5, 502, 516)
	piece("Prateleira", "shelf", -48.5, -46, 10, 498, 520)

	-- Doceria: vitrine comprida e mesinhas
	piece("Vitrine", "desk", 44, 47, 3.5, 500, 509)
	piece("Mesinha", "wood", 26, 29, 2.8, 498.5, 501.5)
	piece("Mesinha", "wood", 26, 29, 2.8, 516.5, 519.5)

	-- Estalagem: mesas, balcão ao fundo e lareira
	for _, x in { -24, 18 } do
		for _, z in { 552, 566 } do
			piece("MesaDaEstalagem", "wood", x, x + 6, 3, z, z + 4)
		end
	end
	piece("Balcao", "desk", -12, 12, 3.8, 572, 574.5)
	piece("Lareira", "oldStone", 29.5, 32.5, 8, 556, 568)
end

function Village.build(ctx)
	local add = ctx.add
	ctx.safe(Village.Zone)
	ctx.clear(Village.Zone)

	ctx.path({ 0, 384 }, { 0, 538 })
	ctx.path({ -124, 470 }, { 124, 470 })

	-- Portal de entrada e praça com o grande candeeiro
	for _, side in { -13, 11 } do
		add("Poste", "timber", side, side + 2, -1, 16, 387, 389)
	end
	add("Praca", "paving", -26, 26, -1, 0.3, 450, 490)
	add("Candeeiro", "timber", -1.5, 1.5, 0.3, 16, 468.5, 471.5)

	for _, shop in Village.Shops do
		building(ctx, shop)
	end
	furniture(ctx)

	for _, house in Village.Houses do
		add("Casa", "plaster", house[1], house[2], -1, 14, house[3], house[4])
	end

	table.insert(ctx.plan.anchors.cauldrons, { -30, Village.Floor, 501 })
end

return Village
