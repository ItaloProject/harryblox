--// As regiões em volta do castelo também precisam ser percorríveis a pé
local Geometry = require("../src/server/castle/Geometry")
local Walk = require("./walk")

local Layout = require("../src/server/castle/Layout")
local Grounds = require("../src/server/castle/Grounds")
local Upper = require("../src/server/castle/Upper")
local Towers = require("../src/server/castle/Towers")
local Cellar = require("../src/server/castle/Cellar")
local castle = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })

local Map = require("../src/server/regions/Map")
local Gorge = require("../src/server/regions/Gorge")
local Village = require("../src/server/regions/Village")
local Tunnel = require("../src/server/regions/Tunnel")
local Lakeside = require("../src/server/regions/Lakeside")
local Gardens = require("../src/server/regions/Gardens")
local Woods = require("../src/server/regions/Woods")
local Peaks = require("../src/server/regions/Peaks")
local plan = Map.build(Geometry, { Gorge, Village, Tunnel, Lakeside, Gardens, Woods, Peaks })

-- Chão do mundo para o simulador: o mesmo terreno, com os mesmos buracos
local holes = {
	{ minX = -180, maxX = 180, minZ = -250, maxZ = 120 }, -- piso do castelo
	{ minX = 208, maxX = 234, minZ = 146, maxZ = 160 }, -- poço da passagem secreta
}
for _, hole in plan.holes do
	table.insert(holes, hole)
end
local pieces = {}
for _, list in { castle.pieces, plan.pieces } do
	for _, piece in list do
		table.insert(pieces, piece)
	end
end
for _, box in Geometry.floor({ minX = -1024, maxX = 1024, minY = -2, maxY = 0, minZ = -1024, maxZ = 1024 }, holes) do
	table.insert(pieces, { name = "Chao", box = box })
end

local function route(name, start, waypoints, finalY)
	local ok, message, y = Walk.check(pieces, start, waypoints)
	assert(ok, name .. ": " .. message)
	assert(math.abs(y - finalY) < 0.01, name .. ": terminou na altura " .. y .. ", esperado " .. finalY)
end

-- atravessar de lado só pode dar em chão ou em obstáculo, nunca em queda
local function checkSide(name, y, from, to)
	local ok, message = Walk.check(pieces, { from[1], y, from[2] }, { to })
	assert(ok or not string.find(message, "buraco"), string.format("%s: sem proteção em (%s, %s) (%s)", name, from[1], from[2], message))
end

local function insideHole(x, z, margin)
	for _, hole in plan.holes do
		if x > hole.minX - margin and x < hole.maxX + margin and z > hole.minZ - margin and z < hole.maxZ + margin then
			return true
		end
	end
	return false
end

-- Terreno -------------------------------------------------------------

for _, op in plan.terrain do
	if op.kind == "box" and op.material == "Air" then
		for _, value in { op.minX, op.maxX, op.minY, op.maxY, op.minZ, op.maxZ } do
			assert(value % 4 == 0, "terreno retirado fora da grade: " .. value)
		end
	end
end

