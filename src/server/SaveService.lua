--// Salvamento: pontos e feitiços aprendidos são guardados entre partidas (DataStore)
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local SpellService = require(script.Parent:WaitForChild("SpellService"))
local RewardService = require(script.Parent:WaitForChild("RewardService"))
local MapService = require(script.Parent:WaitForChild("MapService"))

local STORE_NAME = "HarrybloxPlayerData_v1"
local MAX_ATTEMPTS = 3
local AUTOSAVE_INTERVAL = 120

-- Pode falhar no Studio sem "Enable Studio Access to API Services".
-- Com pcall, o jogo continua funcionando; só o salvamento deixa de funcionar.
local storeReady, store = pcall(function()
	return DataStoreService:GetDataStore(STORE_NAME)
end)
if not storeReady then
	warn("[SaveService] DataStore indisponível: " .. tostring(store))
	store = nil
end

local function requireStore()
	if not store then
		error("DataStore indisponível")
	end
	return store
end

-- Só salva quem teve o progresso carregado com sucesso.
-- Assim, uma falha ao carregar nunca apaga dados antigos.
local loaded = {} -- [player] = true

local SaveService = {}

-- Tenta a operação algumas vezes, com espera crescente entre as tentativas
local function withRetries(operation)
	for attempt = 1, MAX_ATTEMPTS do
		local ok, result = pcall(operation)
		if ok then
			return true, result
		end
		warn("[SaveService] tentativa " .. attempt .. " falhou: " .. tostring(result))
		if attempt < MAX_ATTEMPTS then
			task.wait(2 ^ attempt)
		end
	end
	return false, nil
end

local function keyFor(player)
	return "player_" .. player.UserId
end

-- Copia o estado atual do jogador. Deve ser chamada de forma síncrona,
-- antes de qualquer espera, para não perder dados se o jogador sair.
local function snapshot(player)
	return {
		Points = RewardService.GetPoints(player),
		Spells = SpellService.GetLearnedList(player),
		Secrets = MapService.GetList(player),
	}
end

-- Salvamentos ainda em andamento; o BindToClose espera todos terminarem
local pendingSaves = 0

local function saveData(player, data)
	pendingSaves += 1
	local ok = withRetries(function()
		requireStore():UpdateAsync(keyFor(player), function()
			return data
		end)
		return true
	end)
	pendingSaves -= 1
	if not ok then
		warn("[SaveService] não foi possível salvar o progresso de " .. player.Name)
	end
end

local function applyData(player, data)
	if type(data) ~= "table" then
		data = {}
	end

	RewardService.SetPoints(player, if type(data.Points) == "number" then data.Points else 0)

	MapService.AddSecrets(player, data.Secrets) -- salvamentos antigos não têm

	if type(data.Spells) == "table" then
		for _, spellName in data.Spells do
			if type(spellName) == "string" then
				SpellService.LearnSpell(player, spellName)
			end
		end
	end
end

local function onPlayerAdded(player)
	local ok, data = withRetries(function()
		return requireStore():GetAsync(keyFor(player))
	end)

	-- O jogador pode ter saído enquanto o progresso carregava
	if not player.Parent then
		return
	end

	if not ok then
		Remotes.Notify:FireClient(player, "Não foi possível carregar seu progresso. Ele não será salvo nesta partida.")
		return
	end

	applyData(player, data)
	loaded[player] = true
end

function SaveService.Init()
	Players.PlayerAdded:Connect(function(player)
		task.spawn(onPlayerAdded, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	-- O Roblox não garante a ordem entre handlers de PlayerRemoving, por isso
	-- é aqui que os feitiços são descartados: sempre depois da cópia
	Players.PlayerRemoving:Connect(function(player)
		local data = if loaded[player] then snapshot(player) else nil
		loaded[player] = nil
		SpellService.ForgetPlayer(player)
		MapService.Forget(player)
		if data then
			saveData(player, data)
		end
	end)

	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			if loaded[player] then
				saveData(player, snapshot(player))
			end
		end
		-- Sem esta espera, o servidor pode fechar no meio do salvamento de quem saiu
		while pendingSaves > 0 do
			task.wait()
		end
	end)

	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_INTERVAL)
			for _, player in Players:GetPlayers() do
				if loaded[player] then
					saveData(player, snapshot(player))
				end
			end
		end
	end)
end

return SaveService
