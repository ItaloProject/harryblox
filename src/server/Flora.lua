--// Vegetação: árvores, arbustos, flores, pedras, beiras de caminho e juncos.
--// Nada daqui bloqueia passagem nem feitiços, a não ser os troncos
local Kit = require(script.Parent:WaitForChild("BuildKit"))
local Scatter = require(script.Parent:WaitForChild("Scatter"))
local Lakeside = require(script.Parent:WaitForChild("regions"):WaitForChild("Lakeside"))

local Flora = {}

local GRASS = Enum.Material.Grass
local SLATE = Enum.Material.Slate
local WOOD = Enum.Material.Wood
local PLASTIC = Enum.Material.SmoothPlastic

local BARK = Color3.fromRGB(104, 74, 50)
local LEAVES = {
	Color3.fromRGB(62, 118, 58),
	Color3.fromRGB(84, 140, 62),
	Color3.fromRGB(48, 104, 76),
	Color3.fromRGB(116, 138, 54),
	Color3.fromRGB(176, 128, 52), -- outono
}
local PINE = Color3.fromRGB(42, 92, 68)
local SNOW = Color3.fromRGB(228, 238, 248)
local PETALS = {
	Color3.fromRGB(236, 120, 150),
	Color3.fromRGB(240, 200, 70),
	Color3.fromRGB(170, 130, 235),
	Color3.fromRGB(240, 240, 232),
	Color3.fromRGB(225, 90, 70),
}
local STONES = {
	Color3.fromRGB(128, 122, 114),
	Color3.fromRGB(106, 104, 104),
	Color3.fromRGB(146, 136, 122),
}

