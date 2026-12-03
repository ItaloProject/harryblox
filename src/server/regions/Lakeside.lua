--// Lago Espelhado: maior, com píer, ancoradouro e casa de barcos. Luau puro.
local Lakeside = {}

Lakeside.Center = { x = 430, z = 160 }
Lakeside.Radius = 140
Lakeside.Deck = 1 -- topo dos tablados
Lakeside.Pier = { minX = 266, maxX = 346, minZ = 155, maxZ = 165 }
Lakeside.Boathouse = { minX = 262, maxX = 286, minZ = 98, maxZ = 122 }
-- Onde ficam os barcos amarrados: { x, z, giro em graus }
-- Altura do casco dos barcos: logo acima da água, que termina em 0
Lakeside.BoatHeight = 0.15
Lakeside.Boats = { { 318, 146, 8 }, { 300, 180, -14 }, { 344, 172, 96 }, { 330, 210, 4 }, { 312, 126, -40 } }

function Lakeside.build(ctx)
	local add, wall = ctx.add, ctx.wall
	local center, radius, deck = Lakeside.Center, Lakeside.Radius, Lakeside.Deck

	ctx.op({ kind = "paint", material = "Sand", x = center.x, z = center.z, radius = radius + 10 })
	ctx.op({ kind = "cylinder", material = "Air", x = center.x, y = -8, z = center.z, height = 16, radius = radius })
	-- Água perto da borda, para quem cai conseguir sair
	ctx.op({ kind = "cylinder", material = "Water", x = center.x, y = -9, z = center.z, height = 14, radius = radius })
	ctx.hole({ minX = center.x - radius + 2, maxX = center.x + radius - 2, minZ = center.z - radius + 2, maxZ = center.z + radius - 2 })
	ctx.clear({ minX = 244, maxX = center.x + radius + 14, minZ = 10, maxZ = center.z + radius + 14 })

	local function planks(name, minX, maxX, minZ, maxZ)
		add(name, "planks", minX, maxX, -1, deck, minZ, maxZ)
	end
	local pier = Lakeside.Pier
	planks("Pier", pier.minX, pier.maxX, pier.minZ, pier.maxZ)
	planks("Ancoradouro", 266, 306, 122, pier.minZ)
	planks("Passarela", 266, 274, pier.maxZ, 196)
	planks("SegundoPier", 266, 340, 196, 204)

	-- Casa de barcos, com a porta para o ancoradouro
	local house = Lakeside.Boathouse
	local top = deck + 12
	planks("PisoDaCasaDeBarcos", house.minX, house.maxX, house.minZ, house.maxZ)
	add("ForroDaCasaDeBarcos", "timber", house.minX, house.maxX, top, top + 1, house.minZ, house.maxZ)
	local middle = (house.minX + house.maxX) / 2
	wall("ParedeDaCasaDeBarcos", "timber", "x", house.minX, house.maxX, house.minZ + 0.75, 1.5, deck, top)
	wall("ParedeDaCasaDeBarcos", "timber", "x", house.minX, house.maxX, house.maxZ - 0.75, 1.5, deck, top, {
		{ center = middle, width = 10, height = 10 },
	})
	wall("ParedeDaCasaDeBarcos", "timber", "z", house.minZ + 1.5, house.maxZ - 1.5, house.minX + 0.75, 1.5, deck, top)
	wall("ParedeDaCasaDeBarcos", "timber", "z", house.minZ + 1.5, house.maxZ - 1.5, house.maxX - 0.75, 1.5, deck, top)
	add("Cavalete", "wood", house.minX + 2, house.minX + 7, deck, deck + 2.5, house.minZ + 3, house.maxZ - 3)

	ctx.plan.anchors.books.glacioBook = { 340, deck, 160 }
	table.insert(ctx.plan.anchors.cauldrons, { 258, 0, 184 })
end

return Lakeside
