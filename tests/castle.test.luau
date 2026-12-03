--// A planta precisa ser percorrível a pé, sem pular
local Geometry = require("../src/server/castle/Geometry")
local Walk = require("./walk")

-- o próprio verificador precisa acusar buraco, parede e degrau alto
do
	local floor = { box = Geometry.box(-10, 10, -2, 0, -10, 10) }
	local wall = { box = Geometry.box(2, 3, 0, 10, -10, 10) }
	local ledge = { box = Geometry.box(2, 10, 0, 3, -10, 10) }
	local start = { 0, 0, 0 }
	assert(Walk.check({ floor }, start, { { 8, 0 } }), "chão livre deve passar")
	assert(not Walk.check({ floor }, start, { { 15, 0 } }), "deve acusar buraco")
	assert(not Walk.check({ floor, wall }, start, { { 8, 0 } }), "deve acusar parede")
	assert(not Walk.check({ floor, ledge }, start, { { 8, 0 } }), "deve acusar degrau alto")
end

local Layout = require("../src/server/castle/Layout")
local Grounds = require("../src/server/castle/Grounds")
local Upper = require("../src/server/castle/Upper")
local Towers = require("../src/server/castle/Towers")
local Cellar = require("../src/server/castle/Cellar")
local plan = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })
local pieces = plan.pieces

local function route(name, start, waypoints, finalY)
	local ok, message, y = Walk.check(pieces, start, waypoints)
	assert(ok, name .. ": " .. message)
	assert(math.abs(y - finalY) < 0.01, name .. ": terminou na altura " .. y .. ", esperado " .. finalY)
end

-- ponte -> portão -> pátio (contornando a fonte) -> saguão -> salão principal
route("entrada ao salão", { 0, 0.6, 145 }, {
	{ 0, 78 }, { 16, 50 }, { 16, 0 }, { 0, -20 }, { 0, -60 }, { 0, -135 }, { 0, -222 },
}, 0.6)

-- saguão -> escada oeste -> 1º andar -> segunda escada -> 2º andar, até o livro
route("subida ao 2º andar", { 0, 0.6, -20 }, {
	{ 0, -50 }, { -46, -50 }, { -46, -104 }, { -32, -104 }, { -32, -50 }, { 40, -49 },
}, 44.6)

-- o lado leste da escadaria também precisa funcionar
route("subida pelo leste", { 0, 0.6, -20 }, {
	{ 0, -50 }, { 46, -50 }, { 46, -104 }, { 32, -104 }, { 32, -50 }, { 0, -49 },
}, 44.6)

-- nas bordas das galerias só se passa onde há escada: no resto há guarda-corpo
local function checkEdge(name, y, fromZ, toZ)
	for x = -52, 52 do
		local ok, message = Walk.check(pieces, { x, y, fromZ }, { { x, toZ } })
		assert(ok or not string.find(message, "buraco"), name .. ": borda sem proteção em x = " .. x .. " (" .. message .. ")")
	end
end
checkEdge("1º andar", 22.6, -106, -96)
checkEdge("2º andar", 44.6, -50, -60)

-- Alas novas -----------------------------------------------------------

route("saguão à biblioteca", { 0, 0.6, -20 }, {
	{ 0, -50 }, { 0, -114 }, { -65, -114 }, { -65, -85 }, { -100, -85 },
}, 0.6)

route("pátio ao corredor oeste", { 0, 0.6, -20 }, {
	{ -65, -26 }, { -65, -60 }, { -65, -85 }, { -100, -85 },
}, 0.6)

route("pátio ao corredor leste", { 0, 0.6, -20 }, {
	{ 65, -26 }, { 65, -60 }, { 65, -107 },
}, 0.6)

-- saguão -> corredor leste -> Feitiços, até perto de quem ensina
route("saguão a Feitiços", { 0, 0.6, -20 }, {
	{ 0, -50 }, { 0, -114 }, { 65, -114 }, { 65, -107 }, { 154, -107 }, { 160, -96 }, { 171, -96 }, { 171, -117 },
}, 1.6)

