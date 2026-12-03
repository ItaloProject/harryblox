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

local CELL = 2 -- lado da grade usada para achar as salas
local MAX_SHARE = 0.25 -- sala maior que isso da planta é vazamento: fica sem cor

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

	-- Acha as salas: a grade do andar é pintada com paredes e portas, e cada região
	-- fechada que guarda um destino vira um ou mais retângulos do tipo do destino
	local function roomsOf(id, bounds, rects, found)
		local cols = math.ceil((bounds.maxX - bounds.minX) / CELL)
		local rows = math.ceil((bounds.maxZ - bounds.minZ) / CELL)
		local blocked = {}
		for _, r in rects do
			if r.k == "parede" or r.k == "porta" then
				local i0 = math.max(math.floor((r.x0 - bounds.minX) / CELL), 0)
				local i1 = math.min(math.ceil((r.x1 - bounds.minX) / CELL) - 1, cols - 1)
				local j0 = math.max(math.floor((r.z0 - bounds.minZ) / CELL), 0)
				local j1 = math.min(math.ceil((r.z1 - bounds.minZ) / CELL) - 1, rows - 1)
				for j = j0, j1 do
					for i = i0, i1 do
						blocked[j * cols + i] = true
					end
				end
			end
		end

		-- a região não atravessa a borda de um segredo (o túnel é outra sala, mesmo
		-- depois de achado e sem parede entre ele e o vestíbulo)
		local base = floorInfo(id).feet
		local zone = {}
		if base < 0 then
			for j = 0, rows - 1 do
				for i = 0, cols - 1 do
					zone[j * cols + i] = MapData.secretAt(bounds.minX + (i + 0.5) * CELL, base + 3, bounds.minZ + (j + 0.5) * CELL) or false
				end
			end
		end

		-- cada célula livre recebe o número da sua região
		local region, sizes, spans, count = {}, {}, {}, 0
		for start = 0, cols * rows - 1 do
			if not blocked[start] and not region[start] then
				count += 1
				local size, queue, head = 0, { start }, 1
				local span = { i0 = cols, i1 = -1, j0 = rows, j1 = -1 }
				region[start] = count
				while head <= #queue do
					local cell = queue[head]
					head += 1
					size += 1
					local i, j = cell % cols, cell // cols
					span.i0, span.i1 = math.min(span.i0, i), math.max(span.i1, i)
					span.j0, span.j1 = math.min(span.j0, j), math.max(span.j1, j)
					for _, n in { i > 0 and cell - 1 or -1, i < cols - 1 and cell + 1 or -1, j > 0 and cell - cols or -1, j < rows - 1 and cell + cols or -1 } do
						if n >= 0 and not blocked[n] and not region[n] and zone[n] == zone[cell] then
							region[n] = count
							table.insert(queue, n)
						end
					end
				end
				sizes[count] = size
				spans[count] = span
			end
		end

		-- o tipo de cada região vem dos destinos que estão nela
		local owner = {}
		for _, place in MapData.visiblePlaces(found) do
			if place.floor == id then
				local pi = math.floor((place.x - bounds.minX) / CELL)
				local pj = math.floor((place.z - bounds.minZ) / CELL)
				local at
				for radius = 0, 3 do
					for dj = -radius, radius do
						for di = -radius, radius do
							local i, j = pi + di, pj + dj
							if not at and i >= 0 and i < cols and j >= 0 and j < rows and region[j * cols + i] then
								at = region[j * cols + i]
							end
						end
					end
				end
				if at then
					local mine = owner[at]
					if not mine then
						owner[at] = { kind = place.kind, order = place.order }
					elseif mine.kind ~= place.kind and place.kind ~= "circulacao" then
						if mine.kind == "circulacao" then
							owner[at] = { kind = place.kind, order = place.order }
						else
							mine.mixed = true
						end
					end
				end
			end
		end

		local limit = cols * rows * MAX_SHARE
		local rooms = {}
		for number, mine in owner do
			if not mine.mixed and sizes[number] <= limit then
				-- runs de cada linha, fundidos com a linha de cima quando têm o mesmo vão
				local open = {}
				local function close(run)
					table.insert(rooms, {
						x0 = bounds.minX + run.i0 * CELL, x1 = bounds.minX + (run.i1 + 1) * CELL,
						z0 = bounds.minZ + run.j0 * CELL, z1 = bounds.minZ + (run.j1 + 1) * CELL,
						k = mine.kind, order = mine.order, n = number,
					})
				end
				for j = 0, rows - 1 do
					local now = {}
					local i = 0
					while i < cols do
						if region[j * cols + i] == number then
							local i0 = i
							while i + 1 < cols and region[j * cols + i + 1] == number do
								i += 1
							end
							local key = i0 .. ":" .. i
							local run = open[key]
							if run then
								run.j1 = j
								open[key] = nil
							else
								run = { i0 = i0, i1 = i, j0 = j, j1 = j }
							end
							now[key] = run
						end
						i += 1
					end
					for _, run in open do
						close(run)
					end
					open = now
				end
				for _, run in open do
					close(run)
				end
			end
		end
		table.sort(rooms, function(a, b)
			if a.z0 ~= b.z0 then
				return a.z0 < b.z0
			end
			return a.x0 < b.x0
		end)

		-- corredores sem destino ganham o nome genérico (só nos andares do castelo, onde
		-- uma região fechada e estreita é de fato um corredor)
		local labels = {}
		if base >= 0 then
			for number, span in spans do
				local width, depth = (span.i1 - span.i0 + 1) * CELL, (span.j1 - span.j0 + 1) * CELL
				local thin, long = math.min(width, depth), math.max(width, depth)
				local edge = span.i0 == 0 or span.j0 == 0 or span.i1 == cols - 1 or span.j1 == rows - 1
				if not owner[number] and not edge and thin >= 8 and thin <= 16 and long >= 40 and sizes[number] * CELL * CELL >= thin * long * 0.8 then
					table.insert(labels, {
						name = "Corredor", x = bounds.minX + (span.i0 + span.i1 + 1) / 2 * CELL, z = bounds.minZ + (span.j0 + span.j1 + 1) / 2 * CELL,
						w = width, h = depth,
					})
				end
			end
			table.sort(labels, function(a, b)
				if a.z ~= b.z then
					return a.z < b.z
				end
				return a.x < b.x
			end)
		end
		return rooms, labels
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
		return { bounds = table.clone(WORLD), rects = rects, circles = circles, lines = lines, rooms = {}, labels = {} }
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
		local rooms, labels = roomsOf(id, bounds, rects, found)
		return { bounds = bounds, rects = rects, circles = {}, lines = {}, rooms = rooms, labels = labels }
	end

	-- O mundo não muda durante a partida: cada andar só é calculado de novo quando
	-- muda o conjunto de segredos descobertos. Quem chama não deve alterar o resultado
	local cache = {}
	local function cached(id, world, found)
		local key = id .. "|" .. table.concat(MapData.list(found), ",")
		local drawing = cache[key]
		if not drawing then
			drawing = build(id, world, found)
			cache[key] = drawing
		end
		return drawing
	end

	return { build = build, cached = cached }
end
