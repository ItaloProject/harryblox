--// Quem ensina na escola: figuras paradas que respondem ao segurar E
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local Teachers = require(Shared:WaitForChild("Teachers"))

local TeacherService = {}

local SKIN = Color3.fromRGB(225, 180, 145)

local function color(rgb)
	return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
end

local function figure(model, base, teacher)
	local robe, trim, hair = color(teacher.robe), color(teacher.trim), color(teacher.hair)

	local function piece(name, size, offset, tint, material, shape)
		local part = Instance.new("Part")
		part.Name = name
		if shape then
			part.Shape = shape
		end
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Size = size
		part.CFrame = base * offset
		part.Color = tint
		part.Material = material or Enum.Material.Fabric
		part.Parent = model
		return part
	end

	local function ball(name, diameter, offset, tint, material)
		return piece(name, Vector3.new(diameter, diameter, diameter), offset, tint, material, Enum.PartType.Ball)
	end

	local function disc(name, radius, height, y, tint)
		local offset = CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90))
		return piece(name, Vector3.new(height, radius * 2, radius * 2), offset, tint, nil, Enum.PartType.Cylinder)
	end

	-- O rosto fica para -Z, a frente do CFrame
	piece("Saia", Vector3.new(2.4, 2.8, 1.6), CFrame.new(0, 1.4, 0), robe)
	piece("Tronco", Vector3.new(2.1, 2.2, 1.3), CFrame.new(0, 3.9, 0), robe)
	piece("Faixa", Vector3.new(0.45, 4.6, 0.12), CFrame.new(0, 2.6, -0.82), trim)
	for _, side in { -1, 1 } do
		piece("Braco", Vector3.new(0.7, 2.4, 0.8), CFrame.new(side * 1.4, 3.7, 0) * CFrame.Angles(0, 0, side * math.rad(8)), robe)
		ball("Mao", 0.6, CFrame.new(side * 1.6, 2.35, 0), SKIN, Enum.Material.SmoothPlastic)
		ball("Olho", 0.22, CFrame.new(side * 0.3, 5.85, -0.74), Color3.fromRGB(30, 25, 30), Enum.Material.SmoothPlastic)
	end
	ball("Cabeca", 1.6, CFrame.new(0, 5.7, 0), SKIN, Enum.Material.SmoothPlastic)
	ball("Cabelo", 1.6, CFrame.new(0, 5.95, 0.28), hair)
	disc("Aba", 1.3, 0.18, 6.55, trim)
	disc("Copa", 0.8, 0.55, 6.9, robe)
	disc("Copa", 0.55, 0.55, 7.45, robe)
	disc("Copa", 0.3, 0.55, 8, robe)

	-- Corpo invisível: é nele que o jogador esbarra
	local body = piece("Corpo", Vector3.new(2.8, 6.4, 1.8), CFrame.new(0, 3.2, 0), robe)
	body.Transparency = 1
	body.CanCollide = true
	body.CanQuery = true
	return body
end

local function nameTag(body, teacher)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(220, 44)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 6, 0)
	gui.MaxDistance = 45

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.TextColor3 = Color3.fromRGB(255, 232, 160)
	label.TextStrokeTransparency = 0.4
	label.Text = teacher.name .. "\n" .. teacher.subject
	label.Parent = gui

	gui.Parent = body
end

function TeacherService.Spawn(folder, position, lookAt, teacher)
	local model = Instance.new("Model")
	model.Name = teacher.name

	local base = CFrame.lookAt(position, Vector3.new(lookAt.X, position.Y, lookAt.Z))
	local body = figure(model, base, teacher)
	model.PrimaryPart = body
	nameTag(body, teacher)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Conversar"
	prompt.ObjectText = teacher.name
	prompt.HoldDuration = 0.5
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = body

	-- Quantas falas cada jogador já ouviu desta pessoa
	local heard = setmetatable({}, { __mode = "k" })
	prompt.Triggered:Connect(function(player)
		local times = heard[player] or 0
		heard[player] = times + 1
		Remotes.Dialogue:FireClient(player, teacher.name, Teachers.line(teacher, times))
	end)

	model.Parent = folder
end

return TeacherService