route("corredor a Runas", { 65, 0.6, -100 }, {
	{ 65, -63 }, { 156, -63 }, { 162, -52 }, { 162, -75 }, { 170, -75 },
}, 1.6)

route("biblioteca ao bibliotecário", { -65, 0.6, -85 }, {
	{ -83, -85 }, { -92, -92 },
}, 0.6)

-- térreo da biblioteca -> escada -> mezanino -> seção reservada -> galeria oeste -> saguão
route("mezanino e volta ao saguão", { -65, 0.6, -85 }, {
	{ -83, -85 }, { -83, -63 }, { -128, -63 }, { -128, -50 }, { -155, -50 },
	{ -155, -119 }, { -142, -119 }, { -65, -119 }, { -65, -114 }, { -45, -114 }, { 0, -114 },
}, 22.6)

-- bordas abertas do mezanino: nada de buraco sem guarda-corpo
local function checkSide(name, y, from, to)
	local ok, message = Walk.check(pieces, { from[1], y, from[2] }, { to })
	assert(ok or not string.find(message, "buraco"), name .. ": borda sem proteção (" .. message .. ")")
end
for x = -148, -77 do
	checkSide("mezanino norte", 22.6, { x, -118 }, { x, -104 })
	checkSide("mezanino sul", 22.6, { x, -50 }, { x, -66 })
end
for z = -126, -44 do
	checkSide("seção reservada", 22.6, { -155, z }, { -142, z })
end
for z = -66, -60 do
	checkSide("patamar", 22.6, { -128, z }, { -140, z })
end
for x = -131, -125 do
	checkSide("patamar norte", 22.6, { x, -63 }, { x, -76 })
end

-- Etapa 3 -------------------------------------------------------------

route("salão ao claustro", { 0, 0.6, -139 }, { { -48, -140 }, { -48, -185 }, { -65, -185 }, { -65, -170 } }, 0.6)
route("volta no claustro", { -65, 0.6, -100 }, { { -65, -139 }, { -130, -139 }, { -130, -208 }, { -65, -208 }, { -65, -190 } }, 0.6)
route("corredor à despensa", { 65, 0.6, -100 }, { { 65, -145 }, { 105, -145 }, { 126, -145 }, { 126, -175 } }, 0.6)
route("salão à cozinha", { 0, 0.6, -139 }, { { 48, -140 }, { 48, -185 }, { 65, -185 }, { 66, -180 } }, 0.6)
route("pátio aos quartos", { 0, 0.6, -20 }, {
	{ -80, -16 }, { -102, -16 }, { -104, -33 }, { -150, -33 }, { -150, -21 }, { -136, -21 }, { -136, 4 }, { -152, 4 },
}, 22.6)
route("quartos do fundo", { -136, 22.6, -21 }, { { -136, 40 }, { -122, 40 }, { -116, 40 } }, 22.6)
route("pátio à enfermaria", { 0, 0.6, -20 }, { { -40, 4 }, { -80, 32 }, { -104, 32 }, { -110, 28 } }, 0.6)
route("pátio ao salão de duelos", { 0, 0.6, -20 }, { { 40, 4 }, { 80, 16 }, { 104, 16 }, { 160, 16 } }, 0.6)
route("1º andar à História", { 0, 22.6, -114 }, { { 65, -114 }, { 65, -107 }, { 90, -107 } }, 22.6)
route("1º andar a Criaturas", { 65, 22.6, -100 }, { { 65, -63 }, { 92, -63 } }, 22.6)
route("1º andar à Galeria dos Fundadores", { 65, 22.6, -100 }, { { 65, -142 }, { 80, -155 }, { 80, -197 }, { 100, -199 } }, 22.6)
route("2º andar aos Troféus", { 0, 44.6, -49 }, { { -65, -49 }, { -65, -63 }, { -88, -63 } }, 44.6)
route("2º andar à Direção", { 0, 44.6, -49 }, {
	{ -65, -49 }, { -65, -107 }, { -90, -107 }, { -149, -107 }, { -158, -96 }, { -170, -96 },
}, 45.6)
route("2º andar a Encantamentos", { 0, 44.6, -49 }, { { 65, -49 }, { 65, -85 }, { 94, -85 } }, 44.6)

