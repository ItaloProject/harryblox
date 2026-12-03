--// Peças básicas usadas para montar o cenário
local Trim = require(script.Parent:WaitForChild("Trim"))

local BuildKit = {}

local function setup(part, parent, name, size, cframe, color, material)
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

function BuildKit.block(parent, name, size, cframe, color, material)
	return setup(Instance.new("Part"), parent, name, size, cframe, color, material)
end

-- Bloco alinhado aos eixos, descrito pelos seus limites
function BuildKit.box(parent, name, minX, maxX, minY, maxY, minZ, maxZ, color, material)
	local size = Vector3.new(maxX - minX, maxY - minY, maxZ - minZ)
	local center = Vector3.new((minX + maxX) / 2, (minY + maxY) / 2, (minZ + maxZ) / 2)
	return BuildKit.block(parent, name, size, CFrame.new(center), color, material)
end

function BuildKit.wedge(parent, name, size, cframe, color, material)
	return setup(Instance.new("WedgePart"), parent, name, size, cframe, color, material)
end

-- Cilindro em pé; base = ponto do centro de baixo
function BuildKit.column(parent, name, base, radius, height, color, material)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	local cframe = CFrame.new(base + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	return setup(part, parent, name, Vector3.new(height, radius * 2, radius * 2), cframe, color, material)
end

function BuildKit.ball(parent, name, center, diameter, color, material)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	local size = Vector3.new(diameter, diameter, diameter)
	return setup(part, parent, name, size, CFrame.new(center), color, material)
end

-- Bola achatada ou esticada (a peça Ball do Roblox só é esférica)
function BuildKit.ellipsoid(parent, name, center, size, color, material)
	local part = setup(Instance.new("Part"), parent, name, size, CFrame.new(center), color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

local function vector(t)
	return Vector3.new(t[1], t[2], t[3])
end

-- Telhado de torre: cone liso feito de cunhas, com beiral e remate dourado.
-- Devolve as peças criadas
function BuildKit.cone(parent, base, radius, height, color, material)
	local sides = if radius < 5 then 10 else 16
	local parts = {}
	for _, face in Trim.cone(radius, height, sides) do
		local up, back = vector(face.up), vector(face.back)
		local cframe = CFrame.fromMatrix(base + vector(face.pos), up:Cross(back), up, back)
		local size = Vector3.new(0.45, face.sizeY, face.sizeZ)
		table.insert(parts, BuildKit.wedge(parent, "Telhado", size, cframe, color, material))
	end
	local dark = color:Lerp(Color3.new(0, 0, 0), 0.35)
	table.insert(parts, BuildKit.column(parent, "BordaDoTelhado", base - Vector3.new(0, 0.35, 0), radius + 0.25, 0.6, dark, material))
	local tip = base + Vector3.new(0, height, 0)
	local gold = Color3.fromRGB(214, 178, 88)
	local size = math.clamp(radius * 0.16, 0.7, 2.4)
	table.insert(parts, BuildKit.ball(parent, "Remate", tip, size, gold, Enum.Material.Metal))
	table.insert(parts, BuildKit.column(parent, "Agulha", tip, size * 0.14, size * 2.4, gold, Enum.Material.Metal))
	return parts
end

-- Enfeite: não atrapalha o caminho nem os feitiços
function BuildKit.decor(part)
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	return part
end

function BuildKit.light(part, color, range, brightness)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Parent = part
	return light
end

-- Ponto de luz invisível
function BuildKit.lamp(parent, position, color, range, brightness)
	local holder = BuildKit.decor(BuildKit.block(parent, "Luz", Vector3.new(0.2, 0.2, 0.2), CFrame.new(position), color))
	holder.Transparency = 1
	BuildKit.light(holder, color, range, brightness)
	return holder
end

-- Filete dourado em volta de cada peça chamada "Tapete"
function BuildKit.rugBorders(folder)
	for _, part in folder:GetDescendants() do
		if part.Name == "Tapete" and part:IsA("BasePart") then
			local low, high = part.Position - part.Size / 2, part.Position + part.Size / 2
			local rug = { minX = low.X, maxX = high.X, minY = low.Y, maxY = high.Y, minZ = low.Z, maxZ = high.Z }
			for _, edge in Trim.rug(rug) do
				local b = edge.box
				local strip = BuildKit.box(part.Parent, edge.name, b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, Color3.fromRGB(200, 165, 80), Enum.Material.Fabric)
				BuildKit.decor(strip).CastShadow = false
			end
		end
	end
end

function BuildKit.sign(part, face, text)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextScaled = true
	label.Font = Enum.Font.Fantasy
	-- Letras douradas; sobre fundo claro (o estandarte dourado do Sol), escuras
	local back = part.Color
	local light = back.R * 0.3 + back.G * 0.59 + back.B * 0.11 > 0.6
	label.TextColor3 = if light then Color3.fromRGB(60, 35, 15) else Color3.fromRGB(255, 220, 120)
	label.Parent = gui

	gui.Parent = part
end

return BuildKit
