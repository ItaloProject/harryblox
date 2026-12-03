--// Simula um personagem andando pela planta, sem pular
local Walk = {}

local STEP = 0.5 -- distância entre amostras
local CLIMB = 1.2 -- maior subida ou descida por amostra
local HALF = 1 -- meia largura do corpo
local FOOT, HEAD = 1.3, 7 -- faixa do corpo acima do piso que precisa estar livre

local function floorAt(pieces, x, z, y)
	local best = nil
	for _, piece in pieces do
		local b = piece.box
		if x >= b.minX and x <= b.maxX and z >= b.minZ and z <= b.maxZ and b.maxY <= y + CLIMB + 1e-6 then
			if not best or b.maxY > best then
				best = b.maxY
			end
		end
	end
	return best
end

local function blockerAt(pieces, x, z, y)
	for _, piece in pieces do
		local b = piece.box
		if x + HALF > b.minX and x - HALF < b.maxX and z + HALF > b.minZ and z - HALF < b.maxZ
			and y + HEAD > b.minY and y + FOOT < b.maxY then
			return piece.name or "bloco"
		end
	end
	return nil
end

-- start = { x, y, z }; waypoints = { { x, z }, ... }. Devolve ok, mensagem, altura final
function Walk.check(pieces, start, waypoints)
	local x, y, z = start[1], start[2], start[3]
	for _, target in waypoints do
		local dx, dz = target[1] - x, target[2] - z
		local count = math.max(1, math.ceil(math.sqrt(dx * dx + dz * dz) / STEP))
		local fromX, fromZ = x, z
		for i = 1, count do
			x = fromX + dx * i / count
			z = fromZ + dz * i / count
			local where = string.format("(%.1f, %.1f, %.1f)", x, y, z)
			local floor = floorAt(pieces, x, z, y)
			if not floor or floor < y - CLIMB then
				return false, "buraco em " .. where, y
			end
			y = floor
			local blocker = blockerAt(pieces, x, z, y)
			if blocker then
				return false, "bloqueado por " .. blocker .. " em " .. where, y
			end
		end
	end
	return true, "ok", y
end

return Walk
