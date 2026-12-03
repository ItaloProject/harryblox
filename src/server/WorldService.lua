--// Monta o mundo: paisagem, regiões, castelo, spawn, livros e caldeirões em lugares fixos
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local NatureBuilder = require(script.Parent:WaitForChild("NatureBuilder"))
local CastleBuilder = require(script.Parent:WaitForChild("CastleBuilder"))
local RegionBuilder = require(script.Parent:WaitForChild("RegionBuilder"))
local BookService = require(script.Parent:WaitForChild("BookService"))
local PotionService = require(script.Parent:WaitForChild("PotionService"))
local DoorService = require(script.Parent:WaitForChild("DoorService"))
local SeatService = require(script.Parent:WaitForChild("SeatService"))
local TeacherService = require(script.Parent:WaitForChild("TeacherService"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))
local Trim = require(script.Parent:WaitForChild("Trim"))
local Teachers = require(Shared:WaitForChild("Teachers"))

local Geometry = require(script.Parent:WaitForChild("castle"):WaitForChild("Geometry"))
local regions = script.Parent:WaitForChild("regions")
local Map = require(regions:WaitForChild("Map"))
local AREAS = {}
for _, name in { "Gorge", "Village", "Tunnel", "Lakeside", "Gardens", "Woods", "Peaks" } do
	table.insert(AREAS, require(regions:WaitForChild(name)))
end

local WorldService = {}

local function vector(point)
	return Vector3.new(point[1], point[2], point[3])
end

local function inside(zones, point)
	for _, zone in zones do
		if point.X > zone.minX and point.X < zone.maxX and point.Z > zone.minZ and point.Z < zone.maxZ then
			return true
		end
	end
	return false
end

-- O modelo "Baseplate" do Studio traz um chão e um spawn que cobririam o cenário.
-- Remover aqui só vale para a partida; o lugar salvo não muda.
local function removeTemplateObjects()
	for _, name in { "Baseplate", "SpawnLocation" } do
		local object = Workspace:FindFirstChild(name)
		if object then
			object:Destroy()
		end
	end
end

local MEDALLION = {
	gold = { color = Color3.fromRGB(196, 160, 86), material = Enum.Material.Metal },
	night = { color = Color3.fromRGB(52, 50, 82), material = Enum.Material.Slate },
}

-- Rosa dos ventos no piso, marcando o ponto de chegada. floor = centro, no piso
local function medallion(folder, floor)
	local discs, rays = Trim.medallion(7)
	for _, disc in discs do
		local look = MEDALLION[disc.look]
		Kit.decor(Kit.column(folder, "Medalhao", floor, disc.radius, disc.top, look.color, look.material)).CastShadow = false
	end
	local gold = MEDALLION.gold
	for _, ray in rays do
		local part = Kit.box(folder, "PontaDaEstrela", 0, ray.width, 0, 0.1, 0, ray.length, gold.color, gold.material)
		part.CFrame = CFrame.new(floor + Vector3.new(0, ray.top - 0.05, 0))
			* CFrame.Angles(0, ray.angle, 0)
			* CFrame.new(0, 0, -ray.distance)
		Kit.decor(part).CastShadow = false
	end
end

local function createSpawn(folder)
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "Spawn"
	spawnLocation.Anchored = true
	spawnLocation.Size = Vector3.new(12, 0.4, 12)
	spawnLocation.Position = Config.World.SpawnPosition
	spawnLocation.Neutral = true
	-- invisível: quem aparece no chão é o medalhão
	spawnLocation.Transparency = 1
	spawnLocation.CanCollide = false
	spawnLocation.CanQuery = false
	spawnLocation.Parent = folder
	medallion(folder, Config.World.SpawnPosition - Vector3.new(0, spawnLocation.Size.Y / 2, 0))
end

-- Retorna { Folder = pasta do mundo, RandomEnemyPosition = função que sorteia um
-- ponto na floresta, SafeZones = retângulos onde os inimigos não perseguem }
function WorldService.Build()
	removeTemplateObjects()

	local folder = Instance.new("Folder")
	folder.Name = "Mundo"
	folder.Parent = Workspace

	local plan = Map.build(Geometry, AREAS)
	local trunks = NatureBuilder.Build(folder, plan)
	RegionBuilder.Build(folder, plan)
	local castle = CastleBuilder.Build(folder)
	createSpawn(folder)

	local doors = table.clone(castle.doors)
	for _, door in plan.doors do
		table.insert(doors, door)
	end
	DoorService.Init(folder, doors)
	SeatService.Init(folder, castle.seats)

	-- Lugares: os do castelo mais os das regiões
	local books = { ignisBook = castle.ignisBook }
	for name, point in plan.anchors.books do
		books[name] = vector(point)
	end
	for _, book in Config.Books do
		BookService.SpawnBook(folder, books[book.Anchor], book)
	end

	local cauldrons = table.clone(castle.cauldrons)
	for _, point in plan.anchors.cauldrons do
		table.insert(cauldrons, vector(point))
	end
	for _, position in cauldrons do
		PotionService.SpawnCauldron(folder, position)
	end

	local places = table.clone(castle.teachers)
	for id, spot in plan.anchors.teachers do
		places[id] = {
			position = Vector3.new(spot.x, spot.y, spot.z),
			lookAt = Vector3.new(spot.lookX, spot.y, spot.lookZ),
		}
	end
	for _, teacher in Teachers.List do
		local spot = places[teacher.id]
		TeacherService.Spawn(folder, spot.position, spot.lookAt, teacher)
	end

	local random = Random.new()
	local zones = Config.World.ForestZones

	local function randomEnemyPosition()
		for _ = 1, 30 do
			local zone = zones[random:NextInteger(1, #zones)]
			local point = Vector3.new(random:NextNumber(zone.MinX, zone.MaxX), 0, random:NextNumber(zone.MinZ, zone.MaxZ))
			-- Longe das ruínas, para quem vai ler o livro não ser cercado ao chegar,
			-- e fora dos lugares construídos
			local clearing = Vector3.new(plan.clearing.x, 0, plan.clearing.z)
			local free = (point - clearing).Magnitude > 75 and not inside(plan.noTrees, point)
			for _, trunk in trunks do
				if (point - trunk).Magnitude < 5 then
					free = false
					break
				end
			end
			if free then
				return point
			end
		end
		return nil
	end

	local safeZones = { Config.World.SafeZone }
	for _, zone in plan.safeZones do
		table.insert(safeZones, zone)
	end

	local pieces = table.clone(castle.pieces)
	for _, piece in plan.pieces do
		table.insert(pieces, piece)
	end

	return {
		Map = { pieces = pieces, doors = doors, paths = plan.paths, terrain = plan.terrain },
		Folder = folder,
		RandomEnemyPosition = randomEnemyPosition,
		SafeZones = safeZones,
	}
end

return WorldService
