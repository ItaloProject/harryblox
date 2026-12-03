--// Estufas e hortas, a sudoeste do castelo. Luau puro.
local Gardens = {}

Gardens.Floor = 0.6
Gardens.Zone = { minX = -340, maxX = -180, minZ = 200, maxZ = 278 }
Gardens.Greenhouses = {
	{ minX = -312, maxX = -272, minZ = 224, maxZ = 262 },
	{ minX = -256, maxX = -216, minZ = 224, maxZ = 262 },
}
-- Canteiros da horta, ao ar livre: { minX, maxX, minZ, maxZ }
Gardens.Plots = {
	{ -208, -188, 228, 234 },
	{ -208, -188, 240, 246 },
	{ -208, -188, 252, 258 },
}

local function greenhouse(ctx, house)
	local add, wall = ctx.add, ctx.wall
	local floor = Gardens.Floor
	local base, top = floor + 3, floor + 14
	local middle = (house.minX + house.maxX) / 2

	add("PisoDaEstufa", "paving", house.minX, house.maxX, -1, floor, house.minZ, house.maxZ)
	add("TetoDeVidro", "glass", house.minX, house.maxX, top, top + 0.5, house.minZ, house.maxZ)

	-- Mureta de pedra embaixo, vidro em cima; a porta, ao norte, atravessa as duas
	local function side(axis, from, to, at, hasDoor)
		local low, high = nil, nil
		if hasDoor then
			low = { { center = middle, width = 10, height = 3 } }
			high = { { center = middle, width = 10, height = 8 } }
		end
		wall("MuretaDaEstufa", "oldStone", axis, from, to, at, 1, floor, base, low)
		wall("VidroDaEstufa", "glass", axis, from, to, at, 1, base, top, high)
	end
	side("x", house.minX, house.maxX, house.minZ + 0.5, true)
	side("x", house.minX, house.maxX, house.maxZ - 0.5, false)
	side("z", house.minZ + 1, house.maxZ - 1, house.minX + 0.5, false)
	side("z", house.minZ + 1, house.maxZ - 1, house.maxX - 0.5, false)

	-- Dois canteiros altos, com o corredor no meio
	for _, x in { house.minX + 4, house.maxX - 10 } do
		add("Canteiro", "soil", x, x + 6, floor, floor + 2, house.minZ + 8, house.maxZ - 6)
	end
end

function Gardens.build(ctx)
	ctx.safe(Gardens.Zone)
	ctx.clear({ minX = -345, maxX = -180, minZ = 190, maxZ = 278 })

	ctx.path({ -160, 205 }, { -204, 214 }, { -294, 214 })
	for _, house in Gardens.Greenhouses do
		local middle = (house.minX + house.maxX) / 2
		ctx.path({ middle, 214 }, { middle, house.minZ - 2 })
		greenhouse(ctx, house)
	end
	for _, plot in Gardens.Plots do
		ctx.add("Horta", "soil", plot[1], plot[2], -1, 1.4, plot[3], plot[4])
	end

	ctx.plan.anchors.teachers.sarca = { x = -287, y = Gardens.Floor, z = 252, lookX = -292, lookZ = 238 }
end

return Gardens
