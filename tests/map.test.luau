--// Testes do Mapa do Aprendiz. Rodar: bash tests/run.sh
local Geometry = require("../src/server/castle/Geometry")
local Layout = require("../src/server/castle/Layout")
local Grounds = require("../src/server/castle/Grounds")
local Upper = require("../src/server/castle/Upper")
local Towers = require("../src/server/castle/Towers")
local Cellar = require("../src/server/castle/Cellar")
local Map = require("../src/server/regions/Map")
local Gorge = require("../src/server/regions/Gorge")
local Village = require("../src/server/regions/Village")
local Tunnel = require("../src/server/regions/Tunnel")
local Lakeside = require("../src/server/regions/Lakeside")
local Gardens = require("../src/server/regions/Gardens")
local Woods = require("../src/server/regions/Woods")
local Peaks = require("../src/server/regions/Peaks")
local MapData = require("../src/shared/MapData")
local MapDraw = require("../src/server/MapDraw")(MapData)

local castle = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })
local plan = Map.build(Geometry, { Gorge, Village, Tunnel, Lakeside, Gardens, Woods, Peaks })
local pieces, doors = {}, {}
for _, source in { castle, plan } do
	for _, piece in source.pieces do
		table.insert(pieces, piece)
	end
	for _, door in source.doors do
		table.insert(doors, door)
	end
end

-- Cada destino tem chão sob os pés e espaço para o corpo
local function standable(place)
	local floor = place.y <= 1.2 and place.y >= -1.2 -- chão do mapa
	for _, piece in pieces do
		local b = piece.box
		if place.x > b.minX and place.x < b.maxX and place.z > b.minZ and place.z < b.maxZ and math.abs(b.maxY - place.y) <= 1.3 then
			floor = true
		end
		if place.x + 1 > b.minX and place.x - 1 < b.maxX and place.z + 1 > b.minZ and place.z - 1 < b.maxZ and place.y + 7 > b.minY and place.y + 1.4 < b.maxY then
			return false, "dentro de " .. piece.name
		end
	end
	return floor, "sem chão"
end
local ids = {}
for _, place in MapData.Places do
	assert(not ids[place.id], "destino repetido: " .. place.id)
	ids[place.id] = true
	local ok, why = standable(place)
	assert(ok, place.name .. ": " .. why)
	if place.floor ~= "mundo" then
		assert(MapData.floorOf(place.x, place.y, place.z) == place.floor, place.name .. ": andar errado")
	end
	if place.secret then
		assert(MapData.secretAt(place.x, place.y + 3, place.z) == place.secret, place.name .. ": fora do segredo")
	end
