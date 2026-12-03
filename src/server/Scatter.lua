--// Onde espalhar pedras de beira de caminho, arbustos e flores sem invadir
--// caminhos nem lugares construídos. Luau puro
local Scatter = {}

local function distanceTo(x, z, path)
	local ax, az, bx, bz = path[1][1], path[1][2], path[2][1], path[2][2]
	local dx, dz = bx - ax, bz - az
	local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - ax - dx * t) ^ 2 + (z - az - dz * t) ^ 2)
end

function Scatter.nearPath(x, z, paths, clearance)
	for _, path in paths do
		if distanceTo(x, z, path) < clearance then
			return true
		end
	end
	return false
end

local function inside(x, z, rects, margin)
	for _, r in rects do
		if x > r.minX - margin and x < r.maxX + margin and z > r.minZ - margin and z < r.maxZ + margin then
			return true
		end
	end
	return false
end

-- Pedras dos dois lados de cada trecho. paths = { { {x,z}, {x,z} } }
function Scatter.pathStones(paths, spacing, offset, holes)
	local stones = {}
	for _, path in paths do
		local ax, az = path[1][1], path[1][2]
		local dx, dz = path[2][1] - ax, path[2][2] - az
		local length = math.sqrt(dx * dx + dz * dz)
		local along = spacing / 2
		while along < length do
			for _, side in { -1, 1 } do
				local x = ax + dx * along / length - dz / length * offset * side
				local z = az + dz * along / length + dx / length * offset * side
				-- nada sobre vãos nem atravessado em outro caminho
				if not inside(x, z, holes, 0.5) and not Scatter.nearPath(x, z, paths, offset - 0.4) then
					table.insert(stones, { x, z })
				end
			end
			along += spacing
		end
	end
	return stones
end

-- Sorteia lugares livres. next() devolve um número em [0, 1)
function Scatter.spots(next, count, bounds, rects, paths, clearance)
	local spots = {}
	local attempts = 0
	while #spots < count and attempts < count * 30 do
		attempts += 1
		local x = bounds.minX + next() * (bounds.maxX - bounds.minX)
		local z = bounds.minZ + next() * (bounds.maxZ - bounds.minZ)
		if not inside(x, z, rects, 2) and not Scatter.nearPath(x, z, paths, clearance) then
			table.insert(spots, { x, z })
		end
	end
	return spots
end

-- Lugares livres agrupados em poucos centros, para o campo ler como manchas.
-- clusters = quantos centros; spread = quanto cada ponto pode se afastar do centro
function Scatter.clusterSpots(next, count, bounds, rects, paths, clearance, clusters, spread)
	local centers = Scatter.spots(next, clusters, bounds, rects, paths, clearance)
	local spots = {}
	if #centers == 0 then
		return spots
	end
	local attempts = 0
	while #spots < count and attempts < count * 40 do
		attempts += 1
		local center = centers[1 + math.floor(next() * #centers)]
		local x = center[1] + (next() * 2 - 1) * spread
		local z = center[2] + (next() * 2 - 1) * spread
		if x >= bounds.minX and x <= bounds.maxX and z >= bounds.minZ and z <= bounds.maxZ
			and not inside(x, z, rects, 2) and not Scatter.nearPath(x, z, paths, clearance) then
			table.insert(spots, { x, z })
		end
	end
	return spots
end

-- Onde nada do campo pode nascer. plan = resultado de regions/Map
function Scatter.blocked(plan)
	local rects = {
		{ minX = -192, maxX = 192, minZ = -300, maxZ = 168 }, -- castelo e portão
		{ minX = 200, maxX = 244, minZ = 136, maxZ = 172 }, -- saída da passagem secreta
		{ minX = plan.clearing.x - 30, maxX = plan.clearing.x + 30, minZ = plan.clearing.z - 30, maxZ = plan.clearing.z + 30 },
	}
	for _, list in { plan.noTrees, plan.holes } do
		for _, rect in list do
			table.insert(rects, rect)
		end
	end
	return rects
end

return Scatter
