--// Planta em volta das alas: claustro, cozinhas, Galeria dos Fundadores, sala
--// dos professores, quartos, enfermaria e salão de duelos. Luau puro.
local Grounds = {}

function Grounds.build(ctx)
	local add, addAll, wall, door = ctx.add, ctx.addAll, ctx.wall, ctx.door
	local levels, doors = ctx.levels, ctx.doors
	local GROUND, FIRST, SECOND, SLAB = levels.Ground, levels.First, levels.Second, levels.Slab
	local CLASS_TOP, UPPER_TOP = FIRST - SLAB, SECOND - SLAB

	-- Claustro: jardim aberto cercado por um passeio coberto -----------------
	local WALK_TOP = GROUND + 18
	wall("ParedeClaustro", "wall", "x", -142, -57, -216, 2, GROUND, WALK_TOP, { door(doors.cloisterYard, nil, "auto") })
	wall("ParedeClaustro", "wall", "z", -215, -132, -141, 2, GROUND, WALK_TOP)
	for _, strip in {
		{ -140, -57, -215, -201 }, { -140, -57, -146, -132 }, { -140, -126, -201, -146 }, { -71, -57, -201, -146 },
	} do
		add("Passeio", "ceiling", strip[1], strip[2], WALK_TOP - SLAB, WALK_TOP, strip[3], strip[4])
	end
	local function column(x, z)
		add("Coluna", "marble", x - 0.8, x + 0.8, GROUND, WALK_TOP - SLAB, z - 0.8, z + 0.8)
	end
	for i = 0, 5 do
		column(-126, -201 + i * 11)
		column(-71, -201 + i * 11)
	end
	for i = 1, 4 do
		column(-126 + i * 11, -201)
		column(-126 + i * 11, -146)
	end
	for _, x in { -121, -93 } do
		for _, z in { -196, -167 } do
			add("Canteiro", "soil", x, x + 17, GROUND, GROUND + 0.8, z, z + 16)
		end
	end
	add("Poco", "stone", -102, -95, GROUND, GROUND + 2.4, -177, -170)

	-- Cozinhas e despensa, com a Galeria dos Fundadores em cima --------------
	local north = { door(doors.north) }
	wall("ParedeCozinha", "wall", "x", 57, 142, -216, 2, GROUND, CLASS_TOP, { door(doors.pantryYard, nil, "auto") })
	wall("ParedeCozinha", "wall", "z", -215, -132, 141, 2, GROUND, CLASS_TOP)
	wall("ParedeCozinha", "innerWall", "z", -215, -132, 112.5, 1, GROUND, CLASS_TOP, { door(-145, nil, "auto") })
	add("PisoFundadores", "planks", 57, 142, CLASS_TOP, FIRST, -217, -132)
	wall("ParedeFundadores", "wall", "x", 57, 142, -216, 2, FIRST, UPPER_TOP)
	wall("ParedeFundadores", "wall", "z", -215, -132, 141, 2, FIRST, UPPER_TOP)
	add("TetoFundadores", "ceiling", 57, 142, UPPER_TOP, SECOND, -217, -132)

	add("Lareira", "stone", 70, 100, GROUND, GROUND + 9, -215, -209)
	for _, z in { -192, -172 } do
		add("Bancada", "wood", 74, 102, GROUND, GROUND + 3.4, z, z + 5)
	end
	add("Prateleira", "shelf", 116, 138, GROUND, GROUND + 10, -215, -212)
	add("Prateleira", "shelf", 137, 140, GROUND, GROUND + 10, -205, -162)
	for _, z in { -158, -152, -146 } do
		add("Barril", "wood", 134, 138, GROUND, GROUND + 4, z - 2, z + 2)
	end

	for _, x in { 72, 90, 108, 126 } do
		add("Pedestal", "marble", x - 3, x + 3, FIRST, FIRST + 3, -213, -207)
	end
	add("Banco", "wood", 84, 114, FIRST, FIRST + 1.6, -190, -188)
	-- Maquete da academia no centro, com bancos e relicários em volta
	add("MesaDaMaquete", "marble", 89, 109, FIRST, FIRST + 3, -178, -162)
	add("Banco", "wood", 92, 106, FIRST, FIRST + 1.6, -154, -152)
	for _, x in { 68, 128 } do
		for _, z in { -164, -184 } do
			add("Relicario", "wood", x - 2.5, x + 2.5, FIRST, FIRST + 3.5, z - 2.5, z + 2.5)
		end
	end

	-- Bloco oeste do pátio: sala dos professores e enfermaria, quartos em cima
	wall("ParedeBloco", "wall", "z", -38, 60, -95, 2, GROUND, CLASS_TOP, { door(doors.lounge, nil, "ask", "Sala dos Professores"), door(doors.infirmary, nil, "ask", "Enfermaria") })
	wall("ParedeBloco", "wall", "x", -176, -94, 59, 2, GROUND, CLASS_TOP)
	wall("ParedeBloco", "innerWall", "x", -176, -96, 10, 2, GROUND, CLASS_TOP)
	wall("ParedeBloco", "wall", "z", -38, 60, -95, 2, FIRST, UPPER_TOP)
	wall("ParedeBloco", "wall", "x", -176, -94, 59, 2, FIRST, UPPER_TOP)
	wall("ParedeBloco", "wall", "z", -38, 60, -177, 2, levels.WallTop, SECOND)
	-- Piso dos quartos, com o vão da escada (x -143..-110, z -38..-28)
	add("PisoQuartos", "planks", -176, -143, CLASS_TOP, FIRST, -38, 60)
	add("PisoQuartos", "planks", -143, -110, CLASS_TOP, FIRST, -28, 60)
	add("PisoQuartos", "planks", -110, -94, CLASS_TOP, FIRST, -38, 60)
	add("TetoQuartos", "ceiling", -178, -94, UPPER_TOP, SECOND, -38, 60)
	addAll("EscadaQuartos", "planks", ctx.G.stairs({
		axis = "x", crossMin = -38, crossMax = -28, from = -110, to = -143, fromY = GROUND, toY = FIRST,
	}))
	add("GuardaCorpo", "rail", -143, -110, FIRST, FIRST + 3.5, -28, -27)
	add("GuardaCorpo", "rail", -110, -109, FIRST, FIRST + 3.5, -38, -27)

	-- Quartos: corredor no meio, dois de cada lado
	local bedroomDoors = { door(4), door(40) }
	for _, x in { -143.5, -128.5 } do
		wall("ParedeQuarto", "innerWall", "z", -15, 58, x, 1, FIRST, UPPER_TOP, bedroomDoors)
	end
	for _, z in { -14.5, 22 } do
		wall("ParedeQuarto", "innerWall", "x", -176, -144, z, 1, FIRST, UPPER_TOP)
		wall("ParedeQuarto", "innerWall", "x", -128, -96, z, 1, FIRST, UPPER_TOP)
	end
	for _, z in { -8, 30 } do
		for _, x in { { -175, -167 }, { -105, -97 } } do
			add("Cama", "wood", x[1], x[2], FIRST, FIRST + 1.8, z, z + 6)
			add("Armario", "shelf", x[1], x[2], FIRST, FIRST + 8, z + 18, z + 21)
		end
	end

	add("Lareira", "stone", -176, -172, GROUND, GROUND + 9, -16, -4)
	add("Sofa", "cushion", -164, -160, GROUND, GROUND + 2, -18, -2).back = "maxX" -- de frente para a lareira
	add("MesaDaSala", "wood", -138, -116, GROUND, GROUND + 3, -12, -6)
	for _, z in { -15.5, -3.5 } do
		add("Banco", "wood", -138, -116, GROUND, GROUND + 1.6, z, z + 1.5)
	end

	for _, x in { -172, -156, -140, -124 } do
		add("Leito", "linen", x, x + 6, GROUND, GROUND + 1.8, 49, 58)
	end
	for _, x in { -172, -156, -140 } do
		add("Leito", "linen", x, x + 6, GROUND, GROUND + 1.8, 11, 20)
	end
	add("Armario", "shelf", -102, -96, GROUND, GROUND + 8, 51, 58)
	ctx.anchors.teachers.dalva = { x = -112, y = GROUND, z = 24, lookX = -100, lookZ = 31 }

	-- Salão de duelos, do lado leste do pátio --------------------------------
	local DUEL_TOP = levels.WallTop
	wall("ParedeDuelos", "wall", "z", -38, 60, 95, 2, GROUND, DUEL_TOP, { door(doors.duel, 14, "auto") })
	wall("ParedeDuelos", "wall", "x", 96, 176, 59, 2, GROUND, DUEL_TOP)
	add("TetoDuelos", "ceiling", 94, 176, DUEL_TOP, DUEL_TOP + SLAB, -38, 60)
	add("Pista", "stone", 116, 156, GROUND, GROUND + 1, 5, 27)
	for level = 1, 3 do
		local depth = level * 4
		add("Arquibancada", "planks", 108, 164, GROUND + level - 1, GROUND + level, -38, -26 - depth + 4)
		add("Arquibancada", "planks", 108, 164, GROUND + level - 1, GROUND + level, 46 + depth - 4, 58)
	end
	for _, z in { -12, 38 } do
		add("Boneco", "wood", 171, 173, GROUND, GROUND + 6, z - 1, z + 1)
	end
	ctx.anchors.teachers.caio = { x = 166, y = GROUND, z = 16, lookX = 140, lookZ = 16 }
end

return Grounds
