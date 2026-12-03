--// Acabamentos: molduras de janela, rodapés e cornijas, telhado cônico e barra
--// de tapete. Luau puro (sem tipos do Roblox), para ser testado fora do Studio.
--// Caixas no formato { minX, maxX, minY, maxY, minZ, maxZ }
local Trim = {}

local function box(minX, maxX, minY, maxY, minZ, maxZ)
	return { minX = minX, maxX = maxX, minY = minY, maxY = maxY, minZ = minZ, maxZ = maxZ }
end

-- Peças em volta de um vidro em pé: peitoril, verga, ombreiras e pinázios
function Trim.window(glass)
	local dx, dy, dz = glass.maxX - glass.minX, glass.maxY - glass.minY, glass.maxZ - glass.minZ
	local thinX = dx < dz
	local width = if thinX then dz else dx
	if dy <= math.min(dx, dz) or width < 1.5 or dy < 1.5 then
		return {}
	end
	local a0, a1 = glass.minX, glass.maxX
	local d0, d1 = glass.minZ, glass.maxZ
	if thinX then
		a0, a1, d0, d1 = glass.minZ, glass.maxZ, glass.minX, glass.maxX
	end

	local parts = {}
	local function add(name, along0, along1, minY, maxY, out)
		local part
		if thinX then
			part = box(d0 - out, d1 + out, minY, maxY, along0, along1)
		else
			part = box(along0, along1, minY, maxY, d0 - out, d1 + out)
		end
		table.insert(parts, { name = name, box = part })
	end

	local y0, y1 = glass.minY, glass.maxY
	add("Peitoril", a0 - 0.5, a1 + 0.5, y0 - 0.5, y0, 0.35)
	add("Verga", a0 - 0.4, a1 + 0.4, y1, y1 + 0.55, 0.22)
	add("Ombreira", a0 - 0.35, a0 + 0.05, y0, y1, 0.15)
	add("Ombreira", a1 - 0.05, a1 + 0.35, y0, y1, 0.15)
	-- Quanto maior a janela, mais divisões, como um vitral
	local transoms = math.clamp(math.floor(dy / 4.5), 1, 3)
	for i = 1, transoms do
		local y = y0 + dy * (if transoms == 1 then 0.64 else i / (transoms + 1))
		add("Pinazio", a0, a1, y - 0.1, y + 0.1, 0.08)
	end
	local mullions = math.min(math.floor(width / 3.5), 2)
	for i = 1, mullions do
		local along = a0 + width * i / (mullions + 1)
		add("Pinazio", along - 0.1, along + 0.1, y0, y1, 0.08)
	end
	return parts
end

local WALLS = {
	wall = { base = "Soco", height = 1.4, out = 0.35, cornice = 0.45 },
	innerWall = { base = "Rodape", height = 0.9, out = 0.15, cornice = 0.25 },
}

-- Painel em relevo nas paredes internas: laje fina e saliente, na faixa baixa
-- (acima do rodapé), para não bater com quadros nem janelas. Uma nas duas faces,
-- distribuídas por igual ao longo da parede.
local function panels(piece)
	local b = piece.box
	local runX = (b.maxX - b.minX) > (b.maxZ - b.minZ)
	local length = if runX then b.maxX - b.minX else b.maxZ - b.minZ
	if length < 9 or (b.maxY - b.minY) < 5.5 then
		return {}
	end
	local y0, y1 = b.minY + 1.4, math.min(b.minY + 4.4, b.maxY - 0.5)
	local width, gap, out = 6, 4, 0.16
	local list = {}
	local function slab(along)
		if runX then
			table.insert(list, box(along - width / 2, along + width / 2, y0, y1, b.minZ - out, b.minZ))
			table.insert(list, box(along - width / 2, along + width / 2, y0, y1, b.maxZ, b.maxZ + out))
		else
			table.insert(list, box(b.minX - out, b.minX, y0, y1, along - width / 2, along + width / 2))
			table.insert(list, box(b.maxX, b.maxX + out, y0, y1, along - width / 2, along + width / 2))
		end
	end
	local start = if runX then b.minX else b.minZ
	-- quantos cabem deixando ao menos 1,5 em cada ponta
	local count = math.floor((length + 1) / (width + gap))
	local first = start + (length - count * width - (count - 1) * gap) / 2 + width / 2
	for i = 0, count - 1 do
		slab(first + i * (width + gap))
	end
	return list
end

