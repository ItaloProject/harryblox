--// Projéteis: viajam pelo mundo e acertam a primeira coisa no caminho
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Projectiles = {}

-- options: speed (studs/s), maxDistance, color, ignore (instâncias ignoradas), onHit(resultado)
function Projectiles.Launch(origin, direction, options)
	local part = Instance.new("Part")
	part.Name = "Projetil"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1.2, 1.2, 1.2)
	part.Color = options.color
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CFrame = CFrame.new(origin)
	part.Parent = Workspace

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = options.ignore

	local position = origin
	local traveled = 0
	local connection
	connection = RunService.Heartbeat:Connect(function(dt)
		local step = options.speed * dt
		local nextPosition = position + direction * step
		local result = Workspace:Raycast(position, nextPosition - position, params)

		if result then
			connection:Disconnect()
			part:Destroy()
			options.onHit(result)
			return
		end

		position = nextPosition
		traveled += step
		part.CFrame = CFrame.new(position)

		if traveled >= options.maxDistance then
			connection:Disconnect()
			part:Destroy()
		end
	end)
end

return Projectiles