local function pick(random, list)
	return list[random:NextInteger(1, #list)]
end

local function shade(color, amount)
	return color:Lerp(if amount > 0 then Color3.new(1, 1, 0.85) else Color3.new(0, 0, 0.05), math.abs(amount))
end

local function leaves(parent, center, size, color)
	return Kit.decor(Kit.ellipsoid(parent, "Folhas", center, size, color, GRASS))
end

-- Detalhe pequeno: não projeta sombra, para pesar menos
local function small(part)
	part.CastShadow = false
	return Kit.decor(part)
end

local function broadleaf(parent, random, position, height, width)
	Kit.column(parent, "Tronco", position, width, height, BARK, WOOD)
	Kit.decor(Kit.column(parent, "Raiz", position, width * 1.5, 1.1, shade(BARK, -0.15), WOOD))

	local color = pick(random, LEAVES)
	local crown = random:NextNumber(8.5, 12.5)
	local top = position + Vector3.new(0, height + 1.5, 0)
	leaves(parent, top, Vector3.new(crown, crown * 0.75, crown), color)
	leaves(parent, top + Vector3.new(0.8, crown * 0.36, -0.5), Vector3.new(crown * 0.66, crown * 0.5, crown * 0.66), shade(color, 0.13))
	local turn = random:NextNumber(0, math.pi * 2)
	for i = 0, 2 do
		local angle = turn + i * math.pi * 2 / 3
		local offset = Vector3.new(math.cos(angle) * crown * 0.4, random:NextNumber(-2, 0), math.sin(angle) * crown * 0.4)
		local size = crown * random:NextNumber(0.5, 0.66)
		leaves(parent, top + offset, Vector3.new(size, size * 0.74, size), shade(color, if i == 0 then -0.12 else 0.05))
	end
end

local function pine(parent, random, position, height, width, snowy)
	Kit.column(parent, "Tronco", position, width * 0.85, height * 0.7, shade(BARK, -0.2), WOOD)
	local spread = random:NextNumber(7.5, 10)
	local color = shade(PINE, random:NextNumber(-0.12, 0.1))
	local y = height * 0.38
	for i = 0, 3 do
		local size = spread * (1 - i * 0.2)
		local tint = if snowy and i >= 2 then SNOW else shade(color, i * 0.05)
		leaves(parent, position + Vector3.new(0, y, 0), Vector3.new(size, size * 0.46, size), tint)
		y += size * 0.3
	end
	leaves(parent, position + Vector3.new(0, y + 1, 0), Vector3.new(spread * 0.2, spread * 0.42, spread * 0.2), if snowy then SNOW else color)
end

function Flora.tree(parent, random, position)
	local height = random:NextNumber(10, 17)
	local width = random:NextNumber(0.9, 1.5)
	-- Ao norte, rumo aos picos, só pinheiros, com neve no alto dos mais próximos
	if position.Z < -330 or random:NextNumber() < 0.28 then
		pine(parent, random, position, height, width, position.Z < -560)
	else
		broadleaf(parent, random, position, height, width)
	end
end

local function bush(parent, random, position, color)
	local base = color or shade(pick(random, LEAVES), -0.05)
	local size = random:NextNumber(2.2, 4)
	local main = leaves(parent, position + Vector3.new(0, size * 0.3, 0), Vector3.new(size, size * 0.8, size), base)
	main.CastShadow = false
	for _ = 1, 2 do
		local other = size * random:NextNumber(0.55, 0.75)
		local offset = Vector3.new(random:NextNumber(-0.6, 0.6) * size, other * 0.28, random:NextNumber(-0.6, 0.6) * size)
		leaves(parent, position + offset, Vector3.new(other, other * 0.78, other), shade(base, random:NextNumber(-0.1, 0.14))).CastShadow = false
	end
end

local function flowers(parent, random, position)
	small(Kit.ellipsoid(parent, "Tufo", position + Vector3.new(0, 0.15, 0), Vector3.new(3.2, 0.7, 3.2), Color3.fromRGB(82, 132, 58), GRASS))
	local color = pick(random, PETALS)
	for _ = 1, 4 do
		local offset = Vector3.new(random:NextNumber(-1.4, 1.4), random:NextNumber(0.55, 1), random:NextNumber(-1.4, 1.4))
		small(Kit.ball(parent, "Flor", position + offset, random:NextNumber(0.35, 0.6), color, PLASTIC))
	end
end

local function rock(parent, random, position, size)
	local turn = CFrame.Angles(random:NextNumber(-0.25, 0.25), random:NextNumber(0, math.pi), random:NextNumber(-0.25, 0.25))
	local part = Kit.ellipsoid(parent, "Pedra", position, size, pick(random, STONES), SLATE)
	part.CFrame = CFrame.new(position) * turn
	return small(part)
end

local function meadow(parent, random, plan, paths)
	local blocked = Scatter.blocked(plan)
	local function nextNumber()
		return random:NextNumber()
	end
	local function spots(count, bounds, clearance)
		return Scatter.spots(nextNumber, count, bounds, blocked, paths, clearance)
	end
	-- Mesmo total de plantas, mas em manchas: o campo deixa de parecer ponto espalhado
	local function clustered(count, bounds, clearance, clusters, spread)
		return Scatter.clusterSpots(nextNumber, count, bounds, blocked, paths, clearance, clusters, spread)
	end
	local wide = { minX = -640, maxX = 640, minZ = -660, maxZ = 660 }
	local near = { minX = -420, maxX = 420, minZ = -320, maxZ = 400 } -- onde mais se anda

	for _, spot in clustered(170, wide, 9, 22, 14) do
		bush(parent, random, Vector3.new(spot[1], 0, spot[2]))
	end
	for _, spot in clustered(90, near, 9, 14, 12) do
		bush(parent, random, Vector3.new(spot[1], 0, spot[2]))
	end
	for _, bounds in { { wide, 110, 20, 10 }, { near, 190, 24, 10 } } do
		for _, spot in clustered(bounds[2], bounds[1], 7.5, bounds[3], bounds[4]) do
			flowers(parent, random, Vector3.new(spot[1], 0, spot[2]))
		end
	end
	for _, spot in spots(140, wide, 8) do
		local size = random:NextNumber(1.6, 5)
		rock(parent, random, Vector3.new(spot[1], size * 0.15, spot[2]), Vector3.new(size, size * 0.65, size * 0.8))
		rock(parent, random, Vector3.new(spot[1] + size * 0.7, 0.2, spot[2] + size * 0.3), Vector3.new(size * 0.4, size * 0.3, size * 0.4))
	end
end

-- Sebes floridas ao pé das muralhas
local function hedges(parent, random)
	local function plant(x, z)
		bush(parent, random, Vector3.new(x, 0, z), Color3.fromRGB(70, 120, 60))
		if random:NextNumber() < 0.45 then
			local offset = Vector3.new(random:NextNumber(-1.5, 1.5), random:NextNumber(1.8, 2.4), random:NextNumber(-1.5, 1.5))
			small(Kit.ball(parent, "Flor", Vector3.new(x, 0, z) + offset, 0.7, pick(random, PETALS), PLASTIC))
		end
	end
	for x = 30, 126, 6 do
		plant(x, 124.5)
		plant(-x, 124.5)
	end
	for z = -208, 52, 7 do
		plant(-183, z)
		plant(183, z)
	end
end

local function borders(parent, random, plan, paths)
	local segments = {}
	for _, path in paths do
		table.insert(segments, path)
	end
	for _, stone in Scatter.pathStones(segments, 6.5, 5.2, plan.holes) do
		local size = Vector3.new(random:NextNumber(1, 1.9), random:NextNumber(0.5, 0.9), random:NextNumber(1, 1.9))
		rock(parent, random, Vector3.new(stone[1], 0.15, stone[2]), size)
	end
end

-- Juncos e vitórias-régias nas margens, longe dos píeres (que ficam a oeste)
local function shore(parent, random)
	local center, radius = Lakeside.Center, Lakeside.Radius
	local function at(angle, distance, y)
		return Vector3.new(center.x + math.cos(angle) * distance, y, center.z + math.sin(angle) * distance)
	end
	for i = 0, 55 do
		local angle = math.rad(-130 + i * 260 / 55 + random:NextNumber(-2, 2))
		local base = at(angle, radius - random:NextNumber(1.5, 4), -0.6)
		for _ = 1, 4 do
			local offset = Vector3.new(random:NextNumber(-1.2, 1.2), 0, random:NextNumber(-1.2, 1.2))
			local height = random:NextNumber(2.4, 4.6)
			small(Kit.column(parent, "Junco", base + offset, 0.12, height, Color3.fromRGB(110, 146, 70), GRASS))
			if random:NextNumber() < 0.3 then
				small(Kit.column(parent, "Taboa", base + offset + Vector3.new(0, height, 0), 0.25, 0.9, Color3.fromRGB(110, 70, 40), WOOD))
			end
		end
	end
	for _ = 1, 46 do
		local angle = math.rad(random:NextNumber(-120, 120))
		local spot = at(angle, radius - random:NextNumber(7, 30), 0.08)
		local pad = small(Kit.column(parent, "VitoriaRegia", spot, random:NextNumber(0.8, 1.8), 0.12, Color3.fromRGB(64, 128, 70), GRASS))
		if random:NextNumber() < 0.3 then
			small(Kit.ball(parent, "FlorDagua", pad.Position + Vector3.new(0, 0.35, 0), 0.7, Color3.fromRGB(240, 180, 205), PLASTIC))
		end
	end
end

-- paths = { { {x,z}, {x,z} } } como na planta das regiões
function Flora.decorate(parent, random, plan)
	meadow(parent, random, plan, plan.paths)
	hedges(parent, random)
	borders(parent, random, plan, plan.paths)
	shore(parent, random)
end

return Flora