-- Retira os painéis que atravessam algum objeto (placa, prateleira, janela,
-- escada...). Encostar não conta, para a própria parede não retirá-los
function Trim.clear(list, obstacles)
	local free = {}
	for _, trim in list do
		local a, hit = trim.box, false
		for _, b in obstacles do
			if
				math.min(a.maxX, b.maxX) - math.max(a.minX, b.minX) > 0.01
				and math.min(a.maxY, b.maxY) - math.max(a.minY, b.minY) > 0.01
				and math.min(a.maxZ, b.maxZ) - math.max(a.minZ, b.minZ) > 0.01
			then
				hit = true
				break
			end
		end
		if not hit then
			table.insert(free, trim)
		end
	end
	return free
end

-- Quadros e uniforme ---------------------------------------------------------
-- Medidas na tela do quadro: along = para o lado, drop = para baixo do centro

Trim.MOON = { along = -1.2, drop = -1.6 }

-- Uma estrela por coluna do céu, longe da lua e acima da silhueta do castelo.
-- random() devolve um número entre 0 e 1
function Trim.stars(random, count)
	local stars = {}
	for i = 1, count do
		local along = -2 + (i - 0.5 + (random() - 0.5) * 0.6) * 4 / count
		local drop = -2.5 + random() * 2.6
		if math.abs(along - Trim.MOON.along) <= 0.7 and math.abs(drop - Trim.MOON.drop) <= 0.7 then
			drop = -0.5 + random() * 0.6
		end
		table.insert(stars, { along = along, drop = drop })
	end
	return stars
end

-- Losango em faixas, de cima para baixo (as peças do Roblox são retas)
function Trim.diamond()
	local strips = {}
	for i = -3, 3 do
		table.insert(strips, { halfWidth = 0.28 * (4 - math.abs(i)), halfHeight = 0.2, drop = i * 0.4 })
	end
	return strips
end

-- Esmalte de cada Ordem e a cor do emblema que aparece sobre ele
Trim.CRESTS = {
	{ field = { 214, 172, 60 }, emblem = { 60, 35, 20 } }, -- Sol
	{ field = { 45, 85, 145 }, emblem = { 215, 180, 90 } }, -- Maré
	{ field = { 50, 100, 60 }, emblem = { 215, 180, 90 } }, -- Bosque
	{ field = { 150, 55, 40 }, emblem = { 215, 180, 90 } }, -- Brasa
}

-- Dois picos em degraus que partem do topo da terra, com neve no alto
function Trim.mountain()
	local layers = {}
	local function peak(index, along, halfHeight, widths)
		local ground = 0.7
		for i, halfWidth in widths do
			table.insert(layers, {
				peak = index, along = along, halfWidth = halfWidth, halfHeight = halfHeight,
				drop = ground - halfHeight, snow = i == #widths,
			})
			ground -= halfHeight * 2
		end
	end
	peak(1, -0.7, 0.25, { 1.5, 1.2, 0.9, 0.6, 0.3 })
	peak(2, 0.95, 0.2, { 1.3, 1, 0.7, 0.35 })
	return layers
end

-- Peito do uniforme: broche no alto, entre as lapelas, e brasão ao lado delas.
-- lapel é a do lado direito; a esquerda é o espelho
function Trim.chest(width, height)
	return {
		brooch = { x = 0, y = height * 0.28, width = 0.3, height = 0.3 },
		lapel = { x = 0.28, y = 0.1, width = 0.18, tilt = math.rad(14) },
		crest = { x = width * 0.36, y = height * 0.09, side = math.min(width, height) * 0.2 },
	}
end

local function stacked(below, above)
	return math.abs(above.minY - below.maxY) < 0.1
		and math.min(below.maxX, above.maxX) - math.max(below.minX, above.minX) > 0.1
		and math.min(below.maxZ, above.maxZ) - math.max(below.minZ, above.minZ) > 0.1
end

local function grow(b, out, minY, maxY)
	return box(b.minX - out, b.maxX + out, minY, maxY, b.minZ - out, b.maxZ + out)
end

-- Rodapé nas paredes que partem de um dos pisos e cornija no topo das paredes
-- que não têm outra por cima. pieces = peças da planta; floors = alturas dos pisos
function Trim.walls(pieces, floors)
	local walls = {}
	for _, piece in pieces do
		if WALLS[piece.style] then
			table.insert(walls, piece)
		end
	end

	local trims = {}
	for _, piece in walls do
		local b, look = piece.box, WALLS[piece.style]
		local height = b.maxY - b.minY
		local covered = false
		for _, other in walls do
			if other ~= piece and stacked(b, other.box) then
				covered = true
				break
			end
		end
		if not covered and height >= 1.5 then
			table.insert(trims, { name = "Cornija", style = piece.style, box = grow(b, look.cornice, b.maxY - 0.8, b.maxY + 0.1) })
		end
		for _, floor in floors do
			if math.abs(b.minY - floor) < 0.1 and height >= 3 then
				table.insert(trims, { name = look.base, style = piece.style, box = grow(b, look.out, b.minY, b.minY + look.height) })
				-- só paredes que partem do piso: acima das portas não vai painel
				if piece.style == "innerWall" then
					for _, panel in panels(piece) do
						table.insert(trims, { name = "Painel", style = piece.style, box = panel })
					end
				end
				break
			end
		end
	end
	return trims
