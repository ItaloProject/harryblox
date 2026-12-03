--// Bosque Sussurrante: arco antigo, círculo de runas, torre caída e poço. Luau puro.
local Woods = {}

Woods.Clearing = { x = -420, z = 80 } -- círculo de runas
Woods.Tower = { minX = -502, maxX = -474, minZ = 4, maxZ = 32 }
Woods.Well = { x = -452, z = 99 }

function Woods.build(ctx)
	local add, wall = ctx.add, ctx.wall
	local tower = Woods.Tower
	local floor = 0.6

	ctx.plan.clearing = Woods.Clearing
	ctx.plan.anchors.books.repeloBook = { Woods.Clearing.x, 0.1, Woods.Clearing.z }
	table.insert(ctx.plan.anchors.cauldrons, { -406, 0, 94 })
	ctx.clear({ minX = tower.minX - 6, maxX = tower.maxX + 6, minZ = tower.minZ - 6, maxZ = tower.maxZ + 6 })

	ctx.path({ -420, 80 }, { -448, 60 }, { -462, 18 }, { -472, 18 })

	-- Arco por onde o caminho entra nas ruínas
	add("ArcoAntigo", "oldStone", -378, -375, -1, 13, 91, 94)
	add("ArcoAntigo", "oldStone", -385, -382, -1, 13, 106, 109)

	-- Torre caída: paredes de alturas diferentes, com a entrada a leste
	add("PisoDaTorre", "oldStone", tower.minX, tower.maxX, -1, floor, tower.minZ, tower.maxZ)
	wall("TorreCaida", "oldStone", "x", tower.minX, tower.maxX, tower.minZ + 1, 2, floor, 19)
	wall("TorreCaida", "oldStone", "x", tower.minX, tower.maxX, tower.maxZ - 1, 2, floor, 10)
	wall("TorreCaida", "oldStone", "z", tower.minZ + 2, tower.maxZ - 2, tower.minX + 1, 2, floor, 25)
	wall("TorreCaida", "oldStone", "z", tower.minZ + 2, tower.maxZ - 2, tower.maxX - 1, 2, floor, 15, {
		{ center = 18, width = 10, height = 12 },
	})
	add("Entulho", "oldStone", -498, -493, floor, floor + 3, 7, 11)
	add("Entulho", "oldStone", -497, -494, floor, floor + 2, 25, 29)

	local well = Woods.Well
	add("PocoDosSussurros", "oldStone", well.x - 3, well.x + 3, -1, 3, well.z - 3, well.z + 3)
end

return Woods
