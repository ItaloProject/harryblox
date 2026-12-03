--// Planta das Torres das Ordens, das passarelas e do Observatório. Luau puro.
local Towers = {}

Towers.Size = 46 -- lado de cada torre das Ordens
Towers.Terrace = 102.6 -- piso do terraço do Observatório

-- order segue Shared/Orders: 1 Sol, 2 Maré, 3 Bosque, 4 Brasa.
-- side: -1 oeste, 1 leste. zMin: face norte da torre. door: z da porta
Towers.List = {
	{ order = 1, side = -1, zMin = -270, door = -235 },
	{ order = 2, side = 1, zMin = -270, door = -235 },
	{ order = 3, side = -1, zMin = 72, door = 95 },
	{ order = 4, side = 1, zMin = 72, door = 95 },
}

local function tower(ctx, spec)
	local add, addAll, wall, G = ctx.add, ctx.addAll, ctx.wall, ctx.G
	local levels = ctx.levels
	local GROUND, FIRST, SECOND, TOP, SLAB = levels.Ground, levels.First, levels.Second, levels.HallTop, levels.Slab
	local side, zMin = spec.side, spec.zMin
	local zMax = zMin + Towers.Size
	local z0, z1 = zMin + 2, zMax - 2

	-- Medidas ao longo de x contadas a partir do centro do castelo
	local function range(near, far)
		return math.min(side * near, side * far), math.max(side * near, side * far)
	end
	local function piece(name, style, near, far, minY, maxY, minZ, maxZ)
		local minX, maxX = range(near, far)
		return add(name, style, minX, maxX, minY, maxY, minZ, maxZ)
	end

	if zMin < -250 then -- as torres do norte passam do piso do castelo
		piece("Piso", "floor", 134, 180, -8, GROUND, zMin, -250)
	end

	-- Paredes, com porta no térreo e outra no 2º andar (para a passarela)
	local door = { ctx.door(spec.door, nil, "ask", "Torre da Ordem") }
	wall("ParedeTorre", "wall", "z", zMin, zMax, side * 135, 2, GROUND, SECOND, door)
	wall("ParedeTorre", "wall", "z", zMin, zMax, side * 135, 2, SECOND, TOP, door)
	wall("ParedeTorre", "wall", "z", zMin, zMax, side * 179, 2, GROUND, TOP)
	local minX, maxX = range(134, 180)
	for _, z in { zMin + 1, zMax - 1 } do
		wall("ParedeTorre", "wall", "x", minX, maxX, z, 2, GROUND, TOP)
	end
	piece("TetoTorre", "ceiling", 134, 180, TOP, TOP + SLAB, zMin, zMax)

	-- Escada em vai e volta junto à parede de fora
	local foot, head = zMin + 38, zMin + 8
	local function flight(near, far, from, to, fromY, toY, thickness)
		local crossMin, crossMax = range(near, far)
		local steps = G.stairs({
			axis = "z", crossMin = crossMin, crossMax = crossMax,
			from = from, to = to, fromY = fromY, toY = toY, thickness = thickness,
		})
		addAll("EscadaTorre", "stone", steps)
		return steps
	end
	local function banister(steps, near, far)
		for _, step in steps do
			piece("Corrimao", "rail", near, far, step.maxY, step.maxY + 3.5, step.minZ, step.maxZ)
		end
	end
	local lower = flight(171, 178, foot, head, GROUND, FIRST)
	local upper = flight(164, 171, head, foot, FIRST, SECOND, SLAB)
	banister(lower, 171, 171.6)
	banister(upper, 164, 164.6)
	banister(upper, 170.4, 171)

	-- Lajes com o vão de cada escada
	local function slab(level, holeNear, holeFar)
		piece("PisoTorre", "planks", 136, holeNear, level - SLAB, level, z0, z1)
		piece("PisoTorre", "planks", holeNear, holeFar, level - SLAB, level, z0, head)
		piece("PisoTorre", "planks", holeNear, holeFar, level - SLAB, level, foot, z1)
		if holeFar < 178 then
			piece("PisoTorre", "planks", holeFar, 178, level - SLAB, level, z0, z1)
		end
	end
	slab(FIRST, 171, 178)
	slab(SECOND, 164, 171)
	piece("GuardaCorpo", "rail", 171, 178, FIRST, FIRST + 3.5, foot, foot + 0.6)
	piece("GuardaCorpo", "rail", 163.4, 164, SECOND, SECOND + 3.5, head, foot)
	piece("GuardaCorpo", "rail", 171, 171.6, SECOND, SECOND + 3.5, head, foot)
	piece("GuardaCorpo", "rail", 164, 171, SECOND, SECOND + 3.5, head - 0.6, head)

	-- Salão comunal
	piece("Lareira", "stone", 144, 154, GROUND, GROUND + 9, z0, z0 + 3)
	-- Assentos na cor da Ordem; back = lado do encosto
	local function seat(name, near, far, minZ, maxZ, back)
		local part = piece(name, "cushion", near, far, GROUND, GROUND + 2, minZ, maxZ)
		part.back, part.tint = back, spec.order
	end
	local west, east = "minX", "maxX"
	seat("Sofa", 145, 153, z0 + 8, z0 + 11, "maxZ")
	seat("Poltrona", 137, 140, z0 + 6, z0 + 10, if side > 0 then west else east)
	seat("Poltrona", 158, 161, z0 + 6, z0 + 10, if side > 0 then east else west)
	piece("MesaComunal", "wood", 144, 158, GROUND, GROUND + 3, z0 + 18, z0 + 22)
	piece("Banco", "wood", 144, 158, GROUND, GROUND + 1.6, z0 + 15.5, z0 + 17)
	piece("Banco", "wood", 144, 158, GROUND, GROUND + 1.6, z0 + 23, z0 + 24.5)

	-- Dois andares de dormitórios
	for _, floor in { FIRST, SECOND } do
		for _, x in { 137, 147 } do
			piece("Cama", "wood", x, x + 6, floor, floor + 1.8, z0, z0 + 8)
		end
		for _, x in { 146, 155 } do
			piece("Cama", "wood", x, x + 6, floor, floor + 1.8, z0 + 17, z0 + 24)
		end
		piece("Bau", "shelf", 137, 140, floor, floor + 2.4, z0 + 11, z0 + 15)
	end