-- ao redor do vão da escada dos quartos há guarda-corpo
for x = -141, -112 do
	checkSide("vão da escada, lado sul", 22.6, { x, -22 }, { x, -35 })
end
for z = -37, -30 do
	checkSide("vão da escada, lado leste", 22.6, { -104, z }, { -118, z })
end

-- cada sala é fechada: parede dos quatro lados (acima das portas) e teto
local function solidAt(x, y, z)
	for _, piece in pieces do
		local b = piece.box
		if x >= b.minX and x <= b.maxX and y >= b.minY and y <= b.maxY and z >= b.minZ and z <= b.maxZ then
			return true
		end
	end
	return false
end

local function closed(name, floor, minX, maxX, minZ, maxZ)
	local y = floor + 17
	local function wallBeyond(x, z, dx, dz)
		for step = 0, 20 do
			if solidAt(x + dx * step * 0.25, y, z + dz * step * 0.25) then
				return
			end
		end
		error(string.format("%s: sem parede em (%.1f, %.1f, %.1f)", name, x, y, z))
	end
	for z = minZ + 1.5, maxZ - 1.5, 3 do
		wallBeyond(minX, z, -1, 0)
		wallBeyond(maxX, z, 1, 0)
	end
	for x = minX + 1.5, maxX - 1.5, 3 do
		wallBeyond(x, minZ, 0, -1)
		wallBeyond(x, maxZ, 0, 1)
	end
	for x = minX + 2, maxX - 2, 8 do
		for z = minZ + 2, maxZ - 2, 8 do
			local covered = false
			for step = 14, 90 do -- até 45 acima: o vão de uma escada só fecha no teto de cima
				covered = covered or solidAt(x, floor + step * 0.5, z)
			end
			assert(covered, string.format("%s: sem teto em (%.1f, %.1f)", name, x, z))
		end
	end
end

closed("biblioteca (mezanino)", 22.6, -176, -75, -128, -42)
closed("Feitiços", 0.6, 75, 176, -128, -86)
closed("Runas", 0.6, 75, 176, -84, -42)
closed("História", 22.6, 75, 176, -128, -86)
closed("Criaturas", 22.6, 75, 176, -84, -42)
closed("corredor leste 1º", 22.6, 57, 73, -128, -42)
closed("Direção", 44.6, -176, -75, -128, -86)
closed("Troféus", 44.6, -176, -75, -84, -42)
closed("Encantamentos", 44.6, 75, 176, -128, -42)
closed("corredor oeste 2º", 44.6, -73, -57, -128, -42)
closed("corredor leste 2º", 44.6, 57, 73, -128, -42)
closed("cozinha", 0.6, 57, 112, -215, -132)
closed("despensa", 0.6, 113, 140, -215, -132)
closed("Galeria dos Fundadores", 22.6, 57, 140, -215, -132)
closed("sala dos professores", 0.6, -176, -96, -38, 9)
closed("enfermaria", 0.6, -176, -96, 11, 58)
closed("quartos", 22.6, -176, -96, -38, 58)
closed("duelos", 0.6, 96, 176, -38, 58)

