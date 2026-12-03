--// Testes das portas e dos assentos. Rodar: bash tests/run.sh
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
local Doors = require("../src/server/Doors")
local Seats = require("../src/server/Seats")

local castle = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })
local plan = Map.build(Geometry, { Gorge, Village, Tunnel })
local pieces, doors = {}, {}
for _, source in { castle, plan } do
	for _, piece in source.pieces do
		table.insert(pieces, piece)
	end
	for _, door in source.doors do
		table.insert(doors, door)
	end
end

local function overlaps(a, b, margin)
	return math.min(a.maxX, b.maxX) - math.max(a.minX, b.minX) > margin
		and math.min(a.maxY, b.maxY) - math.max(a.minY, b.minY) > margin
		and math.min(a.maxZ, b.maxZ) - math.max(a.minZ, b.minZ) > margin
end

local function solidAt(x, y, z)
	for _, piece in pieces do
		local b = piece.box
		if x > b.minX and x < b.maxX and y > b.minY and y < b.maxY and z > b.minZ and z < b.maxZ then
			return piece
		end
	end
	return nil
end

-- Portas ----------------------------------------------------------------
local kinds, titles = { auto = 0, ask = 0, locked = 0 }, {}
for _, door in doors do
	kinds[door.kind] += 1
	titles[door.title or ""] = (titles[door.title or ""] or 0) + 1
	local label = string.format("porta %s em %s=%g, linha %g, altura %g", door.kind, door.axis, door.center, door.at, door.base)
	local function point(along, up)
		if door.axis == "x" then
			return along, door.base + up, door.at
		end
		return door.at, door.base + up, along
	end
	for _, side in { -1, 1 } do
		assert(solidAt(point(door.center + side * (door.width / 2 + 0.4), 4)), label .. ": sem parede ao lado")
	end
	if door.kind ~= "locked" then
		assert(not solidAt(point(door.center, 4)), label .. ": o vão não existe")
		local leaves = Doors.leaves(door)
		assert(#leaves == (if door.width > 11 then 2 else 1), label .. ": número de folhas")
		for _, leaf in leaves do
			for _, piece in pieces do
				assert(not overlaps(leaf.box, piece.box, 0.12), label .. ": folha atravessa " .. piece.name)
			end
		end
	end
end
assert(kinds.locked == 1, "só a Sala Trancada fica trancada")
assert(kinds.auto >= 25, "poucas portas automáticas: " .. kinds.auto)
for title, count in { ["Gabinete da Direção"] = 1, ["Sala dos Troféus"] = 1, ["Sala dos Professores"] = 1, ["Enfermaria"] = 1, ["Torre da Ordem"] = 8, ["Loja"] = 5 } do
	assert(titles[title] == count, title .. ": esperava " .. count .. ", achei " .. tostring(titles[title]))
end

local leaves = Doors.leaves({ axis = "x", center = 10, at = 5, width = 24, height = 20, base = 0, thickness = 4 })
assert(leaves[1].box.minX >= -2 and leaves[2].box.maxX <= 22, "folhas passam do vão")
assert(leaves[1].hinge.x < leaves[2].hinge.x and leaves[1].turn ~= leaves[2].turn, "as folhas abrem para lados opostos")

local gate = { axis = "x", center = 0, at = 118, width = 24, height = 20, base = 0.6, thickness = 4 }
assert(Doors.near(gate, 0, 3, 128, 12) and not Doors.near(gate, 0, 3, 140, 12), "alcance do portão")
assert(not Doors.near(gate, 0, 40, 120, 12), "andar de cima não abre a porta de baixo")

-- Assentos --------------------------------------------------------------
local seats = Seats.list(castle.pieces, Layout.greatHallChairs())
assert(#Layout.greatHallChairs() == 104, "cadeiras do Salão Principal")
assert(#seats >= 150 and #seats <= 230, "número de assentos: " .. #seats)
for i, seat in seats do
	local label = string.format("assento %d em (%g, %g, %g)", i, seat.x, seat.y, seat.z)
	assert(math.abs(math.abs(seat.dx) + math.abs(seat.dz) - 1) < 0.01, label .. ": direção")
	local head = Geometry.box(seat.x - 0.6, seat.x + 0.6, seat.y + 0.4, seat.y + 3.6, seat.z - 0.6, seat.z + 0.6)
	for _, piece in castle.pieces do
		assert(not overlaps(head, piece.box, 0.05), label .. ": sem espaço, bate em " .. piece.name)
	end
	for j = i + 1, #seats do
		local other = seats[j]
		assert((seat.x - other.x) ^ 2 + (seat.y - other.y) ^ 2 + (seat.z - other.z) ^ 2 >= 4, label .. ": assentos sobrepostos")
	end
end

-- Os bancos da biblioteca olham para a mesa, que fica entre eles
local facing = 0
for _, seat in seats do
	if seat.x > -142 and seat.x < -108 and math.abs(seat.y - 2.2) < 0.01 then
		for _, z in { -101, -84 } do
			if math.abs(math.abs(seat.z - z) - 4.5) < 0.1 then
				assert(seat.dz == (if seat.z < z then 1 else -1), "banco de costas para a mesa")
				facing += 1
			end
		end
	end
end
assert(facing >= 8, "faltam lugares nos bancos da biblioteca: " .. facing)

local sofa = Seats.list({ { name = "Sofa", back = "maxZ", box = Geometry.box(0, 8, 0, 2, 0, 3) } }, {})
assert(#sofa == 2 and sofa[1].dz == -1 and sofa[1].z < 1.5, "o sofá senta de costas para o encosto")

print("interacoes: OK (" .. #doors .. " portas, " .. #seats .. " assentos)")
