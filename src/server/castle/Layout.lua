--// Planta do castelo: tudo o que bloqueia passagem. Sem tipos do Roblox, para
--// ser testada fora do Studio. x = leste, z = sul.
local Layout = {}

local GROUND = 0.6 -- topo do piso térreo
local FIRST = 22.6 -- 1º andar
local SECOND = 44.6 -- 2º andar
local HALL_TOP = 66.6 -- teto da escadaria
local GREAT_TOP = 44.6 -- teto do salão principal
local SLAB = 1.5 -- espessura das lajes

Layout.Levels = {
	Ground = GROUND, First = FIRST, Second = SECOND, HallTop = HALL_TOP, GreatTop = GREAT_TOP,
	Slab = SLAB, WallTop = GROUND + 30, -- altura da muralha
}

-- Portas (usadas também pelos enfeites)
Layout.Gate = { width = 24, height = 20 }
Layout.Door = { width = 16, height = 18 }
Layout.WingDoor = { width = 10, height = 14 } -- portas das alas
Layout.Doors = {
	hall = -114, -- z: saguão <-> corredores
	courtyard = 65, -- |x|: pátio <-> corredores
	library = -85, -- z: corredor oeste <-> biblioteca (12 de largura)
	libraryUpper = -119, -- z: galeria oeste <-> mezanino
	charms = -107, -- z: corredor leste <-> Feitiços
	runes = -63, -- z: corredor leste <-> Runas
	hallSecond = -49, -- z: Galeria do 2º andar <-> corredores do 2º andar
	direction = -107, -- z: corredor oeste do 2º andar <-> Gabinete da Direção
	trophies = -63, -- z: corredor oeste do 2º andar <-> Sala dos Troféus
	enchantments = -85, -- z: corredor leste do 2º andar <-> Encantamentos
	greatHall = -185, -- z: Salão Principal <-> claustro e cozinhas
	north = 65, -- |x|: corredores <-> claustro, cozinhas e Galeria dos Fundadores
	bridge = 65, -- |x|: corredores do 2º andar <-> passarelas das torres
	observatory = 34, -- |x|: Salão Principal <-> Observatório
	cloisterYard = -99, -- x: claustro <-> caminho da Torre do Sol
	pantryYard = 106, -- x: despensa <-> caminho da Torre da Maré
	lounge = -16, -- z: pátio <-> sala dos professores
	infirmary = 32, -- z: pátio <-> enfermaria
	duel = 16, -- z: pátio <-> salão de duelos (14 de largura)
}