end

-- Passarelas cobertas do 2º andar das alas até as torres
local function bridges(ctx)
	local add = ctx.add
	local SECOND, SLAB = ctx.levels.Second, ctx.levels.Slab
	local ROOF = SECOND + 15

	for _, side in { -1, 1 } do
		local function piece(name, style, near, far, minY, maxY, minZ, maxZ)
			add(name, style, math.min(side * near, side * far), math.max(side * near, side * far), minY, maxY, minZ, maxZ)
		end
		local function deck(near, far, minZ, maxZ)
			piece("Passarela", "planks", near, far, SECOND - SLAB, SECOND, minZ, maxZ)
		end
		local function rail(near, far, minZ, maxZ)
			piece("GuardaCorpo", "rail", near, far, SECOND, SECOND + 3.5, minZ, maxZ)
		end
		local function cover(near, far, minZ, maxZ)
			piece("TetoPassarela", "ceiling", near, far, ROOF, ROOF + 1, minZ, maxZ)
		end

		-- Norte: do fim do corredor, para o norte e depois até a torre.
		-- A leste o primeiro trecho passa sobre o teto da Galeria dos Fundadores
		if side < 0 then
			deck(60, 74, -228, -132)
		else
			deck(60, 74, -228, -217)
		end
		deck(60, 134, -242, -228)
		rail(60, 60.6, -242, -132)
		rail(73.4, 74, -228, -132)
		rail(60.6, 134, -242, -241.4)
		rail(74, 134, -228.6, -228)
		cover(60, 74, -228, -132)
		cover(60, 134, -242, -228)

		-- Sul: sobre o pátio e depois até a torre
		deck(60, 74, -38, 88)
		deck(60, 134, 88, 102)
		rail(60, 60.6, -38, 102)
		rail(73.4, 74, -38, 88)
		rail(60.6, 134, 101.4, 102)
		rail(74, 134, 88, 88.6)
		cover(60, 74, -38, 88)
		cover(60, 134, 88, 102)

		-- Pilares que sustentam os trechos mais longos
		for _, spot in { { 67, -235 }, { 104, -235 }, { 67, 50 }, { 62, 100 }, { 104, 100 } } do
			piece("Pilar", "stone", spot[1] - 1.2, spot[1] + 1.2, ctx.levels.Ground, SECOND - SLAB, spot[2] - 1.2, spot[2] + 1.2)
		end
	end
end