-- o caminho pintado preenche blocos de 8: nenhum pode refazer um buraco
assert(#plan.paths >= 6, "faltam caminhos")
for _, path in plan.paths do
	local a, b = path[1], path[2]
	local length = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
	for step = 0, math.ceil(length / 3) do
		local t = math.min(step * 3 / length, 1)
		local x = math.round((a[1] + (b[1] - a[1]) * t) / 4) * 4
		local z = math.round((a[2] + (b[2] - a[2]) * t) / 4) * 4
		for _, corner in { { -3.9, -3.9 }, { 3.9, -3.9 }, { -3.9, 3.9 }, { 3.9, 3.9 } } do
			assert(not insideHole(x + corner[1], z + corner[2], 0), string.format("caminho sobre um buraco em (%d, %d)", x, z))
		end
	end
end

-- Desfiladeiro e Ponte Velha ------------------------------------------

route("portão até além da ponte", { 0, 0.6, 145 }, { { 0, 190 }, { 0, 260 }, { 0, 276 }, { 0, 344 }, { 0, 370 } }, 0)
route("volta pela ponte", { 0, 0, 370 }, { { 0, 344 }, { 0, 276 }, { 0, 190 }, { 0, 145 } }, 0.6)

-- quem cai no desfiladeiro volta pela escada
route("fundo do desfiladeiro ao chão", { -60, -40, 300 }, {
	{ -20, 311 }, { 20, 311 }, { 30, 300 }, { 36, 287 }, { 103, 287 }, { 105, 278 }, { 105, 266 },
}, 0)

for z = 284, 336, 4 do
	checkSide("ponte, lado oeste", 0.6, { 0, z }, { -16, z })
	checkSide("ponte, lado leste", 0.6, { 0, z }, { 16, z })
end
-- junto à ponte, uma mureta segura quem chega perto da beira
for _, x in { -36, -20, -12, 12, 20, 36 } do
	checkSide("beira norte", 0, { x, 270 }, { x, 292 })
	checkSide("beira sul", 0, { x, 350 }, { x, 328 })
end
-- a escada do desfiladeiro tem proteção do lado aberto
for x = 44, 98, 4 do
	local y = -40 + (x - 40) / 60 * 40.6
	checkSide("escada do desfiladeiro", y + 0.4, { x, 287 }, { x, 298 })
end

checkSide("patamar do desfiladeiro, sul", 0.6, { 105, 287 }, { 105, 300 })
checkSide("patamar do desfiladeiro, leste", 0.6, { 105, 287 }, { 120, 287 })

do
	local floorTop, carveBottom = nil, nil
	for _, piece in plan.pieces do
		if piece.name == "LeitoDoDesfiladeiro" then
			floorTop = piece.box.maxY
		end
		if piece.name == "EscadaDoDesfiladeiro" then
			assert(piece.box.minZ >= 282.5, "escada encostada demais na rocha")
		end
	end
	for _, op in plan.terrain do
		if op.kind == "box" and op.material == "Air" and op.maxZ == 340 then
			carveBottom = op.minY
		end
	end
	assert(floorTop and carveBottom and floorTop - carveBottom >= 4, "o terreno apareceria sobre o leito")
end

local function solidAt(x, y, z)
	for _, piece in pieces do
		local b = piece.box
		if x > b.minX and x < b.maxX and y > b.minY and y < b.maxY and z > b.minZ and z < b.maxZ then
			return piece.name
		end
	end
	return nil
end

local function within(zones, x, z)
	for _, zone in zones do
		if x > zone.minX and x < zone.maxX and z > zone.minZ and z < zone.maxZ then
			return true
		end
	end
	return false
end

-- de dentro de uma construção só se sai pela porta
local function closed(name, y, x, z, doorDx, doorDz)
	for _, dir in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		if dir[1] ~= doorDx or dir[2] ~= doorDz then
			local ok = Walk.check(pieces, { x, y, z }, { { x + dir[1] * 60, z + dir[2] * 60 } })
			assert(not ok, string.format("%s: dá para atravessar a parede na direção (%d, %d)", name, dir[1], dir[2]))
		end
	end
end

-- Vila do Candeeiro ---------------------------------------------------

route("ponte à praça", { 0, 0, 370 }, { { 0, 395 }, { 0, 440 }, { 12, 470 }, { 0, 500 } }, 0)
route("ateliê de varinhas", { 0, 0, 411 }, { { -18, 411 }, { -30, 411 } }, 0.6)
route("livraria", { 0, 0, 411 }, { { 18, 411 }, { 30, 411 } }, 0.6)
route("boticário", { 0, 0, 509 }, { { -18, 509 }, { -30, 509 } }, 0.6)
route("doceria", { 0, 0, 509 }, { { 18, 509 }, { 30, 509 } }, 0.6)
route("estalagem", { 0, 0, 500 }, { { 0, 540 }, { 0, 562 } }, 0.6)
route("rua de través, até o fim", { 0, 0, 500 }, { { 12, 478 }, { 30, 470 }, { 122, 470 } }, 0)

closed("ateliê", 0.6, -30, 411, 1, 0)
closed("livraria", 0.6, 30, 411, -1, 0)
closed("boticário", 0.6, -30, 509, 1, 0)
closed("doceria", 0.6, 30, 509, -1, 0)
closed("estalagem", 0.6, 0, 562, 0, -1)

do
	local ok, message = Walk.check(pieces, { -60, 0, 408 }, { { -84, 408 } })
	assert(not ok and string.find(message, "Casa"), "as casas fechadas não deveriam deixar entrar: " .. message)
	for _, point in { { 0, 370 }, { -30, 411 }, { 30, 509 }, { 0, 562 }, { 120, 470 }, { -84, 408 } } do
		assert(within(plan.safeZones, point[1], point[2]), string.format("vila sem proteção em (%d, %d)", point[1], point[2]))
		assert(within(plan.noTrees, point[1], point[2]), string.format("árvores na vila em (%d, %d)", point[1], point[2]))
	end
end

-- Lago Espelhado ------------------------------------------------------

route("do castelo ao ancoradouro", { 0, 0, 190 }, { { 150, 205 }, { 258, 167 }, { 272, 160 } }, 1)
route("saída da passagem ao fim do píer", { 239, 0.6, 153 }, { { 250, 157 }, { 266, 160 }, { 336, 160 } }, 1)
route("píer à casa de barcos", { 300, 1, 160 }, { { 290, 140 }, { 274, 128 }, { 274, 108 } }, 1)
route("ancoradouro ao segundo píer", { 290, 1, 150 }, { { 270, 168 }, { 270, 200 }, { 334, 200 } }, 1)
closed("casa de barcos", 1, 274, 108, 0, 1)

-- A água termina em 0. Casco (0,4 de espessura) abaixo disso aparece cheio d'água
assert(Lakeside.BoatHeight and Lakeside.BoatHeight >= 0.1, "barcos afundados: a água aparece por dentro")
assert(Lakeside.BoatHeight <= 0.25, "barcos no ar")

do
	local book = plan.anchors.books.glacioBook
	assert(book, "falta o lugar do livro do píer")
	local ok, _, y = Walk.check(pieces, { book[1], book[2], book[3] }, { { book[1], book[3] } })
	assert(ok and math.abs(y - book[2]) < 0.01, "o livro do píer não está apoiado")
	local water = false
	for _, op in plan.terrain do
		water = water or (op.kind == "cylinder" and op.material == "Water" and op.radius >= 130)
	end
	assert(water, "o lago não cresceu")
end

-- Estufas -------------------------------------------------------------

route("caminho até a primeira estufa", { -160, 0, 205 }, { { -204, 214 }, { -292, 214 }, { -292, 222 }, { -292, 240 }, { -288, 249 } }, 0.6)
route("segunda estufa", { -204, 0, 214 }, { { -236, 214 }, { -236, 240 } }, 0.6)
route("hortas", { -204, 0, 214 }, { { -212, 222 }, { -212, 262 } }, 0)
closed("primeira estufa", 0.6, -292, 242, 0, -1)
closed("segunda estufa", 0.6, -236, 242, 0, -1)
do
	local spot = plan.anchors.teachers.sarca
	assert(spot, "falta o lugar do Prof. Sarça")
	assert(math.abs(spot.y - 0.6) < 0.01 and not solidAt(spot.x, spot.y + 3, spot.z), "Prof. Sarça sem espaço")
	for _, point in { { -292, 242 }, { -236, 242 }, { -196, 240 }, { spot.x, spot.z } } do
		assert(within(plan.safeZones, point[1], point[2]), "estufas sem proteção")
		assert(within(plan.noTrees, point[1], point[2]), "árvores nas estufas")
	end
end

-- Bosque Sussurrante --------------------------------------------------

route("caminho pelo arco até as runas", { -300, 0, 140 }, { { -380, 100 }, { -412, 84 } }, 0)
route("das runas à torre caída", { -426, 0, 74 }, { { -448, 60 }, { -462, 18 }, { -478, 18 }, { -489, 18 } }, 0.6)
closed("torre caída", 0.6, -489, 18, 1, 0)
assert(plan.clearing and plan.anchors.books.repeloBook, "faltam as ruínas na planta")
assert(within(plan.noTrees, -489, 18), "árvores dentro da torre caída")

-- Picos de Geada ------------------------------------------------------

local climb = {
	{ -300, -320 }, { -200, -480 }, { -40, -640 }, { 80, -690 }, { 78, -713 },
	{ 8, -713 }, { 8, -735 }, { 76, -735 }, { 76, -749 }, { 0, -749 }, { 0, -812 },
}
route("do bosque ao fundo da caverna", { -300, 0, 140 }, climb, 36)
do
	local back = {}
	for i = #climb - 1, 1, -1 do
		table.insert(back, climb[i])
	end
	table.insert(back, { -300, 140 })
	route("da caverna de volta", { 0, 36, -812 }, back, 0)
end

do
	-- As rampas não podem ser um muro maciço: degrau fino sobre pilares com vãos
	local pillars, steps = 0, 0
	for _, piece in plan.pieces do
		local b = piece.box
		if piece.name == "EscadaDosPicos" or piece.name == "PatamarDoPico" then
			steps += 1
			assert(b.maxY - b.minY <= 2, piece.name .. " maciço até o chão (" .. (b.maxY - b.minY) .. " studs)")
		elseif piece.name == "PilarDosPicos" then
			pillars += 1
			assert(b.minY <= -1 and b.maxY > b.minY + 1, "pilar sem apoio ou sem altura")
		end
	end
	assert(steps >= 30, "faltam degraus: " .. steps)
	assert(pillars >= 8, "faltam pilares sob as rampas: " .. pillars)
	-- Entre dois pilares da primeira rampa tem de haver vão livre até o chão
	local function pillarAt(x, z)
		for _, piece in plan.pieces do
			local b = piece.box
			if piece.name == "PilarDosPicos" and x >= b.minX and x <= b.maxX and z >= b.minZ and z <= b.maxZ then
				return true
			end
		end
		return false
	end
	assert(pillarAt(42, -713), "esperava pilar no meio da primeira rampa")
	assert(not pillarAt(38, -713), "a primeira rampa não tem vão entre pilares")
	assert(pillarAt(42, -735), "esperava pilar no meio da segunda rampa")
	assert(not pillarAt(38, -735), "a segunda rampa não tem vão entre pilares")
end

for x = 18, 66, 6 do
	local low = (70 - x) / 56 * 18 + 0.4
	checkSide("primeira rampa, sul", low, { x, -713 }, { x, -700 })
	checkSide("primeira rampa, norte", low, { x, -713 }, { x, -724 })
	checkSide("segunda rampa, sul", 18 + (x - 14) / 56 * 18 + 0.4, { x, -735 }, { x, -722 })
end
for x = -14, 64, 6 do
	checkSide("saliência, sul", 36, { x, -749 }, { x, -726 })
end
checkSide("saliência, oeste", 36, { 0, -749 }, { -34, -749 })
checkSide("saliência, leste", 36, { 70, -749 }, { 94, -749 })
checkSide("patamar, oeste", 18, { 8, -724 }, { -6, -724 })
checkSide("patamar, leste", 18, { 8, -724 }, { 24, -724 })
checkSide("patamar, sul", 18, { 8, -713 }, { 8, -700 })
checkSide("patamar de cima, sul", 36, { 76, -735 }, { 76, -720 })
checkSide("patamar de cima, leste", 36, { 76, -735 }, { 92, -735 })

do
	local cave, mountain = nil, nil
	for _, op in plan.terrain do
		if op.kind == "box" and op.material == "Air" and op.minY > 0 then
			cave = op
		elseif op.kind == "box" and op.material == "Rock" and op.maxY > 40 then
			mountain = op
		end
	end
	assert(cave and mountain, "faltam a montanha e a caverna")
	assert(mountain.minX < cave.minX - 8 and mountain.maxX > cave.maxX + 8 and mountain.maxY > cave.maxY + 8,
		"a caverna fica sem paredes de rocha")
	for _, piece in plan.pieces do
		local b = piece.box
		if piece.name == "PisoDaCaverna" then
			assert(b.maxY - cave.minY >= 4 and b.minX >= cave.minX and b.maxX <= cave.maxX, "o terreno apareceria no piso da caverna")
		elseif piece.name == "EscadaDosPicos" or piece.name == "PatamarDoPico" or piece.name == "Saliencia" then
			assert(b.minZ >= -758, piece.name .. " enterrado na montanha")
		end
	end
end

do
	-- A montanha precisa de crista irregular perto da frente, senão parece um caixote
	local count, low, high = 0, math.huge, -math.huge
	for _, mound in Peaks.Mounds do
		local x, y, z, radius = mound[2], mound[3], mound[4], mound[5]
		if y + radius > 80 and z + radius >= -775 then
			count += 1
			low, high = math.min(low, x), math.max(high, x)
		end
		-- sem cobrir a escada nem a saliência
		if x + radius > -24 and x - radius < 86 then
			assert(z + radius <= -760, string.format("rocha sobre a trilha em (%d, %d)", x, z))
		end
	end
	assert(count >= 4 and high - low >= 90, "a montanha tem o topo reto na frente")
end

do
	-- Sob a saliência vai rocha de terreno, não um paredão liso de peça
	local ledge, under = nil, false
	for _, piece in plan.pieces do
		if piece.name == "Saliencia" then
			ledge = piece.box
		end
	end
	assert(ledge and ledge.minY >= 30, "a saliência é um paredão liso até o chão")
	for _, op in plan.terrain do
		if op.kind == "box" and op.material == "Rock" and op.minX <= ledge.minX and op.maxX >= ledge.maxX
			and op.maxZ >= ledge.maxZ - 6 and op.maxY >= 24 then
			under = true
			-- o terreno liso avança 2 studs: não pode atravessar o piso nem a face
			assert(op.maxY <= ledge.minY - 2.2 and op.maxZ <= ledge.maxZ - 2.2, "a rocha apareceria em cima da saliência")
		end
	end
	assert(under, "a saliência ficou no ar")
end

-- Mapa: nada das regiões invade o castelo
for _, piece in plan.pieces do
	local b = piece.box
	assert(not (b.minX < 180 and b.maxX > -180 and b.minZ < 150 and b.maxZ > -280), piece.name .. " dentro do castelo")
end

-- caldeirões apoiados e com espaço
assert(#plan.anchors.cauldrons >= 3, "faltam os caldeirões da vila, do lago e das ruínas")
for _, p in plan.anchors.cauldrons do
	assert(not solidAt(p[1], p[2] + 1.5, p[3]), "caldeirão dentro de uma peça")
	local ok, _, y = Walk.check(pieces, { p[1], p[2], p[3] }, { { p[1], p[3] } })
	assert(ok and math.abs(y - p[2]) < 0.2, "caldeirão sem chão")
end

print("regions: OK (" .. #plan.pieces .. " peças)")
