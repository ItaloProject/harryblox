--// Testes dos acabamentos (molduras, cornijas, telhados cônicos, bordas e
--// plantas espalhadas). Rodar: bash tests/run.sh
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
local Trim = require("../src/server/Trim")
local Scatter = require("../src/server/Scatter")

local function contains(b, x, y, z)
	return x > b.minX and x < b.maxX and y > b.minY and y < b.maxY and z > b.minZ and z < b.maxZ
end

local function overlap(a0, a1, b0, b1)
	return math.max(math.min(a1, b1) - math.max(a0, b0), 0)
end

local function count(list, name)
	local n = 0
	for _, item in list do
		if item.name == name then
			n += 1
		end
	end
	return n
end

-- Molduras de janela --------------------------------------------------
local function checkWindow(thin)
	-- vidro de 6 de largura por 6 de altura, com 0,2 de espessura
	local glass = if thin == "x" then Geometry.box(10, 10.2, 4, 10, -3, 3) else Geometry.box(-3, 3, 4, 10, 10, 10.2)
	local frame = Trim.window(glass)
	assert(#frame == 6, "moldura de janela larga tem 6 peças, gerou " .. #frame)
	assert(count(frame, "Peitoril") == 1 and count(frame, "Verga") == 1, "faltam peitoril e verga")
	assert(count(frame, "Ombreira") == 2 and count(frame, "Pinazio") == 2, "faltam ombreiras e pinázios")
	local covered = 0
	for _, part in frame do
		local b = part.box
		local depth0, depth1, along0, along1
		if thin == "x" then
			depth0, depth1, along0, along1 = b.minX, b.maxX, b.minZ, b.maxZ
		else
			depth0, depth1, along0, along1 = b.minZ, b.maxZ, b.minX, b.maxX
		end
		assert(depth0 < 10 and depth1 > 10.2, part.name .. " some dentro do vidro")
		assert(depth0 > 9.4 and depth1 < 10.8, part.name .. " salta demais da parede")
		assert(along0 >= -3.7 and along1 <= 3.7 and b.minY >= 3.2 and b.maxY <= 10.8, part.name .. " longe da janela")
		covered += overlap(along0, along1, -3, 3) * overlap(b.minY, b.maxY, 4, 10)
	end
	assert(covered < 0.35 * 36, "a moldura tapa o vidro: " .. covered)
end
checkWindow("x")
checkWindow("z")

assert(#Trim.window(Geometry.box(0, 0.2, 0, 8, -1.2, 1.2)) == 5, "janela estreita dispensa o pinázio em pé")
assert(#Trim.window(Geometry.box(0, 6, 5, 5.2, 0, 6)) == 0, "vidro deitado não é janela")
assert(#Trim.window(Geometry.box(0, 0.2, 0, 1, -0.5, 0.5)) == 0, "brilho pequeno não ganha moldura")

-- janela grande ganha mais divisões, como um vitral, sem tapar o vidro
do
	local large = Trim.window(Geometry.box(-5, 5, 0, 20, 0, 0.2))
	assert(count(large, "Pinazio") == 5, "vitral pede 2 pinázios em pé e 3 deitados, gerou " .. count(large, "Pinazio"))
	local covered, positions = 0, {}
	for _, part in large do
		local b = part.box
		covered += overlap(b.minX, b.maxX, -5, 5) * overlap(b.minY, b.maxY, 0, 20)
		if part.name == "Pinazio" then
			local key = string.format("%.2f %.2f", b.minX, b.minY)
			assert(not positions[key], "pinázios repetidos no mesmo lugar")
			positions[key] = true
		end
	end
	assert(covered < 0.25 * 200, "a grade tapa o vitral: " .. covered)
end

-- Encosto e braços dos assentos ---------------------------------------
do
	for _, back in { "minX", "maxX", "minZ", "maxZ" } do
		local seat = Geometry.box(0, 8, 0.5, 2.5, 0, 3)
		if back == "minX" or back == "maxX" then
			seat = Geometry.box(0, 3, 0.5, 2.5, 0, 8)
		end
		local parts = Trim.seat(seat, back)
		assert(#parts == 3 and count(parts, "Encosto") == 1 and count(parts, "BracoDoAssento") == 2, "encosto e dois braços")
		for i, part in parts do
			local b = part.box
			assert(b.minX >= seat.minX and b.maxX <= seat.maxX and b.minZ >= seat.minZ and b.maxZ <= seat.maxZ, part.name .. " fora do assento")
			assert(math.abs(b.minY - seat.maxY) < 1e-6 and b.maxY > b.minY, part.name .. " deve nascer sobre o assento")
			for j, other in parts do
				if i < j then
					local o = other.box
					assert(overlap(b.minX, b.maxX, o.minX, o.maxX) * overlap(b.minZ, b.maxZ, o.minZ, o.maxZ) < 1e-6, "peças do assento sobrepostas")
				end
			end
		end
		local rest, arm = parts[1].box, parts[2].box
		assert(rest[back] == seat[back], "encosto do lado errado: " .. back)
		assert(rest.maxY > arm.maxY, "o encosto é mais alto que os braços")
	end
end

-- Medalhão do ponto de chegada ----------------------------------------
do
	local discs, rays = Trim.medallion(7)
	assert(#discs >= 3 and #rays == 8, "medalhão tem discos e uma estrela de 8 pontas")
	assert(discs[1].radius == 7)
	for i = 2, #discs do
		assert(discs[i].radius < discs[i - 1].radius, "cada disco é menor que o de baixo")
		assert(discs[i].top > discs[i - 1].top, "discos na mesma altura piscam")
	end
	local last = discs[#discs].top
	assert(discs[#discs].top <= 0.3, "o medalhão vira degrau")
	local angles = {}
	for _, ray in rays do
		assert(ray.length / 2 + ray.distance <= 7, "ponta da estrela passa da borda")
		assert(ray.top > discs[2].top and ray.top < 0.45, "estrela escondida ou alta demais")
		angles[math.floor(math.deg(ray.angle) + 0.5)] = true
	end
	for i = 0, 7 do
		assert(angles[i * 45], "falta a ponta em " .. i * 45)
	end
	assert(last > 0)
end

-- Rodapés e cornijas --------------------------------------------------
local function wallPieces(style, base, height, openings)
	local list = {}
	for _, b in Geometry.wall({ axis = "x", from = 0, to = 40, at = 0, thickness = 4, base = base, height = height, openings = openings }) do
		table.insert(list, { name = "Parede", style = style, box = b })
	end
	return list
end

do
	local door = { { center = 20, width = 10, height = 14 } }
	local pieces = wallPieces("wall", 0.5, 30, door)
	local trims = Trim.walls(pieces, { 0.5 })
	assert(count(trims, "Soco") == 2, "um soco de cada lado da porta, gerou " .. count(trims, "Soco"))
	assert(count(trims, "Cornija") == 3, "cornija nos lados e sobre a porta")
	for _, trim in trims do
		local b = trim.box
		assert(not contains(b, 20, 2, 0), "acabamento no meio da porta")
		assert(b.minZ < -2 and b.maxZ > 2 and b.minZ >= -2.5 and b.maxZ <= 2.5, "o acabamento deve saltar até meio stud")
		if b.minY < 14 then
			assert(b.maxX <= 15.5 or b.minX >= 24.5, "o soco estreita a porta")
		end
		assert(b.maxY <= 30.7, "acabamento acima da parede")
	end

	-- parede empilhada: a cornija vai só no topo
	for _, piece in wallPieces("wall", 30.5, 14) do
		table.insert(pieces, piece)
	end
	local stacked = Trim.walls(pieces, { 0.5 })
	for _, trim in stacked do
		if trim.name == "Cornija" then
			assert(trim.box.minY > 40, "cornija escondida no meio da parede")
		end
	end
	assert(count(stacked, "Cornija") == 1)

	local inner = Trim.walls(wallPieces("innerWall", 0.5, 20), { 0.5 })
	assert(count(inner, "Rodape") == 1, "parede interna ganha rodapé")
	for _, trim in inner do
		if trim.name == "Rodape" then
			assert(trim.box.maxY - trim.box.minY <= 1, "rodapé alto demais")
		end
	end
	assert(#Trim.walls(wallPieces("planks", 0.5, 20), { 0.5 }) == 0, "só paredes ganham acabamento")

	-- painéis em relevo nas paredes internas
	local paneled = Trim.walls(wallPieces("innerWall", 0.5, 20), { 0.5 })
	assert(count(paneled, "Painel") >= 4, "parede interna ganha painéis: " .. count(paneled, "Painel"))
	for _, trim in paneled do
		if trim.name == "Painel" then
			local b = trim.box
			assert(b.minY >= 1.4 and b.maxY <= 20, "painel fora da faixa da parede")
			assert(b.minZ >= -2.2 and b.maxZ <= 2.2, "painel longe demais da parede")
			assert(b.maxY - b.minY <= 3.2, "painel alto demais")
		end
	end
	assert(count(Trim.walls(wallPieces("wall", 0.5, 20), { 0.5 }), "Painel") == 0, "parede externa não ganha painel")
end

local castle = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })
do
	local levels = Layout.Levels
	local trims = Trim.walls(castle.pieces, { levels.Ground, levels.First, levels.Second })
	assert(#trims > 100, "o castelo quase não ganhou acabamento: " .. #trims)
	assert(#trims < 2000, "peças de acabamento demais: " .. #trims)

	-- sofás e poltronas sabem de que lado fica o encosto
	local seats, sofas = {}, {}
	for _, piece in castle.pieces do
		if piece.name == "Sofa" or piece.name == "Poltrona" then
			table.insert(seats, piece)
			assert(piece.back, piece.name .. " sem lado de encosto")
			if piece.name == "Sofa" and piece.tint then
				sofas[piece.tint] = piece
				assert(piece.back == "maxZ", "o sofá da torre fica de frente para a lareira")
			end
		end
	end
	assert(#seats == 13, "esperava 13 assentos, achei " .. #seats)
	for _, spec in Towers.List do
		local sofa = sofas[spec.order]
		assert(sofa, "torre sem sofá na cor da Ordem " .. spec.order)
		assert((sofa.box.minX + sofa.box.maxX) * spec.side > 0 and sofa.box.minZ > spec.zMin and sofa.box.maxZ < spec.zMin + Towers.Size, "sofá com a cor de outra torre")
	end
	for _, piece in seats do
		if piece.name == "Poltrona" then
			local sofa = sofas[piece.tint]
			local west = piece.box.minX + piece.box.maxX < sofa.box.minX + sofa.box.maxX
			assert(piece.back == if west then "minX" else "maxX", "poltrona de costas para o sofá")
		end
	end
end

-- Telhado cônico liso -------------------------------------------------
do
	local faces = Trim.cone(9, 20, 12)
	assert(#faces == 24, "12 lados = 24 cunhas")
	local corners = {}
	local function dot(a, b)
		return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
	end
	for _, f in faces do
		assert(math.abs(dot(f.up, f.up) - 1) < 1e-6 and math.abs(dot(f.back, f.back) - 1) < 1e-6)
		assert(math.abs(dot(f.up, f.back)) < 1e-6, "cunha torta")
		local right = {}
		for i = 1, 3 do
			right[i] = f.pos[i] - f.up[i] * f.sizeY / 2 + f.back[i] * f.sizeZ / 2
		end
		local apex, base = {}, {}
		for i = 1, 3 do
			apex[i] = right[i] + f.up[i] * f.sizeY
			base[i] = right[i] - f.back[i] * f.sizeZ
		end
		assert(math.abs(apex[1]) < 1e-6 and math.abs(apex[2] - 20) < 1e-6 and math.abs(apex[3]) < 1e-6, "a cunha não chega à ponta")
		assert(math.abs(base[2]) < 1e-6 and math.abs(math.sqrt(base[1] ^ 2 + base[3] ^ 2) - 9) < 1e-6, "a cunha não chega à borda")
		assert(math.abs(math.sqrt(right[1] ^ 2 + right[3] ^ 2) - 9 * math.cos(math.pi / 12)) < 1e-6)
		local key = string.format("%.3f %.3f", base[1] + 0, base[3] + 0):gsub("%-0%.000", "0.000")
		corners[key] = (corners[key] or 0) + 1
	end
	local n = 0
	for key, times in corners do
		n += 1
		assert(times == 2, "fresta entre os lados em " .. key)
	end
	assert(n == 12)
end

-- Barra dos tapetes ---------------------------------------------------
do
	local rug = Geometry.box(0, 10, 0.5, 0.62, 0, 20)
	local edges = Trim.rug(rug)
	assert(#edges == 4)
	for _, edge in edges do
		local b = edge.box
		assert(b.maxY > rug.maxY and b.maxY - rug.maxY < 0.1, "a barra deve ficar rente ao tapete")
		assert(b.minX >= 0 and b.maxX <= 10 and b.minZ >= 0 and b.maxZ <= 20)
		assert(not contains(b, 5, b.maxY - 0.01, 10), "a barra tapa o tapete")
	end
end

-- Pedras dos caminhos e plantas ---------------------------------------
local function distance(x, z, path)
	local ax, az, bx, bz = path[1][1], path[1][2], path[2][1], path[2][2]
	local dx, dz = bx - ax, bz - az
	local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - ax - dx * t) ^ 2 + (z - az - dz * t) ^ 2)
end

do
	local paths = { { { 0, 0 }, { 100, 0 } } }
	local stones = Scatter.pathStones(paths, 7, 5, { { minX = 40, maxX = 60, minZ = -10, maxZ = 10 } })
	assert(#stones >= 18, "poucas pedras: " .. #stones)
	for _, stone in stones do
		assert(math.abs(math.abs(stone[2]) - 5) < 0.01, "pedra fora da beira")
		assert(not (stone[1] > 40 and stone[1] < 60), "pedra sobre o vão")
	end
	table.insert(paths, { { 50, -50 }, { 50, 50 } })
	for _, stone in Scatter.pathStones(paths, 7, 5, {}) do
		for _, path in paths do
			assert(distance(stone[1], stone[2], path) > 4.5, "pedra atravessada no cruzamento")
		end
	end
end

local function sequence(seed)
	return function()
		seed = (seed * 48271) % 2147483647
		return seed / 2147483647
	end
end

do
	local paths = { { { -100, 0 }, { 100, 0 } } }
	local rects = { { minX = 0, maxX = 60, minZ = 10, maxZ = 90 } }
	local spots = Scatter.spots(sequence(5), 80, { minX = -100, maxX = 100, minZ = -100, maxZ = 100 }, rects, paths, 8)
	assert(#spots == 80, "faltaram lugares: " .. #spots)
	for _, spot in spots do
		assert(distance(spot[1], spot[2], paths[1]) >= 8, "planta no caminho")
		assert(not (spot[1] > -2 and spot[1] < 62 and spot[2] > 8 and spot[2] < 92), "planta em lugar construído")
	end
end

do
	-- Manchas: mesmos lugares livres, mas agrupados em poucos centros
	local paths = { { { -100, 0 }, { 100, 0 } } }
	local rects = { { minX = 0, maxX = 60, minZ = 10, maxZ = 90 } }
	local bounds = { minX = -100, maxX = 100, minZ = -100, maxZ = 100 }
	local spots = Scatter.clusterSpots(sequence(11), 60, bounds, rects, paths, 8, 3, 6)
	assert(#spots == 60, "faltaram lugares na mancha: " .. #spots)
	for _, spot in spots do
		assert(spot[1] >= bounds.minX and spot[1] <= bounds.maxX and spot[2] >= bounds.minZ and spot[2] <= bounds.maxZ, "mancha fora dos limites")
		assert(distance(spot[1], spot[2], paths[1]) >= 8, "planta no caminho")
		assert(not (spot[1] > -2 and spot[1] < 62 and spot[2] > 8 and spot[2] < 92), "planta em lugar construído")
	end
	-- Com espalhamento zero, tudo cai sobre os poucos centros pedidos
	local tight = Scatter.clusterSpots(sequence(7), 20, bounds, {}, paths, 8, 2, 0)
	assert(#tight == 20, "faltaram lugares na mancha apertada: " .. #tight)
	local seen = {}
	for _, spot in tight do
		seen[spot[1] .. "," .. spot[2]] = true
	end
	local distinct = 0
	for _ in seen do
		distinct += 1
	end
	assert(distinct <= 2, "mancha com espalhamento zero deveria ter no máximo 2 centros, teve " .. distinct)
end

do
	local plan = Map.build(Geometry, { Gorge, Village, Tunnel, Lakeside, Gardens, Woods, Peaks })
	local blocked = Scatter.blocked(plan)
	local function isBlocked(x, z)
		for _, r in blocked do
			if x > r.minX and x < r.maxX and z > r.minZ and z < r.maxZ then
				return true
			end
		end
		return false
	end
	for _, point in { { 0, 0 }, { -170, -250 }, { 0, 140 }, { 222, 153 }, { 100, 310 }, { 0, 470 }, { 430, 160 }, { -290, 245 }, { 0, -800 } } do
		assert(isBlocked(point[1], point[2]), string.format("plantas poderiam nascer em (%d, %d)", point[1], point[2]))
	end
	assert(not isBlocked(-350, -200) and not isBlocked(300, -150), "o campo aberto ficou bloqueado")
end

print("trim: OK")
