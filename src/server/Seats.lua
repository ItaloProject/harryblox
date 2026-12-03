--// Onde dá para sentar: bancos, sofás, poltronas, beira das camas e as cadeiras.
--// Luau puro. Cada lugar: { x, y (topo do assento), z, dx, dz (para onde olha) }
local Seats = {}

local FACING = { px = { 1, 0 }, nx = { -1, 0 }, pz = { 0, 1 }, nz = { 0, -1 } }
local BACK = { minX = { 1, 0 }, maxX = { -1, 0 }, minZ = { 0, 1 }, maxZ = { 0, -1 } }

local function alongX(b)
	return (b.maxX - b.minX) >= (b.maxZ - b.minZ)
end

-- Centros de "count" lugares repartidos no lado comprido
local function spread(b, count)
	local spots = {}
	for i = 1, count do
		local t = (i - 0.5) / count
		if alongX(b) then
			table.insert(spots, { b.minX + (b.maxX - b.minX) * t, (b.minZ + b.maxZ) / 2 })
		else
			table.insert(spots, { (b.minX + b.maxX) / 2, b.minZ + (b.maxZ - b.minZ) * t })
		end
	end
	return spots
end

local function length(b)
	return math.max(b.maxX - b.minX, b.maxZ - b.minZ)
end

-- Bancos olham para a mesa mais próxima do mesmo andar
local function towardTable(pieces, b)
	local x, z = (b.minX + b.maxX) / 2, (b.minZ + b.maxZ) / 2
	local best, sign = math.huge, 1
	for _, piece in pieces do
		local o = piece.box
		local table_ = string.find(piece.name, "Mesa") or piece.name == "Carteira" or piece.name == "Bancada"
		if table_ and o.minY >= b.minY - 0.5 and o.minY <= b.minY + 6 then
			-- ponto da mesa mais perto do banco
			local nearX, nearZ = math.clamp(x, o.minX, o.maxX), math.clamp(z, o.minZ, o.maxZ)
			local distance = (nearX - x) ^ 2 + (nearZ - z) ^ 2
			local offset = if alongX(b) then (o.minZ + o.maxZ) / 2 - z else (o.minX + o.maxX) / 2 - x
			if distance < best and math.abs(offset) > 0.1 then
				best, sign = distance, if offset > 0 then 1 else -1
			end
		end
	end
	if alongX(b) then
		return 0, sign
	end
	return sign, 0
end

local function blocked(pieces, minX, maxX, minY, maxY, minZ, maxZ)
	for _, piece in pieces do
		local o = piece.box
		if o.minX < maxX and o.maxX > minX and o.minY < maxY and o.maxY > minY and o.minZ < maxZ and o.maxZ > minZ then
			return true
		end
	end
	return false
end

-- Na cama, senta-se na beira do lado comprido que tiver espaço
local function bedSide(pieces, b)
	local x, z = (b.minX + b.maxX) / 2, (b.minZ + b.maxZ) / 2
	for _, sign in { 1, -1 } do
		local dx, dz = 0, 0
		local sx, sz = x, z
		if alongX(b) then
			dz = sign
			sz = (if sign > 0 then b.maxZ else b.minZ) - sign * 0.6
		else
			dx = sign
			sx = (if sign > 0 then b.maxX else b.minX) - sign * 0.6
		end
		local fx, fz = sx + dx * 2, sz + dz * 2
		if not blocked(pieces, fx - 0.6, fx + 0.6, b.maxY + 0.3, b.maxY + 3.6, fz - 0.6, fz + 0.6) then
			return { x = sx, y = b.maxY, z = sz, dx = dx, dz = dz }
		end
	end
	return nil
end

-- pieces = peças da planta; chairs = cadeiras de enfeite { x, y (piso), z, facing }
function Seats.list(pieces, chairs)
	local seats = {}
	local function add(x, y, z, dx, dz)
		table.insert(seats, { x = x, y = y, z = z, dx = dx, dz = dz })
	end
	for _, piece in pieces do
		local b = piece.box
		if piece.name == "Banco" then
			local dx, dz = towardTable(pieces, b)
			for _, spot in spread(b, math.clamp(math.floor(length(b) / 6), 1, 3)) do
				add(spot[1], b.maxY, spot[2], dx, dz)
			end
		elseif piece.name == "Sofa" or piece.name == "Poltrona" then
			local facing = BACK[piece.back]
			for _, spot in spread(b, if piece.name == "Sofa" then 2 else 1) do
				add(spot[1] + facing[1] * 0.3, b.maxY, spot[2] + facing[2] * 0.3, facing[1], facing[2])
			end
		elseif piece.name == "Cama" or piece.name == "Leito" then
			local seat = bedSide(pieces, b)
			if seat then
				table.insert(seats, seat)
			end
		end
	end
	for _, chair in chairs do
		local facing = FACING[chair.facing]
		add(chair.x, chair.y + 1.8, chair.z, facing[1], facing[2])
	end
	return seats
end

return Seats
