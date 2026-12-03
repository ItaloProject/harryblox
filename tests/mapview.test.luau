--// Testes da visão da planta: zoom, arrasto e nomes. Rodar: bash tests/run.sh
local MapView = require("../src/shared/MapView")

local function near(a, b, message)
	assert(math.abs(a - b) < 1e-6, message .. ": " .. a .. " != " .. b)
end

local bounds = { minX = -182, maxX = 182, minZ = -282, maxZ = 152 }
local VW, VH = 2200, 1000

-- Limites: o mínimo mostra a planta toda, o máximo ~40 passos de altura
local limits = MapView.limits(VW, VH, bounds)
assert(limits.min < limits.max, "limites trocados")
assert((bounds.maxZ - bounds.minZ) * limits.min <= VH, "o zoom mínimo não mostra a planta inteira")
assert((bounds.maxX - bounds.minX) * limits.min <= VW, "o zoom mínimo estoura a largura")
near(limits.max, VH / MapView.CloseHeight, "zoom máximo")
-- planta alta e estreita (mundo): ainda cabe inteira
local world = { minX = -520, maxX = 390, minZ = -840, maxZ = 630 }
local worldLimits = MapView.limits(VW, VH, world)
assert((world.maxZ - world.minZ) * worldLimits.min <= VH, "o mundo não cabe")
-- tela minúscula nunca inverte os limites
local tiny = MapView.limits(100, 60, bounds)
assert(tiny.min <= tiny.max, "limites invertidos em tela pequena")

-- Abertura: centrada no jogador, ~150 passos na altura
local view = MapView.initial(VW, VH, bounds, 20, -50)
near(view.cx, 20, "centro x")
near(view.cz, -50, "centro z")
near(VH / view.scale, MapView.StartHeight, "altura inicial em passos")
local sx, sy = MapView.toScreen(view, VW, VH, 20, -50)
near(sx, VW / 2, "o jogador fica no meio (x)")
near(sy, VH / 2, "o jogador fica no meio (y)")
-- jogador fora da planta (mundo aberto não tem o castelo): o centro é trazido para dentro
local outside = MapView.initial(VW, VH, bounds, 900, 900)
near(outside.cx, bounds.maxX, "centro preso à planta (x)")
near(outside.cz, bounds.maxZ, "centro preso à planta (z)")

-- Ida e volta entre tela e mundo
local wx, wz = MapView.toWorld(view, VW, VH, 300, 700)
local bx, by = MapView.toScreen(view, VW, VH, wx, wz)
near(bx, 300, "ida e volta x")
near(by, 700, "ida e volta y")

-- Zoom em torno de um ponto: o ponto do mundo sob o dedo não se move
local zoomed = MapView.initial(VW, VH, bounds, 0, -60)
local px, py = 1500, 300
local beforeX, beforeZ = MapView.toWorld(zoomed, VW, VH, px, py)
MapView.zoomAt(zoomed, VW, VH, 1.5, px, py, limits, bounds)
local afterX, afterZ = MapView.toWorld(zoomed, VW, VH, px, py)
near(afterX, beforeX, "zoom mexeu o ponto (x)")
near(afterZ, beforeZ, "zoom mexeu o ponto (z)")
assert(zoomed.scale > VH / MapView.StartHeight, "o zoom não aproximou")

-- Zoom respeita os limites, para dentro e para fora
for _ = 1, 40 do
	MapView.zoomAt(zoomed, VW, VH, 1.5, VW / 2, VH / 2, limits, bounds)
end
near(zoomed.scale, limits.max, "zoom passou do máximo")
for _ = 1, 80 do
	MapView.zoomAt(zoomed, VW, VH, 0.7, VW / 2, VH / 2, limits, bounds)
end
near(zoomed.scale, limits.min, "zoom passou do mínimo")

-- Arrasto: o mundo acompanha o dedo e o centro fica preso à planta
local dragged = MapView.initial(VW, VH, bounds, 0, -60)
local gx, gz = MapView.toWorld(dragged, VW, VH, 1000, 500)
local fx, fy = MapView.toScreen(dragged, VW, VH, gx, gz)
MapView.pan(dragged, 120, -80, bounds)
local sx2, sy2 = MapView.toScreen(dragged, VW, VH, gx, gz)
near(sx2, fx + 120, "arrasto x")
near(sy2, fy - 80, "arrasto y")
MapView.pan(dragged, -1e6, -1e6, bounds)
near(dragged.cx, bounds.maxX, "arrasto escapou da planta (x)")
near(dragged.cz, bounds.maxZ, "arrasto escapou da planta (z)")
MapView.pan(dragged, 1e6, 1e6, bounds)
near(dragged.cx, bounds.minX, "arrasto escapou da planta (-x)")
near(dragged.cz, bounds.minZ, "arrasto escapou da planta (-z)")

