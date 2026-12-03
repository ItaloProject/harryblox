--// Uniforme de aprendiz: vestes, capa e chapéu pontudo sobre o avatar do jogador
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Orders = require(Shared:WaitForChild("Orders"))
local Costume = require(script.Parent:WaitForChild("Costume"))

local ROBE = Config.Outfit.RobeColor

-- Acessórios do avatar que ficariam atravessando o chapéu ou a capa
local HIDDEN_ACCESSORIES = {
	[Enum.AccessoryType.Hat] = true,
	[Enum.AccessoryType.Back] = true,
}

local OutfitService = {}

local function trimColor(player)
	return Config.Outfit.TrimColors[Orders.index(player.UserId)]
end

-- Capa uma parte do corpo com o tecido das vestes
local function cover(character, partName, extra)
	local limb = character:FindFirstChild(partName)
	if limb then
		Costume.attach(limb, "Veste", limb.Size + Vector3.new(extra, 0.02, extra), CFrame.new(), ROBE)
	end
end

local function addHat(head, trim)
	local top = head.Size.Y * 0.4
	Costume.disc(head, "AbaDoChapeu", 1.25, 0.14, CFrame.new(0, top, 0), ROBE)
	Costume.disc(head, "Fita", 0.74, 0.22, CFrame.new(0, top + 0.17, 0), trim)

	-- Cone que se inclina um pouco para trás
	local height = top + 0.28
	for i = 0, 5 do
		local radius = 0.68 - i * 0.11
		local lean = CFrame.new(0, height + i * 0.27, i * i * 0.022) * CFrame.Angles(math.rad(i * 4), 0, 0)
		Costume.disc(head, "Chapeu", radius, 0.3, lean, ROBE)
	end
end

local function addRobe(character, torso, trim)
	local size = torso.Size
	local front = -size.Z / 2 - 0.14
	local back = size.Z / 2 + 0.2

	-- Capa caindo das costas até perto do chão
	local length = 3.2
	local hang = CFrame.new(0, size.Y / 2, back) * CFrame.Angles(math.rad(-8), 0, 0) * CFrame.new(0, -length / 2, 0)
	Costume.attach(torso, "Capa", Vector3.new(size.X + 0.7, length, 0.14), hang, ROBE)
	Costume.attach(torso, "BarraDaCapa", Vector3.new(size.X + 0.72, 0.2, 0.17), hang * CFrame.new(0, -length / 2 + 0.1, 0), trim)

	-- Gola e lapelas na cor do aprendiz
	for _, side in { -1, 1 } do
		local lapel = CFrame.new(side * 0.28, 0.1, front) * CFrame.Angles(0, 0, math.rad(side * -14))
		Costume.attach(torso, "Lapela", Vector3.new(0.18, size.Y, 0.06), lapel, trim)
	end
	Costume.attach(torso, "Broche", Vector3.new(0.3, 0.3, 0.12), CFrame.new(0, size.Y * 0.28, front - 0.04), Color3.fromRGB(240, 200, 90), Enum.Material.Neon)

	-- Brasão da Ordem no peito: losango virado na cor do acabamento
	local crest = CFrame.new(0, size.Y * 0.08, front - 0.06) * CFrame.Angles(0, 0, math.rad(45))
	Costume.attach(torso, "Brasao", Vector3.new(0.55, 0.55, 0.1), crest, trim)

	local belt = character:FindFirstChild("LowerTorso")
	if belt then
		Costume.attach(belt, "Cinto", Vector3.new(belt.Size.X + 0.2, 0.2, belt.Size.Z + 0.2), CFrame.new(0, belt.Size.Y / 2, 0), trim)
	end
end

local function removeIfHidden(child)
	if child:IsA("Accessory") and HIDDEN_ACCESSORIES[child.AccessoryType] then
		task.defer(child.Destroy, child)
	end
end

local function dress(player, character)
	local head = character:WaitForChild("Head", 10)
	local torso = character:WaitForChild("UpperTorso", 5) or character:FindFirstChild("Torso")
	if not head or not torso or not character.Parent then
		return
	end

	character.ChildAdded:Connect(removeIfHidden)
	for _, child in character:GetChildren() do
		removeIfHidden(child)
	end

	local trim = trimColor(player)
	for _, partName in { "UpperTorso", "LowerTorso", "Torso" } do
		cover(character, partName, 0.14)
	end
	for _, side in { "Left", "Right" } do
		cover(character, side .. "UpperArm", 0.16)
		cover(character, side .. "LowerArm", 0.2)
		cover(character, side .. " Arm", 0.16)
	end
	addRobe(character, torso, trim)
	addHat(head, trim)
end

local function setupPlayer(player)
	player.CharacterAdded:Connect(function(character)
		-- Espera o personagem entrar no mundo para medir as partes certas
		if not character:IsDescendantOf(workspace) then
			character.AncestryChanged:Wait()
		end
		task.wait(0.2)
		dress(player, character)
	end)
	if player.Character then
		task.spawn(dress, player, player.Character)
	end
end

function OutfitService.Init()
	for _, player in Players:GetPlayers() do
		setupPlayer(player)
	end
	Players.PlayerAdded:Connect(setupPlayer)
end

return OutfitService
