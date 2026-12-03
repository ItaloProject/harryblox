--// Castelo-escola: monta no Roblox a planta descrita em castle/Layout
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local castleFolder = script.Parent:WaitForChild("castle")
local Geometry = require(castleFolder:WaitForChild("Geometry"))
local Layout = require(castleFolder:WaitForChild("Layout"))
local Decor = require(castleFolder:WaitForChild("Decor"))
local Wings = require(castleFolder:WaitForChild("Wings"))
local Grounds = require(castleFolder:WaitForChild("Grounds"))
local Upper = require(castleFolder:WaitForChild("Upper"))
local GroundsDecor = require(castleFolder:WaitForChild("GroundsDecor"))
local UpperDecor = require(castleFolder:WaitForChild("UpperDecor"))
local Towers = require(castleFolder:WaitForChild("Towers"))
local TowersDecor = require(castleFolder:WaitForChild("TowersDecor"))
local Cellar = require(castleFolder:WaitForChild("Cellar"))
local CellarDecor = require(castleFolder:WaitForChild("CellarDecor"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))
local Trim = require(script.Parent:WaitForChild("Trim"))
local Seats = require(script.Parent:WaitForChild("Seats"))

local CastleBuilder = {}

local function style(r, g, b, material)
	return { color = Color3.fromRGB(r, g, b), material = material }
end

local STYLES = {
	floor = style(135, 130, 125, Enum.Material.Cobblestone),
	wall = style(160, 152, 145, Enum.Material.Brick),
	innerWall = style(172, 160, 148, Enum.Material.Brick),
	planks = style(110, 75, 48, Enum.Material.WoodPlanks),
	stone = style(130, 122, 118, Enum.Material.Slate),
	rail = style(70, 45, 30, Enum.Material.WoodPlanks),
	wood = style(100, 66, 40, Enum.Material.WoodPlanks),
	ceiling = style(70, 45, 30, Enum.Material.WoodPlanks),
	shelf = style(60, 38, 25, Enum.Material.Wood),
	desk = style(85, 55, 35, Enum.Material.Wood),
	runestone = style(70, 70, 90, Enum.Material.Slate),
	marble = style(215, 210, 200, Enum.Material.Marble),
	soil = style(85, 62, 45, Enum.Material.Ground),
	cushion = style(120, 45, 55, Enum.Material.Fabric),
	linen = style(225, 225, 220, Enum.Material.Fabric),
	grille = style(50, 48, 55, Enum.Material.Metal), -- invisível; as barras são enfeite
}
STYLES.grille.invisible = true

-- Acabamentos das paredes, por estilo da parede e nome da peça
local TRIMS = {
	wall = style(198, 188, 172, Enum.Material.Limestone),
	innerWall = style(206, 194, 174, Enum.Material.Limestone),
	Rodape = style(78, 50, 34, Enum.Material.WoodPlanks),
	Painel = style(214, 204, 186, Enum.Material.Limestone),
}

-- Espaço ocupado por cada peça visível, mesmo girada
local function occupied(folder)
	local boxes = {}
	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 0.9 then
			local c, size, center = part.CFrame, part.Size / 2, part.Position
			local right, up, look = c.RightVector, c.UpVector, c.LookVector
			local x = math.abs(right.X) * size.X + math.abs(up.X) * size.Y + math.abs(look.X) * size.Z
			local y = math.abs(right.Y) * size.X + math.abs(up.Y) * size.Y + math.abs(look.Y) * size.Z
			local z = math.abs(right.Z) * size.X + math.abs(up.Z) * size.Y + math.abs(look.Z) * size.Z
			table.insert(boxes, {
				minX = center.X - x, maxX = center.X + x,
				minY = center.Y - y, maxY = center.Y + y,
				minZ = center.Z - z, maxZ = center.Z + z,
			})
		end
	end
	return boxes
end

local function finish(parent, pieces)
	local levels = Layout.Levels
	local trims = Trim.walls(pieces, { levels.Ground, levels.First, levels.Second, Cellar.Floor })

	-- Painéis só onde a parede está livre de placas, prateleiras, janelas etc.
	local panels, others = {}, {}
	for _, trim in trims do
		table.insert(if trim.name == "Painel" then panels else others, trim)
	end
	for _, panel in Trim.clear(panels, occupied(parent)) do
		table.insert(others, panel)
	end

	for _, trim in others do
		local look = TRIMS[trim.name] or TRIMS[trim.style]
		local b = trim.box
		local part = Kit.box(parent, trim.name, b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, look.color, look.material)
		Kit.decor(part).CastShadow = false
	end
end

-- Encosto e braços nos assentos que dizem de que lado ficam; os das torres
-- ganham a cor da Ordem, mais fechada que a do tapete
local function dressSeat(parent, piece, seat)
	if piece.tint then
		seat.Color = Config.Outfit.TrimColors[piece.tint]:Lerp(Color3.new(0, 0, 0), 0.5)
	end
	for _, extra in Trim.seat(piece.box, piece.back) do
		local b = extra.box
		Kit.decor(Kit.box(parent, extra.name, b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, seat.Color, seat.Material))
	end
end

local function vector(point)
	return Vector3.new(point[1], point[2], point[3])
end

-- Retorna os lugares do castelo onde o mundo coloca objetos
function CastleBuilder.Build(folder)
	local castle = Instance.new("Folder")
	castle.Name = "Castelo"
	castle.Parent = folder

	local plan = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })
	for _, piece in plan.pieces do
		local look = STYLES[piece.style]
		local b = piece.box
		local part = Kit.box(castle, piece.name, b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, look.color, look.material)
		if look.invisible then
			part.Transparency = 1
		end
		if piece.back then
			dressSeat(castle, piece, part)
		end
	end
	Decor.apply(castle, Layout)
	Wings.apply(castle, Layout, plan)
	UpperDecor.apply(castle, Layout)
	GroundsDecor.apply(castle, Layout)
	TowersDecor.apply(castle, Layout)
	CellarDecor.apply(castle, Layout)
	finish(castle, plan.pieces)
	Kit.rugBorders(castle)

	-- A passagem sai para fora do castelo: retira o terreno que ficaria dentro dela
	for _, b in plan.carves do
		local size = Vector3.new(b.maxX - b.minX, b.maxY - b.minY, b.maxZ - b.minZ)
		local center = Vector3.new(b.minX + b.maxX, b.minY + b.maxY, b.minZ + b.maxZ) / 2
		Workspace.Terrain:FillBlock(CFrame.new(center), size, Enum.Material.Air)
	end

	local cauldrons = {}
	for _, point in plan.anchors.cauldrons do
		table.insert(cauldrons, vector(point))
	end

	local teachers = {}
	for id, spot in plan.anchors.teachers do
		teachers[id] = {
			position = Vector3.new(spot.x, spot.y, spot.z),
			lookAt = Vector3.new(spot.lookX, spot.y, spot.lookZ),
		}
	end

	return {
		ignisBook = vector(plan.anchors.ignisBook),
		cauldrons = cauldrons,
		teachers = teachers,
		doors = plan.doors,
		pieces = plan.pieces,
		seats = Seats.list(plan.pieces, Layout.greatHallChairs()),
	}
end

return CastleBuilder
