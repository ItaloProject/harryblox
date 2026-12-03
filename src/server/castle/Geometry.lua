--// Geometria pura (sem tipos do Roblox), para poder ser testada fora do Studio
local Geometry = {}

function Geometry.box(minX, maxX, minY, maxY, minZ, maxZ)
	return { minX = minX, maxX = maxX, minY = minY, maxY = maxY, minZ = minZ, maxZ = maxZ }
end

-- Caixa descrita ao longo de um eixo ("x" ou "z") e atravessada no outro
local function oriented(axis, alongMin, alongMax, minY, maxY, crossMin, crossMax)
	if axis == "x" then
		return Geometry.box(alongMin, alongMax, minY, maxY, crossMin, crossMax)
	end
	return Geometry.box(crossMin, crossMax, minY, maxY, alongMin, alongMax)
end

-- Parede com vãos (portas e janelas). axis = direção em que a parede corre;
-- at = linha central. Cada vão: { center, width, height, sill (opcional) }
function Geometry.wall(spec)
	local boxes = {}
	local low = spec.at - spec.thickness / 2
	local high = spec.at + spec.thickness / 2
	local top = spec.base + spec.height

	local function add(from, to, minY, maxY)
		if to > from and maxY > minY then
			table.insert(boxes, oriented(spec.axis, from, to, minY, maxY, low, high))
		end
	end

	local openings = table.clone(spec.openings or {})
	table.sort(openings, function(a, b)
		return a.center < b.center
	end)

	local cursor = spec.from
	for _, opening in openings do
		local from = opening.center - opening.width / 2
		local to = opening.center + opening.width / 2
		local sill = opening.sill or 0
		add(cursor, from, spec.base, top)
		add(from, to, spec.base, spec.base + sill)
		add(from, to, spec.base + sill + opening.height, top)
		cursor = to
	end
	add(cursor, spec.to, spec.base, top)

	return boxes
end

-- Portas pedidas pelos vãos de uma parede (os que têm leaf = "auto", "ask" ou
-- "locked"), no mesmo formato de spec de Geometry.wall
function Geometry.doors(spec)
	local doors = {}
	for _, opening in spec.openings or {} do
		if opening.leaf then
			table.insert(doors, {
				axis = spec.axis, center = opening.center, at = spec.at, thickness = spec.thickness,
				width = opening.width, height = opening.height, base = spec.base + (opening.sill or 0),
				kind = opening.leaf, title = opening.title,
			})
		end
	end
	return doors
end

-- Piso com vãos (para escadas que descem). rect = { minX, maxX, minY, maxY,
-- minZ, maxZ }; cada vão = { minX, maxX, minZ, maxZ }
function Geometry.floor(rect, holes)
	-- Faixas em z entre as bordas dos vãos; em cada uma, trechos de x sem vão
	local edges = { rect.minZ, rect.maxZ }
	for _, hole in holes do
		for _, z in { hole.minZ, hole.maxZ } do
			if z > rect.minZ and z < rect.maxZ then
				table.insert(edges, z)
			end
		end
	end
	table.sort(edges)

	local boxes = {}
	for i = 1, #edges - 1 do
		local minZ, maxZ = edges[i], edges[i + 1]
		if maxZ > minZ then
			local crossing = {}
			for _, hole in holes do
				if hole.minZ < maxZ and hole.maxZ > minZ then
					table.insert(crossing, hole)
				end
			end
			table.sort(crossing, function(a, b)
				return a.minX < b.minX
			end)
			local cursor = rect.minX
			local function add(to)
				if to > cursor then
					table.insert(boxes, Geometry.box(cursor, to, rect.minY, rect.maxY, minZ, maxZ))
				end
			end
			for _, hole in crossing do
				add(math.min(hole.minX, rect.maxX))
				cursor = math.max(cursor, hole.maxX)
			end
			add(rect.maxX)
		end
	end
	return boxes
end

-- Escada reta com degraus de no máximo 1 stud. from/to ficam ao longo de axis
-- (from é o pé). Sem thickness, os degraus são maciços desde fromY.
function Geometry.stairs(spec)
	local rise = spec.toY - spec.fromY
	local count = math.ceil(math.abs(rise) - 1e-6)
	local run = (spec.to - spec.from) / count
	local steps = {}
	for i = 1, count do
		local top = spec.fromY + rise * i / count
		local a = spec.from + run * (i - 1)
		local b = spec.from + run * i
		local bottom = if spec.thickness then top - spec.thickness else spec.fromY
		table.insert(steps, oriented(spec.axis, math.min(a, b), math.max(a, b), bottom, top, spec.crossMin, spec.crossMax))
	end
	return steps
end

return Geometry
