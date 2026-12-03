--// Recompensas: pontos de magia mostrados no placar (leaderstats)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local Orders = require(Shared:WaitForChild("Orders"))

local RewardService = {}

local function setupLeaderstats(player)
	if player:FindFirstChild("leaderstats") then
		return
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"

	local points = Instance.new("IntValue")
	points.Name = "Pontos"
	points.Value = 0
	points.Parent = leaderstats

	-- A Ordem do aprendiz (a mesma da cor das vestes) aparece no placar
	local order = Instance.new("StringValue")
	order.Name = "Ordem"
	order.Value = Orders.of(player.UserId).name
	order.Parent = leaderstats

	leaderstats.Parent = player
end

-- Soma pontos ao jogador e mostra o motivo na tela
function RewardService.Grant(player, amount, reason)
	local leaderstats = player:FindFirstChild("leaderstats")
	local points = leaderstats and leaderstats:FindFirstChild("Pontos")
	if not points then
		return
	end

	points.Value += amount
	Remotes.Notify:FireClient(player, string.format("+%d pontos: %s", amount, reason))
end

local function getPointsValue(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	return leaderstats and leaderstats:FindFirstChild("Pontos")
end

function RewardService.GetPoints(player)
	local points = getPointsValue(player)
	return if points then points.Value else 0
end

-- Usado pelo SaveService ao carregar o progresso (não mostra mensagem)
function RewardService.SetPoints(player, value)
	local points = getPointsValue(player)
	if points then
		points.Value = value
	end
end

function RewardService.Init()
	for _, player in Players:GetPlayers() do
		setupLeaderstats(player)
	end
	Players.PlayerAdded:Connect(setupLeaderstats)
end

return RewardService
