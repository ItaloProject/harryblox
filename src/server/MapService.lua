--// Mapa do Aprendiz no servidor: entrega as plantas, confirma os segredos achados
--// e põe o pergaminho na mão de quem abre o mapa
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapData = require(Shared:WaitForChild("MapData"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local MapDraw = require(script.Parent:WaitForChild("MapDraw"))(MapData)

local PARCHMENT = Color3.fromRGB(226, 208, 166)
local WOOD = Color3.fromRGB(90, 60, 38)

local MapService = {}

local found = {} -- [player] = { [segredo] = true }

local function secretsOf(player)
	local set = found[player]
	if not set then
		set = {}
		found[player] = set
	end
	return set
end

-- Usados pelo SaveService
function MapService.GetList(player)
	return MapData.list(secretsOf(player))
end

function MapService.AddSecrets(player, saved)
	local set = secretsOf(player)
	for id in MapData.clean(saved) do
		set[id] = true
	end
	Remotes.MapChanged:FireClient(player)
end

function MapService.Forget(player)
	found[player] = nil
end

local function discover(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local p = root.Position
	local id = MapData.secretAt(p.X, p.Y, p.Z)
	local set = secretsOf(player)
	if id and not set[id] then
		set[id] = true
		Remotes.Notify:FireClient(player, "Você descobriu: " .. MapData.secret(id).name .. ". Agora está no seu mapa.")
		Remotes.MapChanged:FireClient(player)
	end
end

local function holdParchment(player, holding)
	local character = player.Character
	if not character then
		return
	end
	local old = character:FindFirstChild("Pergaminho")
	if old then
		old:Destroy()
	end
	local hand = character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")
	if not holding or not hand then
		return
	end

	local model = Instance.new("Model")
	model.Name = "Pergaminho"
	local function piece(size, offset, color, material)
		local part = Instance.new("Part")
		part.Size = size
		part.Color = color
		part.Material = material
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		part.CFrame = hand.CFrame * offset
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = part
		weld.Parent = part
		part.Parent = model
	end
	local held = CFrame.new(0.1, -0.3, -0.9) * CFrame.Angles(math.rad(-55), 0, 0)
	piece(Vector3.new(1.7, 1.3, 0.06), held, PARCHMENT, Enum.Material.Fabric)
	for _, side in { -0.9, 0.9 } do
		piece(Vector3.new(0.18, 1.45, 0.18), held * CFrame.new(side, 0, 0), WOOD, Enum.Material.Wood)
	end
	model.Parent = character
end

-- world = { pieces, doors, paths, terrain }
function MapService.Init(world)
	Remotes.GetMap.OnServerInvoke = function(player, floorId)
		local valid = false
		for _, floor in MapData.Floors do
			valid = valid or floor.id == floorId
		end
		if not valid then
			return nil
		end
		return { drawing = MapDraw.cached(floorId, world, secretsOf(player)), found = MapService.GetList(player) }
	end

	Remotes.MapHold.OnServerEvent:Connect(function(player, holding)
		holdParchment(player, holding == true)
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, player in Players:GetPlayers() do
				discover(player)
			end
		end
	end)
end

return MapService
