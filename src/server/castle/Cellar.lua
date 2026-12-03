--// Planta do subsolo: laboratório de poções, depósito, adega, sala trancada e a
--// passagem secreta até o lago. Luau puro.
local Cellar = {}

Cellar.Floor = -21.4 -- topo do piso do subsolo
-- Teto da passagem. Acima de -8 o terreno fica intacto, e o terreno liso avança
-- até 2 studs para baixo: o teto precisa ficar mais baixo que isso.
Cellar.PassageTop = -10.4

-- Vãos no piso térreo por onde descem as escadas
Cellar.Holes = {
	hall = { minX = 25, maxX = 39, minZ = -100, maxZ = -76 }, -- saguão, sob a segunda escada
	pantry = { minX = 114, maxX = 128, minZ = -204, maxZ = -178 }, -- despensa
}

local function stairs(ctx)
	local addAll, add, G = ctx.addAll, ctx.add, ctx.G
	local GROUND = ctx.levels.Ground
	local FLOOR = Cellar.Floor

	for _, hole in Cellar.Holes do
		ctx.hole(hole)
	end
	-- As duas descem para o norte: o pé fica no fundo do vão
	for name, hole in { EscadaSubsolo = Cellar.Holes.hall, EscadaAdega = Cellar.Holes.pantry } do
		addAll(name, "stone", G.stairs({
			axis = "z", crossMin = hole.minX, crossMax = hole.maxX,
			from = hole.minZ, to = hole.maxZ, fromY = FLOOR, toY = GROUND,
		}))
	end

	local function rail(minX, maxX, minZ, maxZ)
		add("GuardaCorpo", "rail", minX, maxX, GROUND, GROUND + 3.5, minZ, maxZ)
	end
	-- No saguão o lado leste já é fechado pela primeira escada
	rail(24.4, 25, -100.6, -76)
	rail(24.4, 39, -100.6, -100)
	rail(113.4, 114, -204.6, -178)
	rail(128, 128.6, -204.6, -178)
	rail(113.4, 128.6, -204.6, -204)
end

local function rooms(ctx)
	local add, wall, door = ctx.add, ctx.wall, ctx.door
	local FLOOR = Cellar.Floor
	local CEILING = ctx.levels.Ground - ctx.levels.Slab -- o piso térreo é o teto

	add("PisoSubsolo", "floor", 12, 172, FLOOR - 1.6, FLOOR, -216, -40)

	local function w(axis, from, to, at, openings)
		wall("ParedeSubsolo", "innerWall", axis, from, to, at, 2, FLOOR, CEILING, openings)
	end

	-- Vestíbulo
	w("z", -128, -74, 13)
	w("x", 12, 56, -127)
	w("x", 12, 56, -75, { { center = 48, width = 10, height = Cellar.PassageTop - FLOOR } }) -- passagem secreta
	w("z", -128, -40, 57, { door(-114, nil, "auto") }) -- também fecha o laboratório a oeste

	-- Corredor
	w("x", 58, 154, -123, { door(105, nil, "locked", "Sala Trancada"), door(131, 14) })
	w("x", 58, 172, -105, { door(90, nil, "auto"), door(139, nil, "auto") })
	w("z", -124, -106, 153)

	-- Laboratório e depósito
	w("x", 58, 172, -41)
	w("z", -104, -42, 125, { door(-60) })
	w("z", -104, -40, 171)

	-- Sala trancada, atrás de uma grade que não abre
	w("z", -146, -124, 91)
	w("z", -146, -124, 119)
	w("x", 92, 118, -145)
	add("Grade", "grille", 100, 110, FLOOR, FLOOR + ctx.levels.DoorHeight, -123.5, -122.5)

	-- Galeria até a adega
	w("z", -148, -124, 123)
	w("z", -148, -124, 139)

	-- Adega; a leste, a abertura da passagem fica atrás de uma estante falsa
	w("x", 60, 140, -149, { door(131) })
	w("z", -216, -148, 61)
	w("x", 62, 138, -215)
	w("z", -216, -148, 139, { { center = -189, width = 14, height = Cellar.PassageTop - FLOOR } })
end

local function furniture(ctx)
	local add = ctx.add
	local FLOOR = Cellar.Floor
	local function piece(name, style, minX, maxX, height, minZ, maxZ)
		add(name, style, minX, maxX, FLOOR, FLOOR + height, minZ, maxZ)
	end

	piece("Caixote", "wood", 15, 20, 4, -125, -120)
	piece("Caixote", "wood", 15, 19, 3, -82, -77)

	-- Laboratório: bancadas em duas colunas, com o corredor no meio
	for _, x in { 72, 98 } do
		for _, z in { -92, -72, -52 } do
			piece("Bancada", "desk", x, x + 12, 3, z, z + 4)
		end
	end
	piece("Prateleira", "shelf", 70, 110, 10, -44, -42)

	-- Depósito de ingredientes
	for _, x in { 144, 156 } do
		piece("Prateleira", "shelf", x, x + 3, 9, -94, -58)
	end
	piece("Prateleira", "shelf", 167, 170, 10, -102, -44)
	piece("Prateleira", "shelf", 146, 165, 9, -45, -42)
	piece("Barril", "wood", 128, 134, 4, -49, -43)

	piece("Pedestal", "marble", 102, 108, 3, -139, -133)

	-- Adega: estantes de garrafas e barris
	for _, x in { 70, 84, 98 } do
		piece("Garrafeira", "shelf", x, x + 3, 9, -200, -162)
	end
	for _, x in { 68, 78, 88, 98 } do
		piece("Barril", "wood", x, x + 6, 5, -156, -151)
	end
