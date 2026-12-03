--// Testes da geometria pura. Rodar: luau.exe tests/geometry.test.luau
local Geometry = require("../src/server/castle/Geometry")

local function contains(box, x, y, z)
	return x > box.minX and x < box.maxX and y > box.minY and y < box.maxY and z > box.minZ and z < box.maxZ
end

local function anyContains(boxes, x, y, z)
	for _, box in boxes do
		if contains(box, x, y, z) then
			return true
		end
	end
	return false
end

-- parede sem vãos
do
	local boxes = Geometry.wall({ axis = "x", from = -10, to = 10, at = 5, thickness = 4, base = 0, height = 20 })
	assert(#boxes == 1, "parede sem vãos deve ser uma caixa")
	local b = boxes[1]
	assert(b.minX == -10 and b.maxX == 10 and b.minZ == 3 and b.maxZ == 7 and b.minY == 0 and b.maxY == 20)
end

-- porta central: dois lados e verga, vão livre
do
	local boxes = Geometry.wall({
		axis = "z", from = 0, to = 40, at = -55, thickness = 4, base = 0.5, height = 30,
		openings = { { center = 20, width = 10, height = 14 } },
	})
	assert(#boxes == 3, "porta deve gerar 3 caixas, gerou " .. #boxes)
	assert(not anyContains(boxes, -55, 7, 20), "o vão da porta deve ficar livre")
	assert(anyContains(boxes, -55, 20, 20), "falta a verga")
	assert(anyContains(boxes, -55, 7, 14) and anyContains(boxes, -55, 7, 26), "faltam os lados")
end

-- janela com peitoril: lados, peitoril e verga
do
	local boxes = Geometry.wall({
		axis = "x", from = 0, to = 30, at = 0, thickness = 2, base = 0, height = 20,
		openings = { { center = 15, width = 6, height = 8, sill = 4 } },
	})
	assert(#boxes == 4, "janela deve gerar 4 caixas, gerou " .. #boxes)
	assert(anyContains(boxes, 15, 2, 0), "falta o peitoril")
	assert(not anyContains(boxes, 15, 8, 0), "o vão da janela deve ficar livre")
end

-- dois vãos fora de ordem, um encostado na ponta
do
	local boxes = Geometry.wall({
		axis = "x", from = 0, to = 50, at = 0, thickness = 2, base = 0, height = 20,
		openings = { { center = 40, width = 8, height = 20 }, { center = 5, width = 10, height = 14 } },
	})
	assert(not anyContains(boxes, 5, 5, 0) and not anyContains(boxes, 40, 19, 0))
	assert(anyContains(boxes, 20, 5, 0) and anyContains(boxes, 47, 5, 0))
	for _, b in boxes do
		assert(b.maxX > b.minX and b.maxY > b.minY, "caixa vazia")
	end
end

local function checkStairs(spec)
	local steps = Geometry.stairs(spec)
	assert(#steps == 22, "22 studs de altura = 22 degraus, gerou " .. #steps)
	local previousTop = spec.fromY
	local previousEdge = spec.from
	for _, step in steps do
		local rise = step.maxY - previousTop
		assert(rise > 0 and rise <= 1.0001, "degrau alto demais: " .. rise)
		local low, high = step.minZ, step.maxZ
		local startEdge = if spec.to > spec.from then low else high
		assert(math.abs(startEdge - previousEdge) < 1e-6, "fresta entre degraus")
		previousEdge = if spec.to > spec.from then high else low
		previousTop = step.maxY
		assert(step.minX == spec.crossMin and step.maxX == spec.crossMax)
		if spec.thickness then
			assert(math.abs((step.maxY - step.minY) - spec.thickness) < 1e-6)
		else
			assert(step.minY == spec.fromY, "degrau maciço deve partir da base")
		end
	end
	assert(math.abs(previousTop - spec.toY) < 1e-6, "escada não chega ao topo")
	assert(math.abs(previousEdge - spec.to) < 1e-6, "escada não chega ao fim")
end

-- escada maciça indo para o norte (z diminui) e escada fina indo para o sul
checkStairs({ axis = "z", crossMin = -53, crossMax = -39, from = -56, to = -100, fromY = 0.6, toY = 22.6 })
checkStairs({ axis = "z", crossMin = -39, crossMax = -25, from = -100, to = -56, fromY = 22.6, toY = 44.6, thickness = 1.5 })

-- piso com vãos: cobre tudo menos os vãos
do
	local rect = { minX = -20, maxX = 20, minY = 0, maxY = 1, minZ = -30, maxZ = 10 }
	assert(#Geometry.floor(rect, {}) == 1, "piso sem vãos deve ser uma caixa")
	local holes = { { minX = -10, maxX = -2, minZ = -20, maxZ = -5 }, { minX = 5, maxX = 20, minZ = -8, maxZ = 4 } }
	local boxes = Geometry.floor(rect, holes)
	for x = -19.5, 19.5 do
		for z = -29.5, 9.5 do
			local open = false
			for _, h in holes do
				open = open or (x > h.minX and x < h.maxX and z > h.minZ and z < h.maxZ)
			end
			local count = 0
			for _, b in boxes do
				if contains(b, x, 0.5, z) then
					count += 1
				end
			end
			assert(count == (if open then 0 else 1), string.format("piso em (%.1f, %.1f): %d caixas", x, z, count))
		end
	end
	for _, b in boxes do
		assert(b.maxX > b.minX and b.maxZ > b.minZ, "caixa de piso vazia")
	end
end

print("geometry: OK")
