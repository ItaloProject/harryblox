--// Regiões em volta do castelo: monta no Roblox as peças da planta em regions/
--// (o terreno e os caminhos são feitos pelo NatureBuilder)
local regions = script.Parent:WaitForChild("regions")
local VillageDecor = require(regions:WaitForChild("VillageDecor"))
local WildsDecor = require(regions:WaitForChild("WildsDecor"))
local WatersDecor = require(regions:WaitForChild("WatersDecor"))
local TunnelDecor = require(regions:WaitForChild("TunnelDecor"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))

local RegionBuilder = {}

local function style(r, g, b, material, transparency)
	return { color = Color3.fromRGB(r, g, b), material = material, transparency = transparency }
end

local STYLES = {
	rock = style(92, 86, 82, Enum.Material.Slate),
	cliff = style(108, 112, 122, Enum.Material.Slate),
	oldStone = style(125, 122, 108, Enum.Material.Cobblestone),
	rail = style(70, 45, 30, Enum.Material.WoodPlanks),
	plaster = style(222, 205, 172, Enum.Material.Concrete),
	timber = style(95, 62, 42, Enum.Material.WoodPlanks),
	planks = style(122, 88, 58, Enum.Material.WoodPlanks),
	wood = style(100, 66, 40, Enum.Material.WoodPlanks),
	shelf = style(62, 40, 26, Enum.Material.Wood),
	desk = style(88, 56, 36, Enum.Material.Wood),
	paving = style(148, 132, 116, Enum.Material.Cobblestone),
	soil = style(85, 62, 45, Enum.Material.Ground),
	glass = style(180, 232, 222, Enum.Material.Glass, 0.65),
	ice = style(182, 220, 245, Enum.Material.Ice),
}

-- plan = resultado de regions/Map
function RegionBuilder.Build(folder, plan)
	local regionsFolder = Instance.new("Folder")
	regionsFolder.Name = "Regioes"
	regionsFolder.Parent = folder

	for _, piece in plan.pieces do
		local look = STYLES[piece.style]
		local b = piece.box
		local part = Kit.box(regionsFolder, piece.name, b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, look.color, look.material)
		if look.transparency then
			part.Transparency = look.transparency
		end
	end

	VillageDecor.apply(regionsFolder)
	TunnelDecor.apply(regionsFolder)
	WildsDecor.apply(regionsFolder)
	WatersDecor.apply(regionsFolder)
	Kit.rugBorders(regionsFolder)
end

return RegionBuilder