-- livro e caldeirões apoiados num piso e fora de paredes
local function checkAnchor(name, p)
	local x, y, z = p[1], p[2], p[3]
	local supported = false
	for _, piece in pieces do
		local b = piece.box
		if x >= b.minX and x <= b.maxX and z >= b.minZ and z <= b.maxZ and math.abs(b.maxY - y) <= 0.2 then
			supported = true
		end
		local blocked = x + 1.5 > b.minX and x - 1.5 < b.maxX and z + 1.5 > b.minZ and z - 1.5 < b.maxZ
			and y + 3 > b.minY and y + 0.1 < b.maxY
		assert(not blocked, name .. " está dentro de " .. piece.name)
	end
	assert(supported, name .. " está no ar")
end
checkAnchor("livro", plan.anchors.ignisBook)
assert(#plan.anchors.cauldrons == 2)
for i, p in plan.anchors.cauldrons do
	checkAnchor("caldeirão " .. i, p)
end

-- quem ensina fica de pé num piso, fora de paredes e móveis
for _, id in { "venn", "monteluz", "pena", "celeste", "caio", "dalva", "corvalho" } do
	local spot = plan.anchors.teachers[id]
	assert(spot, "falta o lugar de " .. id)
	checkAnchor(id, { spot.x, spot.y, spot.z })
end

-- Detalhes -------------------------------------------------------------

-- não se cai pelos lados abertos das escadas da Grande Escadaria
for z = -99, -57, 2 do
	local lower = 0.6 + math.ceil((-56 - z) / 2)
	local upper = 22.6 + math.ceil((z + 100) / 2)
	for _, side in { -1, 1 } do
		checkSide("escada de baixo, lado de dentro", lower, { side * 46, z }, { side * 33, z })
		checkSide("escada de cima, lado do vão", upper, { side * 32, z }, { side * 18, z })
		checkSide("escada de cima, lado de fora", upper, { side * 32, z }, { side * 46, z })
	end
end

-- o pedestal do primeiro livro não fica no caminho das portas do 2º andar
do
	local p = plan.anchors.ignisBook
	local withBook = table.clone(pieces)
	table.insert(withBook, { name = "Pedestal", box = Geometry.box(p[1] - 1.5, p[1] + 1.5, p[2], p[2] + 3, p[3] - 1.5, p[3] + 1.5) })
	local ok, message = Walk.check(withBook, { 0, 44.6, -49 }, { { 65, -49 }, { 65, -85 } })
	assert(ok, "caminho para Encantamentos: " .. message)
end

-- as estantes do canto de leitura são sólidas (a câmera não entra nos livros)
for _, x in { -40, 40 } do
	assert(solidAt(x, 44.6 + 3, -43), "estante do canto de leitura sem corpo em x = " .. x)
end

-- a Galeria dos Fundadores tem a maquete da academia no centro
assert(solidAt(99, 22.6 + 1, -170), "falta a mesa da maquete")

-- quem ensina não fica na frente do quadro (o nome taparia o texto)
for id, boardZ in { venn = -107, monteluz = -63, corvalho = -80 } do
	assert(math.abs(plan.anchors.teachers[id].z - boardZ) > 12, id .. " está na frente do quadro")
end

-- Etapa 4 -------------------------------------------------------------

-- Torres do norte: do claustro ou da despensa, sobem-se os dois andares e volta-se
-- pela passarela até o corredor do 2º andar
for _, side in { -1, 1 } do
	local name = if side < 0 then "Torre do Sol" else "Torre da Maré"
	local from = if side < 0 then { -99, 0.6, -210 } else { 106, 0.6, -210 }
	local x = from[1]
	route(name, from, {
		{ x, -222 }, { side * 128, -229 }, { side * 133, -235 }, { side * 140, -235 }, { side * 140, -229 },
		{ side * 160, -229 }, { side * 174.5, -229 }, { side * 174.5, -265 }, { side * 167.5, -265 },
		{ side * 167.5, -229 }, { side * 140, -229 }, { side * 140, -235 }, { side * 128, -235 },
		{ side * 67, -235 }, { side * 67, -136 }, { side * 65, -128 }, { side * 65, -110 },
	}, 44.6)
end

-- Torres do sul: do pátio
for _, side in { -1, 1 } do
	local name = if side < 0 then "Torre do Bosque" else "Torre da Brasa"
	route(name, { side * 40, 0.6, 95 }, {
		{ side * 100, 95 }, { side * 133, 95 }, { side * 140, 95 }, { side * 140, 113 },
		{ side * 160, 113 }, { side * 174.5, 113 }, { side * 174.5, 77 }, { side * 167.5, 77 },
		{ side * 167.5, 113 }, { side * 140, 113 }, { side * 140, 95 }, { side * 128, 95 },
		{ side * 67, 95 }, { side * 67, -36 }, { side * 65, -44 }, { side * 65, -60 },
	}, 44.6)
end

-- Do 1º andar das torres entra-se no dormitório
for _, side in { -1, 1 } do
	route("dormitório norte", { side * 167.5, 22.6, -265 }, { { side * 159, -265 }, { side * 159, -258 }, { side * 143, -258 }, { side * 143, -240 } }, 22.6)
	route("dormitório sul", { side * 167.5, 22.6, 77 }, { { side * 159, 77 }, { side * 159, 83 }, { side * 143, 83 }, { side * 143, 105 } }, 22.6)
end

-- Observatório: do Salão Principal ao terraço, pelas duas portas atrás da mesa
local spiral = {
	{ -8.5, -274.5 }, { 8.5, -274.5 }, { 8.5, -255.5 }, { -8.5, -255.5 },
	{ -8.5, -274.5 }, { 8.5, -274.5 }, { 8.5, -255.5 }, { -8.5, -255.5 },
	{ -8.5, -274.5 }, { 8.5, -274.5 }, { 8.5, -262 }, { 0, -258 },
}
for _, side in { -1, 1 } do
	local waypoints = { { side * 34, -224 }, { side * 34, -244 }, { side * 34, -255 }, { side * 20, -255.5 }, { side * 10, -255.5 }, { -9.5, -255.5 } }
	for _, point in spiral do
		table.insert(waypoints, point)
	end
	route("salão ao terraço do Observatório", { 0, 0.6, -222 }, waypoints, 102.6)
end

do
	-- O vão da espiral é mais largo: pilar estreito em x e lances oeste/leste
	-- com pelo menos 9 studs, para a câmera caber
	local widest = 0
	for _, piece in plan.pieces do
		local b = piece.box
		if piece.name == "PilarCentral" then
			assert(b.maxX - b.minX <= 8, "pilar central largo demais em x: a pista fica apertada")
		elseif piece.name == "EscadaObservatorio" then
			widest = math.max(widest, b.maxX - b.minX, b.maxZ - b.minZ)
		end
	end
	assert(widest >= 9, "nenhum lance da espiral ficou largo: " .. widest)
end

-- Torres: não se cai pelos vãos nem pelos lados das escadas
for _, side in { -1, 1 } do
	for _, zMin in { -270, 72 } do
		local foot, top = zMin + 38, zMin + 8
		for z = top + 1, foot - 1, 2 do
			local lower = 0.6 + math.ceil((foot - z) / (30 / 22))
			local upper = 22.6 + math.ceil((z - top) / (30 / 22))
			checkSide("torre, escada de baixo", lower, { side * 174.5, z }, { side * 164, z })
			checkSide("torre, escada de cima, lado da sala", upper, { side * 167.5, z }, { side * 158, z })
			checkSide("torre, escada de cima, lado de fora", upper, { side * 167.5, z }, { side * 177, z })
			checkSide("torre, vão do 2º andar pela sala", 44.6, { side * 158, z }, { side * 167.5, z })
			checkSide("torre, vão do 2º andar por fora", 44.6, { side * 175, z }, { side * 167.5, z })
		end
		checkSide("torre, vão do 1º andar", 22.6, { side * 174.5, zMin + 41 }, { side * 174.5, zMin + 30 })
		checkSide("torre, vão do 2º andar pela ponta", 44.6, { side * 167.5, zMin + 4 }, { side * 167.5, zMin + 16 })
	end
end

-- Passarelas: nada de cair pelas bordas
for _, side in { -1, 1 } do
	for z = -240, -134, 3 do
		checkSide("passarela norte (trecho ao longo de z)", 44.6, { side * 67, z }, { side * 82, z })
	end
	for x = 76, 132, 3 do
		checkSide("passarela norte até a torre", 44.6, { side * x, -235 }, { side * x, -222 })
		checkSide("passarela norte até a torre", 44.6, { side * x, -235 }, { side * x, -248 })
		checkSide("passarela sul até a torre", 44.6, { side * x, 95 }, { side * x, 82 })
		checkSide("passarela sul até a torre", 44.6, { side * x, 95 }, { side * x, 108 })
	end
	for z = -36, 98, 3 do
		checkSide("passarela sul sobre o pátio, lado de fora", 44.6, { side * 67, z }, { side * 80, z })
		checkSide("passarela sul sobre o pátio, lado de dentro", 44.6, { side * 67, z }, { side * 54, z })
	end
end

-- Terraço do Observatório
checkSide("terraço, vão da escada pelo sul", 102.6, { 0, -258 }, { 0, -276 })
checkSide("terraço, vão da escada pelo oeste", 102.6, { -10, -274.5 }, { 2, -274.5 })
for x = -13, 13, 4 do
	checkSide("terraço, borda sul", 102.6, { x, -256 }, { x, -244 })
end
for z = -268, -253, 4 do
	checkSide("terraço, borda oeste", 102.6, { -10, z }, { -20, z })
	checkSide("terraço, borda leste", 102.6, { 10, z }, { 20, z })
end

-- Salas novas fechadas
for _, side in { -1, 1 } do
	for _, zMin in { -270, 72 } do
		local minX, maxX = math.min(side * 136, side * 178), math.max(side * 136, side * 178)
		for _, floor in { 0.6, 22.6, 44.6 } do
			closed("torre " .. side .. " " .. zMin .. " piso " .. floor, floor, minX, maxX, zMin + 2, zMin + 44)
		end
	end
	closed("sala ao lado do Observatório", 2.6, math.min(side * 15, side * 43), math.max(side * 15, side * 43), -278, -250)
end
closed("escada do Observatório", 2.6, -13, 13, -278, -252)

-- Etapa 5 -------------------------------------------------------------

local C = -21.4 -- piso do subsolo

-- Grande Escadaria -> vestíbulo -> corredor -> laboratório, ida e volta
route("saguão ao laboratório", { 0, 0.6, -60 }, {
	{ 32, -70 }, { 32, -76 }, { 32, -101 }, { 32, -114 }, { 90, -114 }, { 90, -95 }, { 90, -80 },
}, C)
route("laboratório ao saguão", { 90, C, -80 }, { { 90, -114 }, { 32, -114 }, { 32, -101 }, { 32, -74 }, { 0, -60 } }, 0.6)
route("corredor ao depósito", { 90, C, -114 }, { { 139, -114 }, { 139, -90 }, { 139, -60 } }, C)
route("laboratório ao depósito", { 90, C, -80 }, { { 91, -60 }, { 135, -60 } }, C)
route("corredor à adega", { 90, C, -114 }, {
	{ 131, -114 }, { 131, -156 }, { 133, -165 }, { 133, -190 }, { 133, -209 }, { 108, -209 }, { 108, -158 }, { 80, -158 },
}, C)
route("despensa à adega", { 65, 0.6, -145 }, {
	{ 105, -145 }, { 121, -150 }, { 121, -176 }, { 121, -205 }, { 121, -209 }, { 108, -209 }, { 108, -190 },
}, C)
route("adega à despensa", { 108, C, -209 }, { { 121, -209 }, { 121, -204 }, { 121, -176 }, { 121, -168 } }, 0.6)

-- passagem secreta: da adega até a saída perto do píer, ida e volta
route("adega à saída do lago", { 133, C, -189 }, { { 201, -189 }, { 201, 153 }, { 209, 153 }, { 236, 153 }, { 239, 153 } }, 0.6)
route("saída do lago à adega", { 239, 0.6, 153 }, { { 234, 153 }, { 201, 153 }, { 201, -189 }, { 133, -189 } }, C)

-- a sala trancada não abre
do
	local ok, message = Walk.check(pieces, { 105, C, -114 }, { { 105, -134 } })
	assert(not ok and string.find(message, "Grade"), "a sala trancada deveria estar fechada pela grade: " .. message)
end

-- os vãos novos do térreo estão mesmo abertos e têm guarda-corpo
assert(not solidAt(32, 0, -88), "o piso cobre o vão do saguão")
assert(not solidAt(121, 0, -190), "o piso cobre o vão da despensa")
for z = -98, -78, 2 do
	checkSide("vão do saguão, lado oeste", 0.6, { 18, z }, { 32, z })
end
for x = 27, 37, 2 do
	checkSide("vão do saguão, lado norte", 0.6, { x, -108 }, { x, -92 })
end
for z = -202, -180, 2 do
	checkSide("vão da despensa, lado leste", 0.6, { 133, z }, { 121, z })
end
for x = 116, 126, 2 do
	checkSide("vão da despensa, lado norte", 0.6, { x, -209 }, { x, -196 })
end
for x = 210, 232, 2 do
	checkSide("poço da saída, lado norte", 0.6, { x, 142 }, { x, 153 })
	checkSide("poço da saída, lado sul", 0.6, { x, 163 }, { x, 153 })
end
for z = 148, 158, 2 do
	checkSide("poço da saída, lado oeste", 0.6, { 205.5, z }, { 216, z })
end

-- salas do subsolo fechadas
closed("vestíbulo do subsolo", C, 14, 56, -126, -76)
closed("corredor do subsolo", C, 58, 152, -122, -106)
closed("laboratório", C, 58, 124, -104, -42)
closed("depósito", C, 126, 170, -104, -42)
closed("sala trancada", C, 92, 118, -144, -124)
closed("galeria da adega", C, 124, 138, -148, -124)
closed("adega", C, 62, 138, -214, -150)

-- a passagem é fechada dos lados e por cima
do
	local function reaches(x, y, z, dx, dz)
		for step = 0, 40 do
			if solidAt(x + dx * step * 0.25, y, z + dz * step * 0.25) then
				return
			end
		end
		error(string.format("passagem sem parede a partir de (%.1f, %.1f, %.1f) para (%d, %d)", x, y, z, dx, dz))
	end
	local function covered(x, z)
		assert(solidAt(x, C + 12.5, z), string.format("passagem sem teto em (%.1f, %.1f)", x, z))
	end
	for x = 141, 192, 3 do
		reaches(x, C + 8, -189, 0, -1)
		reaches(x, C + 8, -189, 0, 1)
		covered(x, -189)
	end
	for z = -179, 143, 3 do
		reaches(201, C + 8, z, -1, 0)
		reaches(201, C + 8, z, 1, 0)
		covered(201, z)
	end
	reaches(201, C + 8, -189, 1, 0)
	reaches(201, C + 8, 153, -1, 0)
	reaches(201, C + 8, 153, 0, 1)
	for x = 209, 233, 3 do
		reaches(x, -0.2, 153, 0, -1)
		reaches(x, -0.2, 153, 0, 1)
	end
end

-- terreno: o que é retirado cobre a passagem, respeita a grade de 4 e não deixa
-- fresta aberta na grama
do
	local function carved(x, y, z)
		for _, b in plan.carves do
			if x >= b.minX and x <= b.maxX and y >= b.minY and y <= b.maxY and z >= b.minZ and z <= b.maxZ then
				return true
			end
		end
		-- sob o castelo o terreno já sai todo (NatureBuilder)
		return x > -176 and x < 176 and z > -248 and z < 116 and y < 0
	end
	for _, y in { C - 1, C + 1, C + 11 } do
		for x = 141, 207, 3 do
			assert(carved(x, y, -189), string.format("terreno dentro da passagem em (%d, %.1f)", x, y))
		end
		for z = -189, 159, 3 do
			assert(carved(201, y, z), string.format("terreno dentro da passagem em z = %d", z))
		end
	end
	for x = 209, 233, 3 do
		for _, y in { -10, -1, 2 } do
			assert(carved(x, y, 153), string.format("terreno dentro do poço em (%d, %.1f)", x, y))
		end
	end
	-- o terreno liso avança até 2 studs para fora do voxel que fica: atrás de cada
	-- face que o jogador vê ele precisa sair com essa folga
	local SLACK, top = 2.2, Cellar.PassageTop
	local function slack(face, x, y, z)
		assert(carved(x, y, z), string.format("terreno avança sobre %s em (%.1f, %.1f, %.1f)", face, x, y, z))
	end
	for x = 178, 190, 4 do
		slack("o teto", x, top + SLACK, -189)
		slack("a parede sul", x, -15, -196 - SLACK)
		slack("a parede norte", x, -15, -182 + SLACK)
		slack("o piso", x, C - SLACK, -189)
	end
	for z = -171, 141, 12 do
		for x = 196, 206, 5 do
			slack("o teto", x, top + SLACK, z)
			slack("o piso", x, C - SLACK, z)
		end
		slack("a parede oeste", 194 - SLACK, -15, z)
		slack("a parede leste", 208 + SLACK, -15, z)
	end
	for _, y in { -7, -4, -1 } do
		for z = 147, 159, 6 do
			slack("o muro oeste do poço", 208 - SLACK, y, z)
		end
		for x = 210, 230, 5 do
			slack("o muro norte do poço", x, y, 146 - SLACK)
			slack("o muro sul do poço", x, y, 160 + SLACK)
		end
	end
	assert(#plan.carves > 0)
	for _, b in plan.carves do
		for _, value in { b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ } do
			assert(value % 4 == 0, "terreno retirado fora da grade: " .. value)
		end
		if b.maxY > -8 then
			for x = b.minX + 0.5, b.maxX, 1 do
				for z = b.minZ + 0.5, b.maxZ, 1 do
					local opening = x > 208 and x < 234 and z > 146 and z < 160
					local lidded = false
					for _, piece in pieces do
						local p = piece.box
						if x >= p.minX and x <= p.maxX and z >= p.minZ and z <= p.maxZ and p.maxY >= 0.6 - 1e-6 then
							lidded = true
							break
						end
					end
					assert(opening or lidded, string.format("fresta na grama em (%.1f, %.1f)", x, z))
				end
			end
		end
	end
end

for i, p in plan.anchors.cauldrons do
	assert(math.abs(p[2] - (C + 0.1)) < 0.01, "caldeirão " .. i .. " fora do laboratório")
end

-- estantes: cada uma diz em que faces vão os livros
assert(#plan.shelves >= 15, "poucas estantes")
for _, shelf in plan.shelves do
	assert(#shelf.faces > 0, "estante sem face")
	for _, face in shelf.faces do
		assert(face == "minX" or face == "maxX" or face == "minZ" or face == "maxZ", "face desconhecida: " .. face)
	end
end

-- peças sem tamanho viram erro no Roblox
for _, piece in pieces do
	local b = piece.box
	assert(b.maxX > b.minX and b.maxY > b.minY and b.maxZ > b.minZ, "peça vazia: " .. piece.name)
	assert(b.maxX - b.minX <= 2048 and b.maxZ - b.minZ <= 2048, "peça grande demais: " .. piece.name)
	assert(piece.style, "peça sem estilo: " .. piece.name)
end

print("castle: OK (" .. #pieces .. " peças)")
