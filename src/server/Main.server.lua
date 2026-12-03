--// Ponto de entrada do servidor: inicializa os serviços
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes")) -- cria os RemoteEvents

local Services = ServerScriptService:WaitForChild("Server")
local SpellService = require(Services:WaitForChild("SpellService"))
local PotionService = require(Services:WaitForChild("PotionService"))
local WorldService = require(Services:WaitForChild("WorldService"))
local EnemyService = require(Services:WaitForChild("EnemyService"))
local RewardService = require(Services:WaitForChild("RewardService"))
local SaveService = require(Services:WaitForChild("SaveService"))
local OutfitService = require(Services:WaitForChild("OutfitService"))

-- RewardService vem primeiro porque cria o placar que o SaveService preenche
RewardService.Init()
OutfitService.Init()
SaveService.Init()
SpellService.Init()
PotionService.Init()
local world = WorldService.Build()
EnemyService.Init(world)
