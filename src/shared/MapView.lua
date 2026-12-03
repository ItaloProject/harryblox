--// Visão da planta do mapa: zoom, arrasto e escolha dos nomes que cabem.
--// Luau puro, sem tipos do Roblox, para ser testado fora do Studio.
--// Uma visão é { scale = pixels por passo, cx = x do mundo no centro da tela, cz = z idem }.
local MapView = {}

MapView.StartHeight = 150 -- passos do mundo visíveis na altura ao abrir
MapView.CloseHeight = 40 -- zoom máximo: passos visíveis na altura
MapView.Margin = 0.96 -- o zoom mínimo deixa uma folga em volta da planta

local function clamp(value, low, high)
	return math.max(low, math.min(high, value))
end

-- Menor e maior escala (pixels por passo) para a tela vw x vh e a planta bounds
function MapView.limits(vw, vh, bounds)
	local width, depth = bounds.maxX - bounds.minX, bounds.maxZ - bounds.minZ
	local fit = math.min(vw / width, vh / depth) * MapView.Margin
	local close = vh / MapView.CloseHeight
	return { min = math.min(fit, close), max = math.max(close, fit) }
end

function MapView.clampScale(scale, limits)
	return clamp(scale, limits.min, limits.max)
end

-- O centro da tela nunca sai da planta, então a planta nunca some inteira
function MapView.clampCenter(view, bounds)
	view.cx = clamp(view.cx, bounds.minX, bounds.maxX)
	view.cz = clamp(view.cz, bounds.minZ, bounds.maxZ)
	return view
end

-- Visão ao abrir: centrada em (x, z), com StartHeight passos na altura
function MapView.initial(vw, vh, bounds, x, z)
	local limits = MapView.limits(vw, vh, bounds)
	local view = { scale = MapView.clampScale(vh / MapView.StartHeight, limits), cx = x, cz = z }
	return MapView.clampCenter(view, bounds), limits
end

function MapView.toScreen(view, vw, vh, x, z)
	return vw / 2 + (x - view.cx) * view.scale, vh / 2 + (z - view.cz) * view.scale
end

function MapView.toWorld(view, vw, vh, sx, sy)
	return view.cx + (sx - vw / 2) / view.scale, view.cz + (sy - vh / 2) / view.scale
end

-- Arrastar a planta (dx, dy) pixels: o mundo acompanha o dedo
function MapView.pan(view, dx, dy, bounds)
	view.cx -= dx / view.scale
	view.cz -= dy / view.scale
	return MapView.clampCenter(view, bounds)
end

-- Multiplica o zoom por factor mantendo parado o ponto do mundo sob (sx, sy)
function MapView.zoomAt(view, vw, vh, factor, sx, sy, limits, bounds)
	local wx, wz = MapView.toWorld(view, vw, vh, sx, sy)
	view.scale = MapView.clampScale(view.scale * factor, limits)
	view.cx = wx - (sx - vw / 2) / view.scale
	view.cz = wz - (sy - vh / 2) / view.scale
	return MapView.clampCenter(view, bounds)
end

-- Largura estimada de um texto (a fonte do mapa é de largura média)
function MapView.textWidth(text, size)
	return utf8.len(text) * size * 0.58
end

-- itens = { { id, x, z, w, h, priority, forced } } em coordenadas do mundo; w e h em pixels.
-- O nome fica à direita do marcador. Devolve { [id] = true } dos nomes que aparecem:
-- os forçados primeiro, depois por prioridade (menor número primeiro), sem sobrepor
-- nenhum já aceito e sem sair da tela
MapView.BelowGap = 12 -- px entre o centro do marcador e o topo do nome, quando o nome fica embaixo
local BELOW_GAP = MapView.BelowGap

function MapView.pickLabels(items, view, vw, vh)
	local sorted = table.clone(items)
	table.sort(sorted, function(a, b)
		if (a.forced == true) ~= (b.forced == true) then
			return a.forced == true
		end
		if (a.priority or 5) ~= (b.priority or 5) then
			return (a.priority or 5) < (b.priority or 5)
		end
		return a.id < b.id
	end)
	local taken, shown = {}, {}
	for _, item in sorted do
		local sx, sy = MapView.toScreen(view, vw, vh, item.x, item.z)
		local box
		if item.below then
			box = { x0 = sx - item.w / 2, x1 = sx + item.w / 2, y0 = sy + (item.gap or BELOW_GAP), y1 = sy + (item.gap or BELOW_GAP) + item.h }
		else
			box = { x0 = sx + 8, x1 = sx + 8 + item.w, y0 = sy - item.h / 2, y1 = sy + item.h / 2 }
		end
		local onScreen = box.x1 > 0 and box.x0 < vw and box.y1 > 0 and box.y0 < vh
		local free = true
		if onScreen and not item.forced then
			for _, other in taken do
				if box.x0 < other.x1 and box.x1 > other.x0 and box.y0 < other.y1 and box.y1 > other.y0 then
					free = false
					break
				end
			end
		end
		if onScreen and free then
			shown[item.id] = true
			table.insert(taken, box)
		end
	end
	return shown
end

return MapView
