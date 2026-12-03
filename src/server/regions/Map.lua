--// Planta das regiões em volta do castelo: o que bloqueia passagem, o que muda
--// no terreno e os caminhos. Luau puro, para ser testado fora do Studio.
local Map = {}

-- Espessura, para baixo, da pintura dos caminhos no terreno
Map.PathDepth = 4

-- areas: módulos de cada região, cada um com build(ctx)
function Map.build(G, areas)
	local plan = {
		pieces = {},
		doors = {},
		terrain = {}, -- operações aplicadas na ordem
		paths = {}, -- trechos { { x, z }, { x, z } } pavimentados
		pathDepth = Map.PathDepth,
		holes = {}, -- retângulos sem chão ao nível do mapa
		safeZones = {}, -- onde os Espreitadores não perseguem
		noTrees = {}, -- onde não nascem árvores nem inimigos
		anchors = { teachers = {}, books = {}, cauldrons = {} },
	}

	local function add(name, style, minX, maxX, minY, maxY, minZ, maxZ)
		table.insert(plan.pieces, { name = name, style = style, box = G.box(minX, maxX, minY, maxY, minZ, maxZ) })
	end

	local function addAll(name, style, boxes)
		for _, box in boxes do
			table.insert(plan.pieces, { name = name, style = style, box = box })
		end
	end

	local ctx = {
		G = G,
		plan = plan,
		add = add,
		addAll = addAll,
		wall = function(name, style, axis, from, to, at, thickness, base, top, openings)
			local spec = {
				axis = axis, from = from, to = to, at = at, thickness = thickness,
				base = base, height = top - base, openings = openings,
			}
			addAll(name, style, G.wall(spec))
			for _, door in G.doors(spec) do
				table.insert(plan.doors, door)
			end
		end,
		-- Corrimão degrau a degrau num lado de uma escada; side = faixa atravessada
		banister = function(steps, axis, sideMin, sideMax)
			for _, step in steps do
				if axis == "x" then
					add("Corrimao", "rail", step.minX, step.maxX, step.maxY, step.maxY + 3.5, sideMin, sideMax)
				else
					add("Corrimao", "rail", sideMin, sideMax, step.maxY, step.maxY + 3.5, step.minZ, step.maxZ)
				end
			end
		end,
		fill = function(material, minX, maxX, minY, maxY, minZ, maxZ)
			table.insert(plan.terrain, {
				kind = "box", material = material,
				minX = minX, maxX = maxX, minY = minY, maxY = maxY, minZ = minZ, maxZ = maxZ,
			})
		end,
		op = function(operation)
			table.insert(plan.terrain, operation)
		end,
		path = function(...)
			local points = { ... }
			for i = 2, #points do
				table.insert(plan.paths, { points[i - 1], points[i] })
			end
		end,
		hole = function(rect)
			table.insert(plan.holes, rect)
		end,
		safe = function(rect)
			table.insert(plan.safeZones, rect)
		end,
		clear = function(rect)
			table.insert(plan.noTrees, rect)
		end,
	}

	-- Da ponte do castelo saem os caminhos para o lago e para o bosque
	ctx.path({ 0, 150 }, { 0, 190 }, { 150, 205 }, { 262, 162 })
	ctx.path({ 0, 190 }, { -160, 205 }, { -300, 140 }, { -420, 80 })

	for _, area in areas or {} do
		area.build(ctx)
	end

	return plan
end

return Map
