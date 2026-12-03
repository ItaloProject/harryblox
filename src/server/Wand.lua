--// A Varinha: cabo trabalhado, haste e ponta que toma a cor do último feitiço
local Costume = require(script.Parent:WaitForChild("Costume"))

local Wand = {}

Wand.Name = "Varinha"

local DARK_WOOD = Color3.fromRGB(60, 38, 24)
local WOOD = Color3.fromRGB(120, 80, 48)
local GOLD = Color3.fromRGB(215, 170, 70)
local IDLE_TIP = Color3.fromRGB(255, 240, 200)

function Wand.create()
	local tool = Instance.new("Tool")
	tool.Name = Wand.Name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	-- Inclina a varinha para a frente na mão
	tool.Grip = CFrame.new(0, -0.1, 0) * CFrame.Angles(math.rad(70), 0, 0)

	-- O Handle é o cabo; a haste segue para cima (eixo Y)
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.3, 0.9, 0.3)
	handle.Color = DARK_WOOD
	handle.Material = Enum.Material.Wood
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	Costume.attach(handle, "Pomo", Vector3.new(0.38, 0.38, 0.38), CFrame.new(0, -0.55, 0), GOLD, Enum.Material.Metal, Enum.PartType.Ball)
	Costume.disc(handle, "Anel", 0.19, 0.1, CFrame.new(0, 0.48, 0), GOLD, Enum.Material.Metal)
	Costume.attach(handle, "Haste", Vector3.new(0.2, 1, 0.2), CFrame.new(0, 1, 0), WOOD, Enum.Material.Wood)
	Costume.attach(handle, "Haste", Vector3.new(0.13, 0.9, 0.13), CFrame.new(0, 1.9, 0), WOOD, Enum.Material.Wood)
	local tip = Costume.attach(handle, "Ponta", Vector3.new(0.24, 0.24, 0.24), CFrame.new(0, 2.42, 0), IDLE_TIP, Enum.Material.Neon, Enum.PartType.Ball)

	local light = Instance.new("PointLight")
	light.Color = IDLE_TIP
	light.Range = 6
	light.Brightness = 0.6
	light.Parent = tip

	return tool
end

-- Pinta a ponta da varinha equipada com a cor do feitiço lançado
function Wand.glow(character, color)
	local tool = character:FindFirstChild(Wand.Name)
	local tip = tool and tool:FindFirstChild("Ponta")
	if tip then
		tip.Color = color
		local light = tip:FindFirstChildOfClass("PointLight")
		if light then
			light.Color = color
		end
	end
end

return Wand
