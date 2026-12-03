--// Testes do túnel secreto do castelo até a Doceria. Rodar: bash tests/run.sh
local Geometry = require("../src/server/castle/Geometry")
local Walk = require("./walk")
local Layout = require("../src/server/castle/Layout")
local Grounds = require("../src/server/castle/Grounds")
local Upper = require("../src/server/castle/Upper")
local Towers = require("../src/server/castle/Towers")
local Cellar = require("../src/server/castle/Cellar")
local Map = require("../src/server/regions/Map")
local Gorge = require("../src/server/regions/Gorge")
local Village = require("../src/server/regions/Village")
local Tunnel = require("../src/server/regions/Tunnel")

local castle = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })
local plan = Map.build(Geometry, { Gorge, Village, Tunnel })
local FLOOR = Cellar.Floor

local holes = { { minX = -180, maxX = 180, minZ = -250, maxZ = 120 } }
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

assert(Tunnel.Floor == FLOOR and Tunnel.Top == Cellar.PassageTop, "o túnel não usa as alturas do subsolo")
assert(Gorge.Gallery.bottom == FLOOR - 1.6 and Gorge.Gallery.top == Tunnel.Top + 1.6, "o vão dos pilares não bate com a galeria")

local function route(name, start, waypoints, finalY)
	local ok, message, y = Walk.check(pieces, start, waypoints)
	assert(ok, name .. ": " .. message)
	assert(math.abs(y - finalY) < 0.01, name .. ": terminou na altura " .. y .. ", esperado " .. finalY)
end

local way = { { 48, -90 }, { 48, -54 }, { 0, -54 }, { 0, 175 }, { 0, 310 }, { 0, 473 }, { 58, 473 }, { 58, 512 }, { 55, 515 }, { 40, 515 } }
route("vestíbulo até a Doceria", { 48, FLOOR, -90 }, { select(2, table.unpack(way)) }, Village.Floor)
local back = {}
for i = #way - 1, 1, -1 do
	table.insert(back, way[i])
end
route("Doceria até o vestíbulo", { 40, Village.Floor, 515 }, back, FLOOR)
route("gruta até o nicho", { 0, FLOOR, 160 }, { { -12, 174 }, { -25, 174 } }, FLOOR)

-- Saindo de lado de qualquer ponto do caminho só se bate em algo: nunca se cai
local function closed(x, y, z)
	for _, step in { { 80, 0 }, { -80, 0 }, { 0, 80 }, { 0, -80 } } do
		local ok, message = Walk.check(pieces, { x, y, z }, { { x + step[1], z + step[2] } })
		assert(ok or not string.find(message, "buraco"), string.format("fresta saindo de (%g, %g): %s", x, z, message))
	end
end
for _, x in { 44, 48, 52 } do
	closed(x, FLOOR, -66)
end
for x = -3, 51, 6 do
	closed(x, FLOOR, -54)
end
for z = -44, 464, 4 do
	closed(-3, FLOOR, z)
	closed(3, FLOOR, z)
end
for x = -15, 15, 5 do
	for z = 155, 197, 6 do
		closed(x, FLOOR, z)
	end
end
for x = 0, 48, 6 do
	closed(x, FLOOR, 473)
end
closed(-24, FLOOR, 174)
for z = 508, 518, 2 do
	closed(58, Village.Floor, z)
end

-- As janelas da galeria deixam ver, mas não passar
assert(#Tunnel.Windows == 3, "esperava três janelas de cada lado")
for _, z in Tunnel.Windows do
	for _, side in { -40, 40 } do
		local ok = Walk.check(pieces, { 0, FLOOR, z }, { { side, z } })
		assert(not ok, "dá para sair pela janela em z " .. z)
	end
end

-- O poço da escada tem guarda-corpo dos dois lados
for _, z in { 498, 502 } do
	for _, from in { 51.4, 64.8 } do
		local ok, message = Walk.check(pieces, { from, Village.Floor, z }, { { 58, z } })
		assert(not ok and string.find(message, "GuardaCorpo"), "poço sem guarda-corpo em z " .. z .. ": " .. message)
	end
end

-- O caminho pintado transborda um bloco de terreno (4) para baixo: mesmo assim
-- não pode passar do teto do túnel, que corre por baixo da estrada
assert(plan.pathDepth and -plan.pathDepth - 4 >= Tunnel.Top + 1.6, "o caminho pintado invade o teto do túnel")

local added = 0
for _, piece in plan.pieces do
	if piece.box.minX >= -32 and piece.box.maxX <= 70 and piece.box.minZ >= 150 and piece.box.maxY <= 20 then
		added += 1
	end
end
assert(added < 600, "peças demais no trecho de fora: " .. added)

print("tunnel: OK")