local function observatory(ctx)
	local add, addAll, wall, G = ctx.add, ctx.addAll, ctx.wall, ctx.G
	local GROUND, SLAB = ctx.levels.Ground, ctx.levels.Slab
	local BASE = GROUND + 2 -- mesmo nível do estrado do Salão Principal
	local TOP = Towers.Terrace
	local WING_TOP = GROUND + 24

	add("Piso", "floor", -45, 45, -8, BASE, -280, -250)

	local function entry(center, width)
		return { center = center, width = width, height = ctx.levels.DoorHeight, sill = BASE - GROUND }
	end

	-- Torre
	for _, x in { -14, 14 } do
		wall("ParedeObservatorio", "wall", "z", -280, -250, x, 2, GROUND, TOP - SLAB, { entry(-255.5, 7) })
	end
	for _, z in { -279, -251 } do
		wall("ParedeObservatorio", "wall", "x", -13, 13, z, 2, GROUND, TOP - SLAB)
	end

	-- Escada em espiral quadrada em volta de um pilar: oeste, norte, leste, sul.
	-- Pilar estreito em x (8) e lances oeste/leste largos (9 studs), para a
	-- câmera não ficar apertada; norte/sul seguem com 7, para a corrida
	-- continuar com 12 e o degrau com 1,2 de profundidade
	add("PilarCentral", "innerWall", -4, 4, BASE, TOP - SLAB, -271, -259)
	local sides = {
		{ axis = "z", crossMin = -13, crossMax = -4, from = -259, to = -271 },
		{ axis = "x", crossMin = -278, crossMax = -271, from = -6, to = 6 },
		{ axis = "z", crossMin = 4, crossMax = 13, from = -271, to = -259 },
		{ axis = "x", crossMin = -259, crossMax = -252, from = 6, to = -6 },
	}
	-- Patamar no canto onde cada lance termina: noroeste, nordeste, sudeste, sudoeste
	local corners = { { -13, -6, -278, -271 }, { 6, 13, -278, -271 }, { 6, 13, -259, -252 }, { -13, -6, -259, -252 } }
	local flights = 10 -- termina no lance norte, como o vão do terraço
	for i = 1, flights do
		local index = (i - 1) % 4 + 1
		local spec = table.clone(sides[index])
		spec.fromY, spec.toY, spec.thickness = BASE + (i - 1) * 10, BASE + i * 10, SLAB
		addAll("EscadaObservatorio", "stone", G.stairs(spec))
		if i < flights then
			local corner = corners[index]
			add("Patamar", "stone", corner[1], corner[2], spec.toY - SLAB, spec.toY, corner[3], corner[4])
		end
	end

	-- Terraço, com o vão do último lance (lado norte)
	add("Terraco", "stone", -15, 15, TOP - SLAB, TOP, -271, -250)
	add("Terraco", "stone", -15, -6, TOP - SLAB, TOP, -280, -271)
	add("Terraco", "stone", 6, 15, TOP - SLAB, TOP, -280, -271)
	add("Terraco", "stone", -6, 6, TOP - SLAB, TOP, -280, -278)
	add("GuardaCorpo", "rail", -6, 6, TOP, TOP + 3.5, -271, -270.4)
	add("GuardaCorpo", "rail", -6.6, -6, TOP, TOP + 3.5, -278, -271)
	add("Parapeito", "stone", -15, 15, TOP, TOP + 3.5, -280, -279)
	add("Parapeito", "stone", -15, 15, TOP, TOP + 3.5, -251, -250)
	add("Parapeito", "stone", -15, -14, TOP, TOP + 3.5, -279, -251)
	add("Parapeito", "stone", 14, 15, TOP, TOP + 3.5, -279, -251)
	for _, x in { -14.5, 13 } do
		for _, z in { -279.5, -252 } do
			add("ColunaCupula", "marble", x, x + 1.5, TOP, TOP + 14, z, z + 1.5)
		end
	end
	add("BaseLuneta", "wood", -2, 2, TOP, TOP + 2.5, -267, -263)

	-- Salas de um lado e de outro: Astronomia e Mapas Celestes
	for _, side in { -1, 1 } do
		local minX, maxX = math.min(side * 15, side * 45), math.max(side * 15, side * 45)
		wall("ParedeObservatorio", "wall", "z", -280, -250, side * 44, 2, GROUND, WING_TOP)
		wall("ParedeObservatorio", "wall", "x", minX, maxX, -279, 2, GROUND, WING_TOP)
		add("TetoObservatorio", "ceiling", minX, maxX, WING_TOP, WING_TOP + SLAB, -280, -250)
	end
	add("MesaDeAstronomia", "desk", -40, -24, BASE, BASE + 3, -275, -269)
	add("Planetario", "marble", -22, -18, BASE, BASE + 3, -275, -271)
	add("MesaDosMapas", "desk", 22, 38, BASE, BASE + 3, -275, -265)
	add("Armario", "shelf", 39, 43, BASE, BASE + 9, -276, -262)
end

function Towers.build(ctx)
	for _, spec in Towers.List do
		tower(ctx, spec)
	end
	bridges(ctx)
	observatory(ctx)
end

return Towers
