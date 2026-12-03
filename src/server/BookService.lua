--// Livros de magia: cada livro espalhado pelo mundo ensina um feitiço
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local SpellService = require(script.Parent:WaitForChild("SpellService"))
local RewardService = require(script.Parent:WaitForChild("RewardService"))

local BookService = {}

function BookService.SpawnBook(folder, position, book)
	local pedestal = Instance.new("Part")
	pedestal.Name = "Pedestal_" .. book.Spell
	pedestal.Anchored = true
	pedestal.Size = Vector3.new(3, 3, 3)
	pedestal.Position = position + Vector3.new(0, 1.5, 0)
	pedestal.Color = Color3.fromRGB(230, 225, 210)
	pedestal.Material = Enum.Material.Marble
	pedestal.Parent = folder

	local bookPart = Instance.new("Part")
	bookPart.Name = "Livro"
	bookPart.Anchored = true
	bookPart.Size = Vector3.new(1.6, 0.4, 1.2)
	bookPart.Position = pedestal.Position + Vector3.new(0, 1.9, 0)
	bookPart.Color = Config.Spells[book.Spell].Color
	bookPart.Material = Enum.Material.SmoothPlastic
	bookPart.Parent = pedestal

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ler livro"
	prompt.ObjectText = book.Title
	prompt.HoldDuration = 1.5
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false -- um inimigo na frente não pode esconder o aviso
	prompt.Parent = pedestal

	prompt.Triggered:Connect(function(player)
		if SpellService.LearnSpell(player, book.Spell) then
			RewardService.Grant(player, Config.BookReward, "você aprendeu " .. book.Spell)
		else
			Remotes.Notify:FireClient(player, "Você já conhece " .. book.Spell .. ".")
		end
	end)
end

return BookService