end
assert(#MapData.Places >= 28, "poucos destinos: " .. #MapData.Places)

assert(MapData.floorOf(0, 0.6, 60) == "terreo" and MapData.floorOf(0, -21.4, 60) == "subsolo")
assert(MapData.floorOf(0, 22.6, -90) == "primeiro" and MapData.floorOf(0, 44.6, -90) == "segundo")
assert(MapData.floorOf(0, 0.6, 470) == "mundo" and MapData.floorOf(0, -18, 400) == "subsolo")

assert(MapData.secretAt(0, -18, 60) == "tunel" and MapData.secretAt(0, 3, 60) == nil, "o pátio não é segredo")
assert(MapData.secretAt(0, -18, 176) == "gruta" and MapData.secretAt(201, -18, 0) == "lago")
assert(MapData.secretAt(48, -18, -95) == nil, "o vestíbulo não é segredo")

local function names(found)
	local set = {}
	for _, place in MapData.visiblePlaces(found) do
		set[place.id] = true
	end
	return set
end
assert(not names({}).tunel and not names({}).gruta and not names({}).lago, "segredo aparecendo antes da hora")
assert(names({ gruta = true }).gruta and not names({ gruta = true }).tunel, "só o descoberto aparece")

local clean = MapData.clean({ "tunel", "inventado", 7 })
assert(clean.tunel and not clean.inventado, "só segredos conhecidos voltam do salvamento")
assert(MapData.clean(nil) and next(MapData.clean(nil)) == nil, "salvamento antigo, sem segredos")
assert(table.concat(MapData.list({ tunel = true, gruta = true }), ",") == "gruta,tunel")

-- Plantas ----------------------------------------------------------------
local world = { pieces = pieces, doors = doors, paths = plan.paths, terrain = plan.terrain }
local function kinds(drawing)
	local count = {}
	for _, r in drawing.rects do
		count[r.k] = (count[r.k] or 0) + 1
		local b = drawing.bounds
		assert(r.x0 >= b.minX - 0.01 and r.x1 <= b.maxX + 0.01 and r.z0 >= b.minZ - 0.01 and r.z1 <= b.maxZ + 0.01, "traço fora da planta")
	end
	return count
end
for _, id in { "terreo", "primeiro", "segundo", "subsolo" } do
	local drawing = MapDraw.build(id, world, {})
	local count = kinds(drawing)
	assert((count.parede or 0) > 15, id .. ": faltam paredes")
	assert((count.escada or 0) > 0, id .. ": faltam escadas")
	assert(#drawing.rects <= 800, id .. ": traços demais para o celular: " .. #drawing.rects)
end
assert(kinds(MapDraw.build("terreo", world, {})).porta > 10, "faltam portas no térreo")

local function inside(drawing, id)
	local n = 0
	for _, r in drawing.rects do
		if not r.cover and MapData.secretAt((r.x0 + r.x1) / 2, -18.4, (r.z0 + r.z1) / 2) == id then
			n += 1
		end
	end
	return n
end
local hidden, shown = MapDraw.build("subsolo", world, {}), MapDraw.build("subsolo", world, { tunel = true })
assert(inside(hidden, "tunel") == 0 and inside(hidden, "gruta") == 0 and inside(hidden, "lago") == 0, "o mapa entrega um segredo")
assert(inside(shown, "tunel") > 5 and inside(shown, "gruta") == 0, "o túnel descoberto aparece")
assert(hidden.bounds.maxZ < shown.bounds.maxZ, "a planta cresce com o túnel")

local outdoors = MapDraw.build("mundo", world, {})
local count = kinds(outdoors)
assert((count.parede or 0) > 20 and (count.vazio or 0) >= 1, "faltam construções ou o desfiladeiro")
assert(#outdoors.circles >= 1 and #outdoors.lines >= 6, "faltam o lago ou os caminhos")
assert(#outdoors.rects <= 800, "mundo com traços demais: " .. #outdoors.rects)


-- Tipos de lugar ------------------------------------------------------------
for _, place in MapData.Places do
	assert(MapData.kind(place.kind), place.name .. ": tipo desconhecido " .. tostring(place.kind))
	assert(place.priority and place.priority >= 1 and place.priority <= 3, place.name .. ": sem prioridade de nome")
	assert((place.kind == "ordem") == (place.order ~= nil), place.name .. ": só as torres têm Ordem")
	assert((place.kind == "secreto") == (place.secret ~= nil), place.name .. ": segredo e tipo não combinam")
	assert((place.kind == "mundo") == (place.floor == "mundo"), place.name .. ": tipo do mundo errado")
end

-- Salas coloridas -----------------------------------------------------------
local everything = { gruta = true, tunel = true, lago = true }
local function roomAt(drawing, x, z)
	for _, r in drawing.rooms do
		if x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1 then
			return r
		end
	end
	return nil
end
for _, id in { "terreo", "primeiro", "segundo", "subsolo" } do
	local drawing = MapDraw.build(id, world, everything)
	assert(#drawing.rooms >= 3 and #drawing.rooms <= 300, id .. ": quantidade de salas fora do esperado: " .. #drawing.rooms)
	local b = drawing.bounds
	for _, r in drawing.rooms do
		assert(r.x1 > r.x0 and r.z1 > r.z0, id .. ": sala vazia")
		assert(r.x0 >= b.minX - 0.01 and r.x1 <= b.maxX + 0.01 and r.z0 >= b.minZ - 0.01 and r.z1 <= b.maxZ + 0.01, id .. ": sala fora da planta")
		assert(MapData.kind(r.k), id .. ": sala de tipo desconhecido " .. tostring(r.k))
	end
	for _, place in MapData.visiblePlaces(everything) do
		if place.floor == id then
			local room = roomAt(drawing, place.x, place.z)
			assert(room, place.name .. ": o destino não caiu numa sala")
			assert(room.k == place.kind, place.name .. ": sala do tipo " .. room.k .. ", esperado " .. place.kind)
			assert(room.order == place.order, place.name .. ": Ordem da sala errada")
		end
	end
end
-- salas se sobrepõem? cada ponto pertence a uma só (as células de uma região não se repetem)
for _, id in { "terreo", "subsolo" } do
	local rooms = MapDraw.build(id, world, everything).rooms
	for i = 1, #rooms do
		for j = i + 1, #rooms do
			local a, c = rooms[i], rooms[j]
			assert(a.x1 <= c.x0 + 0.01 or c.x1 <= a.x0 + 0.01 or a.z1 <= c.z0 + 0.01 or c.z1 <= a.z0 + 0.01, id .. ": salas sobrepostas")
		end
	end
end
-- a Ordem de cada torre é a cor da própria torre
for _, place in MapData.Places do
	if place.kind == "ordem" then
		assert(string.find(place.name, place.order, 1, true), place.name .. ": Ordem diferente do nome")
	end
end

-- Nenhuma sala entrega um segredo ainda não descoberto
for _, found in { {}, { tunel = true }, { gruta = true }, { lago = true } } do
	local drawing = MapDraw.build("subsolo", world, found)
	for _, r in drawing.rooms do
		for _, point in { { r.x0 + 2, r.z0 + 2 }, { r.x1 - 2, r.z1 - 2 }, { (r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2 } } do
			local secret = MapData.secretAt(point[1], -18.4, point[2])
			assert(secret == nil or found[secret], "sala dentro de segredo não descoberto: " .. tostring(secret))
		end
	end
end
local hiddenRooms = MapDraw.build("subsolo", world, {})
assert(roomAt(hiddenRooms, 0, 60) == nil or roomAt(hiddenRooms, 0, 60).k ~= "secreto", "o túnel aparece como sala sem ser descoberto")
assert(roomAt(hiddenRooms, 91, -70) and roomAt(hiddenRooms, 91, -70).k == "servico", "o laboratório de poções perdeu a sala")
local shownRooms = MapDraw.build("subsolo", world, { tunel = true })
assert(roomAt(shownRooms, 0, 60) and roomAt(shownRooms, 0, 60).k == "secreto", "o túnel descoberto deveria ser sala")
assert(roomAt(shownRooms, 48, -95).k == "circulacao", "o vestíbulo não deve virar parte do túnel")
assert(#MapDraw.build("mundo", world, everything).rooms == 0, "o mundo não tem salas nesta etapa")

-- Salas numeradas e corredores nomeados
for _, id in { "terreo", "primeiro", "segundo", "subsolo" } do
	local drawing = MapDraw.build(id, world, everything)
	for _, r in drawing.rooms do
		assert(type(r.n) == "number", id .. ": sala sem número")
	end
	for _, l in drawing.labels do
		assert(id ~= "subsolo", "o subsolo não tem corredor genérico (a rocha não é corredor)")
		assert(l.name == "Corredor" and l.w > 0 and l.h > 0, id .. ": nome de corredor inválido")
	end
end
assert(#MapDraw.build("terreo", world, {}).labels == 2, "o térreo tem dois corredores sem destino")
assert(#MapDraw.build("mundo", world, everything).labels == 0, "o mundo não tem corredores")
local mapDest = {}
for _, p in MapData.Places do
	mapDest[p.id] = p
end
assert(mapDest.celestes and mapDest.criaturas and mapDest.mezanino, "faltam destinos de salas conhecidas")
assert(roomAt(MapDraw.build("terreo", world, {}), 30, -260).k == "aula", "Mapas Celestes sem sala")
assert(roomAt(MapDraw.build("primeiro", world, {}), 126, -63).k == "aula", "Criaturas sem sala")

-- Cache: mesma planta para o mesmo conjunto de segredos, outra quando ele muda
local first = MapDraw.cached("subsolo", world, {})
assert(MapDraw.cached("subsolo", world, {}) == first, "a planta deveria vir do cache")
assert(MapDraw.cached("subsolo", world, { tunel = true }) ~= first, "segredo novo precisa de planta nova")
assert(#MapDraw.cached("subsolo", world, { tunel = true }).rects > #first.rects, "a planta com o túnel deveria ter mais traços")
assert(MapDraw.cached("terreo", world, { tunel = true }) ~= MapDraw.cached("subsolo", world, { tunel = true }), "andares diferentes não dividem cache")
assert(#MapDraw.cached("subsolo", world, {}).rects == #MapDraw.build("subsolo", world, {}).rects, "o cache muda o desenho")

print("map: OK (" .. #MapData.Places .. " destinos)")