end

local function passage(ctx)
	local add, addAll, wall, G = ctx.add, ctx.addAll, ctx.wall, ctx.G
	local GROUND, SLAB = ctx.levels.Ground, ctx.levels.Slab
	local FLOOR, TOP = Cellar.Floor, Cellar.PassageTop

	local function w(axis, from, to, at)
		wall("ParedePassagem", "wall", axis, from, to, at, 2, FLOOR, TOP)
	end

	add("PisoPassagem", "floor", 172, 210, FLOOR - 1.6, FLOOR, -198, -180)
	add("PisoPassagem", "floor", 192, 210, FLOOR - 1.6, FLOOR, -180, 162)
	add("TetoPassagem", "stone", 140, 210, TOP, -8, -198, -180)
	add("TetoPassagem", "stone", 192, 210, TOP, -8, -180, 162)
	w("x", 140, 210, -197)
	w("x", 140, 192, -181)
	w("z", -182, 162, 193)
	w("z", -198, 146, 209)
	w("x", 192, 210, 161)

	-- Escada de saída, a céu aberto, entre muros de arrimo
	addAll("EscadaSaida", "stone", G.stairs({
		axis = "x", crossMin = 146, crossMax = 160, from = 208, to = 234, fromY = FLOOR, toY = GROUND,
	}))
	for _, z in { 145, 161 } do
		wall("MuroDaSaida", "wall", "x", 208, 234, z, 2, FLOOR, GROUND)
	end
	add("MuroDaSaida", "wall", 206, 208, -8, GROUND - SLAB, 144, 162)

	-- Calçada em volta do poço, tampando o terreno retirado
	local function deck(minX, maxX, minZ, maxZ)
		add("Calcada", "stone", minX, maxX, GROUND - SLAB, GROUND, minZ, maxZ)
	end
	deck(204, 240, 140, 144)
	deck(204, 240, 162, 164)
	deck(234, 240, 144, 162)
	deck(204, 208, 144, 162)

	local function rail(minX, maxX, minZ, maxZ)
		add("GuardaCorpo", "rail", minX, maxX, GROUND, GROUND + 3.5, minZ, maxZ)
	end
	rail(208, 234, 145.4, 146)
	rail(208, 234, 160, 160.6)
	rail(207.4, 208, 145.4, 160.6)

	-- Terreno a retirar (grade de 4 studs); fora do poço, nada acima de -8.
	-- Cada caixa sobra para trás das paredes, porque o terreno liso avança sobre o vão.
	ctx.carve(G.box(176, 212, -24, -8, -200, -176))
	ctx.carve(G.box(188, 212, -24, -8, -200, 164))
	ctx.carve(G.box(204, 236, -24, 4, 140, 164))
end

-- Começo do caminho secreto até a Doceria. Daqui até z = 150 é planta do castelo;
-- o resto está em regions/Tunnel
local function secretWay(ctx)
	local add, G = ctx.add, ctx.G
	local FLOOR, TOP = Cellar.Floor, Cellar.PassageTop

	local function floor(minX, maxX, minZ, maxZ)
		add("PisoSecreto", "floor", minX, maxX, FLOOR - 1.6, FLOOR, minZ, maxZ)
	end
	local function ceiling(minX, maxX, minZ, maxZ)
		add("TetoSecreto", "stone", minX, maxX, TOP, TOP + 1.6, minZ, maxZ)
	end
	local function side(minX, maxX, minZ, maxZ)
		add("ParedeSecreta", "wall", minX, maxX, FLOOR, TOP, minZ, maxZ)
	end

	-- o vestíbulo e o cotovelo já têm o piso do subsolo até x = 12
	floor(-8, 12, -62, -40)
	floor(-8, 8, -40, 150)
	ceiling(40, 56, -74, -62)
	ceiling(-8, 56, -62, -46)
	ceiling(-8, 8, -46, 150)
	side(40, 42, -74, -62)
	side(54, 56, -74, -46)
	side(-8, 42, -62, -60)
	side(6, 54, -48, -46)
	side(-8, -6, -60, 150)
	side(6, 8, -46, 150)

	ctx.carve(G.box(-12, 12, -24, -8, 112, 152))
end

function Cellar.build(ctx)
	local FLOOR = Cellar.Floor
	stairs(ctx)
	rooms(ctx)
	furniture(ctx)
	passage(ctx)
	secretWay(ctx)

	-- Os caldeirões que ficavam no pátio mudaram para o laboratório
	ctx.anchors.cauldrons = { { 116, FLOOR + 0.1, -90 }, { 116, FLOOR + 0.1, -74 } }
	ctx.anchors.teachers.corvalho = { x = 66, y = FLOOR, z = -54, lookX = 84, lookZ = -60 }
end

return Cellar