-- Nomes: sem sobreposição, destino escolhido sempre visível
local labelView = { scale = 4, cx = 0, cz = 0 }
local function item(id, x, z, priority, forced)
	return { id = id, x = x, z = z, w = 120, h = 20, priority = priority, forced = forced }
end
local items = {
	item("a", 0, 0, 1),
	item("b", 10, 1, 2), -- 40 px à direita de "a": os dois estouram a largura de 120
	item("c", 40, 0, 3), -- 160 px à direita: cabe
	item("d", 0, 2, 4), -- 8 px abaixo de "a": sobrepõe
	item("longe", 5000, 5000, 1), -- fora da tela
}
local shown = MapView.pickLabels(items, labelView, VW, VH)
assert(shown.a and not shown.b and shown.c and not shown.d, "escolha de nomes errada")
assert(not shown.longe, "nome fora da tela")

local function overlap(a, b)
	local ax, ay = MapView.toScreen(labelView, VW, VH, a.x, a.z)
	local bx2, by2 = MapView.toScreen(labelView, VW, VH, b.x, b.z)
	return math.abs(ax - bx2) < 120 and math.abs(ay - by2) < 20
end
for i = 1, #items do
	for j = i + 1, #items do
		if shown[items[i].id] and shown[items[j].id] then
			assert(not overlap(items[i], items[j]), "nomes sobrepostos: " .. items[i].id .. " e " .. items[j].id)
		end
	end
end

-- O escolhido aparece mesmo com prioridade pior e mesmo em cima de outro nome
items[4] = item("d", 0, 2, 9, true)
local forced = MapView.pickLabels(items, labelView, VW, VH)
assert(forced.d, "destino escolhido sumiu")
assert(not forced.a, "o escolhido deveria tomar o lugar do vizinho que se sobrepõe")

-- Com zoom, mais nomes cabem
local close = { scale = 40, cx = 0, cz = 0 }
local many = MapView.pickLabels({ item("a", 0, 0, 1), item("b", 10, 1, 2) }, close, VW, VH)
assert(many.a and many.b, "com zoom os dois nomes deveriam caber")
local far = MapView.pickLabels({ item("a", 0, 0, 1), item("b", 10, 1, 2) }, { scale = 4, cx = 0, cz = 0 }, VW, VH)
assert(far.a and not far.b, "afastado, só um nome cabe")

-- Nome embaixo do marcador: centrado nele
local function below(id, x, z, priority)
	return { id = id, x = x, z = z, w = 120, h = 20, priority = priority, below = true }
end
local centred = MapView.pickLabels({ below("a", 0, 0, 1), below("b", 20, 0, 2), below("c", 40, 0, 2) }, labelView, VW, VH)
assert(centred.a and not centred.b and centred.c, "nomes embaixo: 'b' está a 80 px de 'a' e 120 de largura, só 'a' e 'c' cabem")
local stacked = MapView.pickLabels({ below("a", 0, 0, 1), below("b", 0, 3, 2) }, labelView, VW, VH)
assert(stacked.a and stacked.b == nil, "nomes embaixo, um sobre o outro, não se repetem")
local apart = MapView.pickLabels({ below("a", 0, 0, 1), below("b", 0, 12, 2) }, labelView, VW, VH)
assert(apart.a and apart.b, "nomes embaixo com 48 px de distância cabem")

-- Nome sem marcador (gap negativo): centrado no próprio ponto
local plain = MapView.pickLabels({ { id = "p", x = 0, z = 0, w = 120, h = 20, priority = 4, below = true, gap = 0 }, below("m", 0, 0, 3) }, labelView, VW, VH)
assert(plain.m and not plain.p, "o nome do marcador (prioridade melhor) toma o lugar do nome sem marcador")

-- Largura de texto com acentos conta letras, não bytes
assert(MapView.textWidth("Sala de Poções", 14) == 14 * 14 * 0.58, "largura do texto")

print("mapview: OK")
