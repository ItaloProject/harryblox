--// Desenha as plantas do mapa a partir das mesmas peças que montam o mundo.
--// Luau puro. Recebe MapData para esconder os segredos ainda não achados
local MapDraw = {}

local WORLD = { minX = -520, maxX = 390, minZ = -840, maxZ = 630 }

local function starts(name, prefix)
	return string.sub(name, 1, #prefix) == prefix
end

local function isWall(name)
	return starts(name, "Parede") or starts(name, "Muralha") or starts(name, "Muro") or name == "Casa" or name == "Grade"
end

local function clip(bounds, rect)
	rect.x0, rect.x1 = math.max(rect.x0, bounds.minX), math.min(rect.x1, bounds.maxX)
	rect.z0, rect.z1 = math.max(rect.z0, bounds.minZ), math.min(rect.z1, bounds.maxZ)
	return rect.x1 > rect.x0 and rect.z1 > rect.z0
end

return function(MapData)
	local function floorInfo(id)
		for _, floor in MapData.Floors do
			if floor.id == id then
				return floor
			end
		end
		return nil
	end

	local function outdoors(world)
		local rects, circles, lines = {}, {}, {}
		local function add(b, k)
			local rect = { x0 = b.minX, x1 = b.maxX, z0 = b.minZ, z1 = b.maxZ, k = k }
			if clip(WORLD, rect) then
				table.insert(rects, rect)
			end
		end
		for _, op in world.terrain do
			if op.kind == "box" and op.material == "Air" and op.minY < -30 then
				add(op, "vazio") -- desfiladeiro
			elseif op.kind == "cylinder" and op.material == "Water" then
				table.insert(circles, { x = op.x, z = op.z, r = op.radius })
			end
		end
		for _, piece in world.pieces do
			local b, name = piece.box, piece.name
			if b.maxY > 3 and b.minY < 3 and isWall(name) then
				add(b, "parede")
			elseif starts(name, "Ponte") or string.find(name, "Pier") then
				add(b, "ponte")
			end
		end
		for _, path in world.paths do
			table.insert(lines, { x0 = path[1][1], z0 = path[1][2], x1 = path[2][1], z1 = path[2][2] })
		end
		return { bounds = table.clone(WORLD), rects = rects, circles = circles, lines = lines }
	end

	local function build(id, world, found)
		if id == "mundo" then
			return outdoors(world)
		end
		local base = floorInfo(id).feet
		local underground = base < 0
		local rects = {}
		local function hidden(x, z)
			local secret = MapData.secretAt(x, base + 3, z)
			return secret ~= nil and not found[secret]
		end
		local function add(minX, maxX, minZ, maxZ, k, cover)
			local x, z = (minX + maxX) / 2, (minZ + maxZ) / 2
			local c = MapData.Castle
			if not underground and (x < c.minX or x > c.maxX or z < c.minZ or z > c.maxZ) then
				return
			end
			if not cover and underground and hidden(x, z) then
				return
			end
			table.insert(rects, { x0 = minX, x1 = maxX, z0 = minZ, z1 = maxZ, k = k, cover = cover })
		end
		for _, piece in world.pieces do
			local b, name = piece.box, piece.name
			local blocks = b.minY < base + 5 and b.maxY > base + 2.5
			if starts(name, "Escada") then
				if b.maxY > base + 0.5 and b.maxY <= base + 23 and b.minY >= base - 2 then
					add(b.minX, b.maxX, b.minZ, b.maxZ, "escada")
				end
			elseif blocks and isWall(name) then
				add(b.minX, b.maxX, b.minZ, b.maxZ, "parede")
			elseif blocks and (name == "GuardaCorpo" or name == "Parapeito") then
				add(b.minX, b.maxX, b.minZ, b.maxZ, "grade")
			end
		end
		for _, door in world.doors do
			if math.abs(door.base - base) < 3 and door.kind ~= "locked" then
				local half, thick = door.width / 2, door.thickness / 2
				if door.axis == "x" then
					add(door.center - half, door.center + half, door.at - thick, door.at + thick, "porta")
				else
					add(door.at - thick, door.at + thick, door.center - half, door.center + half, "porta")
				end
			end
		end
		if underground then
			for _, secret in MapData.Secrets do
				if secret.cover and not found[secret.id] then
					local b = secret.cover
					add(b.minX, b.maxX, b.minZ, b.maxZ, "parede", true)
				end
			end
		end
		local bounds
		if underground then
			bounds = { minX = math.huge, maxX = -math.huge, minZ = math.huge, maxZ = -math.huge }
			for _, r in rects do
				bounds.minX, bounds.maxX = math.min(bounds.minX, r.x0), math.max(bounds.maxX, r.x1)
				bounds.minZ, bounds.maxZ = math.min(bounds.minZ, r.z0), math.max(bounds.maxZ, r.z1)
			end
		else
			bounds = table.clone(MapData.Castle)
			local kept = {}
			for _, r in rects do
				if clip(bounds, r) then
					table.insert(kept, r)
				end
			end
			rects = kept
		end
		return { bounds = bounds, rects = rects, circles = {}, lines = {} }
	end

	return { build = build }
end