-- areas: módulos extras da planta, cada um com build(ctx)
function Layout.build(G, areas)
	local pieces = {}
	local shelves = {}
	local doorList = {}

	local function add(name, style, minX, maxX, minY, maxY, minZ, maxZ)
		local piece = { name = name, style = style, box = G.box(minX, maxX, minY, maxY, minZ, maxZ) }
		table.insert(pieces, piece)
		return piece
	end

	local function addAll(name, style, boxes)
		for _, box in boxes do
			table.insert(pieces, { name = name, style = style, box = box })
		end
	end

	local function wall(name, style, axis, from, to, at, thickness, base, top, openings)
		local spec = {
			axis = axis, from = from, to = to, at = at, thickness = thickness,
			base = base, height = top - base, openings = openings,
		}
		addAll(name, style, G.wall(spec))
		for _, door in G.doors(spec) do
			table.insert(doorList, door)
		end
	end

	-- Ponte (o piso térreo é posto no fim, com os vãos que as áreas pedirem)
	add("Ponte", "stone", -12, 12, -8, GROUND, 120, 150)
	for _, side in { -12, 11 } do
		add("Parapeito", "stone", side, side + 1, GROUND, GROUND + 3.5, 120, 150)
	end

	-- Muralha externa, com o portão ao sul. Nos quatro cantos entram as torres
	local top = GROUND + 30
	wall("Muralha", "wall", "x", -134, 134, 118, 4, GROUND, top, {
		{ center = 0, width = Layout.Gate.width, height = Layout.Gate.height, leaf = "auto" },
	})
	-- Ao norte, as duas portas atrás da mesa dos mestres levam ao Observatório
	local observatory = {}
	for _, side in { -1, 1 } do
		table.insert(observatory, { center = side * Layout.Doors.observatory, width = 10, height = Layout.WingDoor.height, sill = 2 })
	end
	wall("Muralha", "wall", "x", -134, 134, -248, 4, GROUND, top, observatory)
	local observatoryDoors = {}
	for _, opening in observatory do
		local copy = table.clone(opening)
		copy.leaf = "auto"
		table.insert(observatoryDoors, copy)
	end
	wall("Muralha", "wall", "z", -224, 72, -178, 4, GROUND, top)
	wall("Muralha", "wall", "z", -224, 72, 178, 4, GROUND, top)

	-- Saguão da Grande Escadaria
	local door = { center = 0, width = Layout.Door.width, height = Layout.Door.height, leaf = "auto" }
	wall("ParedeSaguao", "innerWall", "x", -57, 57, -40, 4, GROUND, HALL_TOP, { door })
	wall("ParedeSaguao", "innerWall", "x", -57, 57, -130, 4, GROUND, HALL_TOP, { door })
	-- Paredes laterais em duas faixas: porta no térreo e, a oeste, outra no 1º andar
	-- leaf = que porta vai no vão (nil = fica aberto)
	local function wingDoor(center, width, leaf, title)
		return { center = center, width = width or Layout.WingDoor.width, height = Layout.WingDoor.height, leaf = leaf, title = title }
	end
	local hallDoor = wingDoor(Layout.Doors.hall, nil, "auto")
	for _, x in { -55, 55 } do
		wall("ParedeSaguao", "innerWall", "z", -128, -42, x, 4, GROUND, FIRST, { hallDoor })
		wall("ParedeSaguao", "innerWall", "z", -128, -42, x, 4, FIRST, SECOND, { hallDoor })
		wall("ParedeSaguao", "innerWall", "z", -128, -42, x, 4, SECOND, HALL_TOP, { wingDoor(Layout.Doors.hallSecond, nil, "auto") })
	end
	add("TetoSaguao", "ceiling", -57, 57, HALL_TOP, HALL_TOP + 1.5, -132, -38)

	-- Escadas: a primeira sobe para o norte junto às paredes; a segunda volta para o sul
	for _, side in { -1, 1 } do
		local function range(near, far)
			return math.min(side * near, side * far), math.max(side * near, side * far)
		end
		local outerMin, outerMax = range(39, 53)
		local lower = G.stairs({
			axis = "z", crossMin = outerMin, crossMax = outerMax,
			from = -56, to = -100, fromY = GROUND, toY = FIRST,
		})
		addAll("Escada", "stone", lower)
		local innerMin, innerMax = range(25, 39)
		local upper = G.stairs({
			axis = "z", crossMin = innerMin, crossMax = innerMax,
			from = -100, to = -56, fromY = FIRST, toY = SECOND, thickness = SLAB,
		})
		addAll("Escada", "stone", upper)
		-- Corrimão degrau a degrau nos lados em que se poderia cair
		local function banister(steps, near, far)
			local minX, maxX = range(near, far)
			for _, step in steps do
				add("Corrimao", "rail", minX, maxX, step.maxY, step.maxY + 3.5, step.minZ, step.maxZ)
			end
		end
		banister(lower, 39, 39.6)
		banister(upper, 25, 25.6)
		banister(upper, 38.4, 39)
	end

	-- Galerias e guarda-corpos
	add("Galeria1", "planks", -53, 53, FIRST - SLAB, FIRST, -128, -100)
	add("Galeria2", "planks", -53, 53, SECOND - SLAB, SECOND, -56, -42)
	add("GuardaCorpo", "rail", -25, 25, FIRST, FIRST + 3.5, -101, -100)
	add("GuardaCorpo", "rail", -25, 25, SECOND, SECOND + 3.5, -56, -55)
	-- No 2º andar, acima do pé da primeira escada, não há degrau para sair
	for _, minX in { -53, 39 } do
		add("GuardaCorpo", "rail", minX, minX + 14, SECOND, SECOND + 3.5, -56, -55)
	end

	-- Salão Principal
	wall("ParedeSalao", "innerWall", "x", -57, 57, -248, 4, GROUND, GREAT_TOP, observatoryDoors)
	for _, x in { -55, 55 } do
		wall("ParedeSalao", "innerWall", "z", -246, -132, x, 4, GROUND, GREAT_TOP, { wingDoor(Layout.Doors.greatHall, nil, "auto") })
	end
	add("TetoSalao", "ceiling", -57, 57, GREAT_TOP, GREAT_TOP + 1.5, -250, -132)

	add("Estrado", "stone", -40, 40, GROUND, GROUND + 1, -246, -226)
	add("Estrado", "stone", -38, 38, GROUND + 1, GROUND + 2, -246, -229)
	add("MesaDosMestres", "wood", -26, 26, GROUND + 5, GROUND + 5.6, -240, -236)
	add("PeDaMesa", "wood", -25, 25, GROUND + 2, GROUND + 5, -238.5, -237.5)

	-- Quatro mesas compridas, uma para cada Ordem
	for _, x in { -36, -16, 16, 36 } do
		add("Mesa", "wood", x - 3, x + 3, GROUND + 2.6, GROUND + 3.2, -216, -150)
		for _, z in { -212, -154 } do
			add("PeDaMesa", "wood", x - 2, x + 2, GROUND, GROUND + 2.6, z - 0.5, z + 0.5)
		end
	end

	-- Alas: três faixas de paredes com lajes entre elas ---------------------
	local CLASS_TOP = FIRST - SLAB -- teto do térreo
	local UPPER_TOP = SECOND - SLAB -- teto do 1º andar
	local courtyardX, northX = Layout.Doors.courtyard, Layout.Doors.north
	for _, side in { -1, 1 } do
		local minX, maxX = math.min(side * 57, side * 176), math.max(side * 57, side * 176)
		-- A oeste a biblioteca tem pé-direito duplo: a primeira faixa sobe até o piso do 1º andar
		local groundTop = if side < 0 then FIRST else CLASS_TOP
		wall("ParedeAla", "wall", "x", minX, maxX, -130, 4, GROUND, groundTop, { wingDoor(side * northX, nil, "auto") })
		wall("ParedeAla", "wall", "x", minX, maxX, -40, 4, GROUND, groundTop, { wingDoor(side * courtyardX, nil, "auto") })
		wall("ParedeAla", "wall", "x", minX, maxX, -130, 4, FIRST, UPPER_TOP, if side > 0 then { wingDoor(northX, nil, "auto") } else nil)
		wall("ParedeAla", "wall", "x", minX, maxX, -40, 4, FIRST, UPPER_TOP)
		-- No 2º andar, o fim de cada corredor abre para uma passarela
		local bridge = { wingDoor(side * Layout.Doors.bridge, nil, "auto") }
		wall("ParedeAla", "wall", "x", minX, maxX, -130, 4, SECOND, HALL_TOP, bridge)
		wall("ParedeAla", "wall", "x", minX, maxX, -40, 4, SECOND, HALL_TOP, bridge)
		add("Laje2", "ceiling", minX, maxX, UPPER_TOP, SECOND, -132, -38)
		add("Cobertura", "ceiling", minX, maxX, HALL_TOP, HALL_TOP + SLAB, -132, -38)
		-- Fecha o lado de fora acima da muralha
		wall("ParedeAla", "wall", "z", -132, -38, side * 177, 2, Layout.Levels.WallTop, HALL_TOP)
	end

	add("PisoGaleriaOeste", "planks", -73, -57, CLASS_TOP, FIRST, -128, -42)
	add("LajeLeste", "ceiling", 57, 176, CLASS_TOP, FIRST, -132, -38)

	-- Paredes entre corredores e salas
	local doors = Layout.Doors
	wall("ParedeBiblioteca", "innerWall", "z", -128, -42, -74, 2, GROUND, FIRST, { wingDoor(doors.library, 12, "auto") })
	wall("ParedeBiblioteca", "innerWall", "z", -128, -42, -74, 2, FIRST, UPPER_TOP, { wingDoor(doors.libraryUpper, nil, "auto") })
	wall("ParedeSalas", "innerWall", "z", -128, -42, -74, 2, SECOND, HALL_TOP, {
		wingDoor(doors.direction, nil, "ask", "Gabinete da Direção"), wingDoor(doors.trophies, nil, "ask", "Sala dos Troféus"),
	})
	local classDoors = { wingDoor(doors.charms, nil, "auto"), wingDoor(doors.runes, nil, "auto") }
	wall("ParedeSalas", "innerWall", "z", -128, -42, 74, 2, GROUND, CLASS_TOP, classDoors)
	wall("ParedeSalas", "innerWall", "z", -128, -42, 74, 2, FIRST, UPPER_TOP, classDoors)
	wall("ParedeSalas", "innerWall", "z", -128, -42, 74, 2, SECOND, HALL_TOP, { wingDoor(doors.enchantments, nil, "auto") })
	wall("ParedeSalas", "innerWall", "x", 75, 176, -85, 2, GROUND, CLASS_TOP)
	wall("ParedeSalas", "innerWall", "x", 75, 176, -85, 2, FIRST, UPPER_TOP)
	wall("ParedeSalas", "innerWall", "x", -176, -75, -85, 2, SECOND, HALL_TOP)

	-- Biblioteca: mezanino, escada e Seção Reservada ----------------------
	add("Mezanino", "planks", -150, -75, CLASS_TOP, FIRST, -128, -112)
	add("Mezanino", "planks", -150, -75, CLASS_TOP, FIRST, -58, -42)
	add("SecaoReservada", "planks", -176, -150, CLASS_TOP, FIRST, -128, -42)
	addAll("EscadaBiblioteca", "planks", G.stairs({
		axis = "x", crossMin = -68, crossMax = -58, from = -90, to = -123, fromY = GROUND, toY = FIRST,
	}))
	add("Patamar", "planks", -133, -123, CLASS_TOP, FIRST, -68, -58)

	local function railing(minX, maxX, minZ, maxZ)
		add("GuardaCorpo", "rail", minX, maxX, FIRST, FIRST + 3.5, minZ, maxZ)
	end
	railing(-150, -75, -113, -112)
	railing(-150, -133, -58, -57)
	railing(-123, -75, -58, -57)
	railing(-133, -123, -69, -68)
	railing(-134, -133, -69, -57)

	wall("Grade", "grille", "z", -128, -42, -150, 1, FIRST, UPPER_TOP, { wingDoor(-119), wingDoor(-50) })

	-- Estantes: faces = lados em que os livros aparecem
	local function shelf(minX, maxX, floor, height, minZ, maxZ, faces)
		add("Estante", "shelf", minX, maxX, floor, floor + height, minZ, maxZ)
		table.insert(shelves, { box = pieces[#pieces].box, faces = faces })
	end
	for _, x in { -142, -130, -118, -106, -94 } do
		shelf(x - 1, x + 1, GROUND, 11, -128, -116, { "minX", "maxX" })
		shelf(x - 1, x + 1, GROUND, 11, -52, -42, { "minX", "maxX" })
	end
	for _, z in { -112, -98, -84, -70, -56 } do
		shelf(-176, -158, GROUND, 11, z - 1, z + 1, { "minZ", "maxZ" })
	end
	shelf(-146, -80, FIRST, 10, -128, -126, { "maxZ" })
	shelf(-146, -80, FIRST, 10, -44, -42, { "minZ" })
	for _, z in { -104, -90, -76, -62 } do
		shelf(-176, -162, FIRST, 10, z - 1, z + 1, { "minZ", "maxZ" })
	end

	-- Canto de leitura no 2º andar da Grande Escadaria
	shelf(30, 51, SECOND, 10, -43.4, -42, { "minZ" })
	shelf(-51, -30, SECOND, 10, -43.4, -42, { "minZ" })

	-- Mesas de leitura e balcão
	local function tableWithBenches(minX, maxX, z)
		add("MesaDeLeitura", "wood", minX, maxX, GROUND + 2.6, GROUND + 3.2, z - 2, z + 2)
		add("PeDaMesa", "wood", minX + 1, maxX - 1, GROUND, GROUND + 2.6, z - 0.4, z + 0.4)
		for _, offset in { -4.5, 4.5 } do
			add("Banco", "wood", minX, maxX, GROUND, GROUND + 1.6, z + offset - 0.75, z + offset + 0.75)
		end
	end
	tableWithBenches(-142, -108, -101)
	tableWithBenches(-142, -108, -84)
	add("Balcao", "desk", -89, -86, GROUND, GROUND + 3.6, -103, -93)

	-- Sala de Feitiços: estrado a leste e arquibancadas frente a frente
	local DAIS = GROUND + 1
	add("Estrado", "stone", 158, 176, GROUND, DAIS, -128, -86)
	add("MesaDeAula", "desk", 164, 167, DAIS, DAIS + 3, -113, -101)
	add("Arquibancada", "planks", 90, 150, GROUND, GROUND + 1, -128, -116)
	add("Arquibancada", "planks", 90, 150, GROUND + 1, GROUND + 2, -128, -122)
	add("Arquibancada", "planks", 90, 150, GROUND, GROUND + 1, -98, -86)
	add("Arquibancada", "planks", 90, 150, GROUND + 1, GROUND + 2, -92, -86)
	for _, x in { 99, 113, 127, 141 } do
		for _, row in { { -119, GROUND + 1 }, { -125, GROUND + 2 }, { -97, GROUND + 1 }, { -91, GROUND + 2 } } do
			add("Carteira", "desk", x - 5, x + 5, row[2], row[2] + 2, row[1], row[1] + 2)
		end
	end

	-- Sala de Runas: carteiras voltadas para leste e pedras rúnicas
	add("Estrado", "stone", 160, 176, GROUND, DAIS, -84, -42)
	add("MesaDeAula", "desk", 164, 167, DAIS, DAIS + 3, -69, -57)
	for _, x in { 96, 112, 128, 144 } do
		for _, z in { -76, -50 } do
			add("Carteira", "desk", x, x + 2, GROUND, GROUND + 2.8, z - 4, z + 4)
			add("Banco", "wood", x - 3, x - 1.5, GROUND, GROUND + 1.6, z - 4, z + 4)
		end
	end
	for _, z in { -81.5, -44.5 } do
		add("PedraRunica", "runestone", 82, 85, GROUND, GROUND + 10, z - 1.5, z + 1.5)
	end

	local plan = {
		pieces = pieces,
		shelves = shelves,
		doors = doorList,
		anchors = {
			ignisBook = { 40, SECOND + 0.1, -45 },
			cauldrons = {}, -- ficam no laboratório (castle/Cellar)
			-- Onde cada um fica de pé e para onde olha
			teachers = {
				venn = { x = 172, y = DAIS, z = -121, lookX = 150, lookZ = -108 },
				monteluz = { x = 172, y = DAIS, z = -78, lookX = 150, lookZ = -66 },
				pena = { x = -92, y = GROUND, z = -98, lookX = -80, lookZ = -92 },
			},
		},
	}

	plan.carves = {} -- caixas de terreno a retirar
	local holes = {} -- vãos no piso térreo

	local ctx = {
		hole = function(hole)
			table.insert(holes, hole)
		end,
		carve = function(box)
			table.insert(plan.carves, box)
		end,
		G = G,
		add = add,
		addAll = addAll,
		wall = wall,
		door = wingDoor,
		shelf = shelf,
		anchors = plan.anchors,
		levels = Layout.Levels,
		doors = Layout.Doors,
	}
	ctx.levels.DoorHeight = Layout.WingDoor.height
	for _, area in areas or {} do
		area.build(ctx)
	end
	addAll("Piso", "floor", G.floor({
		minX = -180, maxX = 180, minY = GROUND - SLAB, maxY = GROUND, minZ = -250, maxZ = 120,
	}, holes))

	return plan
end

-- Cadeiras dos alunos nas quatro mesas das Ordens, de frente para a mesa
function Layout.greatHallChairs()
	local chairs = {}
	for _, x in { -36, -16, 16, 36 } do
		for z = -213, -153, 5 do
			table.insert(chairs, { x = x - 5, y = GROUND, z = z, facing = "px" })
			table.insert(chairs, { x = x + 5, y = GROUND, z = z, facing = "nx" })
		end
	end
	return chairs
end

return Layout