end

-- Cone liso de vários lados: duas cunhas (triângulos retângulos) por lado.
-- Cada uma vem como { pos, up, back, sizeY, sizeZ }, com a base centrada em 0,0,0
function Trim.cone(radius, height, sides)
	local faces = {}
	local step = math.pi * 2 / sides
	local inner = radius * math.cos(step / 2)
	local half = radius * math.sin(step / 2)
	local slant = math.sqrt(height * height + inner * inner)
	for i = 0, sides - 1 do
		local angle = (i + 0.5) * step
		local cos, sin = math.cos(angle), math.sin(angle)
		local middle = { cos * inner, 0, sin * inner }
		local up = { -cos * inner / slant, height / slant, -sin * inner / slant }
		for _, side in { 1, -1 } do
			local back = { sin * side, 0, -cos * side }
			local pos = {}
			for k = 1, 3 do
				pos[k] = middle[k] + up[k] * slant / 2 - back[k] * half / 2
			end
			table.insert(faces, { pos = pos, up = up, back = back, sizeY = slant, sizeZ = half })
		end
	end
	return faces
end

-- Quatro filetes em volta de um tapete
function Trim.rug(rug)
	local wide = 0.35
	local minY, maxY = rug.maxY - 0.05, rug.maxY + 0.03
	local function edge(minX, maxX, minZ, maxZ)
		return { name = "BarraDoTapete", box = box(minX, maxX, minY, maxY, minZ, maxZ) }
	end
	return {
		edge(rug.minX, rug.maxX, rug.minZ, rug.minZ + wide),
		edge(rug.minX, rug.maxX, rug.maxZ - wide, rug.maxZ),
		edge(rug.minX, rug.minX + wide, rug.minZ + wide, rug.maxZ - wide),
		edge(rug.maxX - wide, rug.maxX, rug.minZ + wide, rug.maxZ - wide),
	}
end

-- Encosto e braços sobre um assento. back = lado do encosto:
-- "minX", "maxX", "minZ" ou "maxZ"
function Trim.seat(seat, back)
	local alongX = back == "minZ" or back == "maxZ" -- o encosto corre em x
	local low = back == "minX" or back == "minZ"
	local a0, a1 = seat.minX, seat.maxX
	local d0, d1 = seat.minZ, seat.maxZ
	if not alongX then
		a0, a1, d0, d1 = seat.minZ, seat.maxZ, seat.minX, seat.maxX
	end
	local function part(name, along0, along1, depth0, depth1, height)
		local b
		if alongX then
			b = box(along0, along1, seat.maxY, seat.maxY + height, depth0, depth1)
		else
			b = box(depth0, depth1, seat.maxY, seat.maxY + height, along0, along1)
		end
		return { name = name, box = b }
	end
	local rest0, rest1 = if low then d0 else d1 - 0.8, if low then d0 + 0.8 else d1
	local front0, front1 = if low then rest1 else d0, if low then d1 else rest0
	return {
		part("Encosto", a0, a1, rest0, rest1, 1.8),
		part("BracoDoAssento", a0, a0 + 0.7, front0, front1, 0.9),
		part("BracoDoAssento", a1 - 0.7, a1, front0, front1, 0.9),
	}
end

-- Medalhão de pedra no chão. top = altura acima do piso
function Trim.medallion(radius)
	local discs = {
		{ radius = radius, top = 0.1, look = "gold" },
		{ radius = radius - 0.6, top = 0.14, look = "night" },
		{ radius = radius * 0.28, top = 0.26, look = "gold" },
	}
	local rays = {}
	for i = 0, 7 do
		local long = i % 2 == 0
		table.insert(rays, {
			angle = i * math.pi / 4,
			length = radius * (if long then 0.62 else 0.42),
			distance = radius * (if long then 0.52 else 0.42),
			width = if long then 0.9 else 0.5,
			top = if long then 0.22 else 0.19,
		})
	end
	return discs, rays
end

return Trim
