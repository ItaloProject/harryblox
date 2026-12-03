--// Portas e portão: automáticas, com aviso "Abrir" e trancada. O servidor decide;
--// porta aberta não colide e nenhuma fecha com alguém por perto
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local Doors = require(script.Parent:WaitForChild("Doors"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))

local AUTO_RANGE = 12
local KEEP_RANGE = 7 -- com alguém tão perto, a porta não fecha
local ASK_SECONDS = 5
local CHECK_EVERY = 0.2
local SWING = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local WOOD = Color3.fromRGB(92, 60, 38)
local IRON = Color3.fromRGB(55, 52, 60)

local DoorService = {}

local function doorCenter(door)
	local x = if door.axis == "x" then door.center else door.at
	local z = if door.axis == "x" then door.at else door.center
	return Vector3.new(x, door.base + math.min(door.height / 2, 5), z)
end

local function anyoneNear(door, range)
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local p = root.Position
			if Doors.near(door, p.X, p.Y, p.Z, range) then
				return true
			end
		end
	end
	return false
end

local function createPrompt(parent, door, text)
	local holder = Kit.decor(Kit.block(parent, "AvisoDaPorta", Vector3.new(0.2, 0.2, 0.2), CFrame.new(doorCenter(door)), IRON))
	holder.Transparency = 1
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = text
	prompt.ObjectText = door.title or "Porta"
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = math.max(9, door.width / 2 + 5)
	prompt.RequiresLineOfSight = false
	prompt.Parent = holder
	return prompt
end

-- Folhas de madeira com uma cinta de ferro; devolve as peças e como abrir cada uma
local function createLeaves(parent, door)
	local parts = {}
	for _, leaf in Doors.leaves(door) do
		local b = leaf.box
		local panel = Kit.box(parent, "Porta", b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, WOOD, Enum.Material.WoodPlanks)
		local grow = if door.axis == "x" then Vector3.new(0, 0, 0.06) else Vector3.new(0.06, 0, 0)
		local y = b.minY + (b.maxY - b.minY) * 0.42
		local band = Kit.decor(Kit.box(parent, "Cinta", b.minX - grow.X, b.maxX + grow.X, y, y + 0.5, b.minZ - grow.Z, b.maxZ + grow.Z, IRON, Enum.Material.Metal))
		local hinge = CFrame.new(leaf.hinge.x, door.base, leaf.hinge.z)
		for _, part in { panel, band } do
			local swung = hinge * CFrame.Angles(0, leaf.turn * math.rad(95), 0) * hinge:Inverse() * part.CFrame
			table.insert(parts, { part = part, closed = part.CFrame, open = swung, solid = part == panel })
		end
	end
	return parts
end

local function setOpen(state, open)
	if state.open == open then
		return
	end
	state.open = open
	for _, item in state.parts do
		if item.solid then
			item.part.CanCollide = not open
			item.part.CanQuery = not open
		end
		TweenService:Create(item.part, SWING, { CFrame = if open then item.open else item.closed }):Play()
	end
	if state.prompt then
		state.prompt.Enabled = not open
	end
end

-- doors = lista de plan.doors do castelo e das regiões
function DoorService.Init(parent, doors)
	local folder = Instance.new("Folder")
	folder.Name = "Portas"
	folder.Parent = parent

	local moving = {}
	for _, door in doors do
		if door.kind == "locked" then
			-- a grade da planta já fecha o vão; aqui vai só o aviso
			createPrompt(folder, door, "Abrir").Triggered:Connect(function(player)
				Remotes.Notify:FireClient(player, "Está trancada.")
			end)
		else
			local state = { door = door, parts = createLeaves(folder, door), open = false, until_ = 0 }
			if door.kind == "ask" then
				state.prompt = createPrompt(folder, door, "Abrir")
				state.prompt.Triggered:Connect(function()
					state.until_ = os.clock() + ASK_SECONDS
					setOpen(state, true)
				end)
			end
			table.insert(moving, state)
		end
	end

	task.spawn(function()
		while true do
			task.wait(CHECK_EVERY)
			for _, state in moving do
				local door = state.door
				local keep = math.max(KEEP_RANGE, door.width / 2 + 3)
				if door.kind == "auto" and anyoneNear(door, math.max(AUTO_RANGE, door.width / 2 + 6)) then
					setOpen(state, true)
				elseif state.open and os.clock() > state.until_ and not anyoneNear(door, keep) then
					setOpen(state, false)
				end
			end
		end
	end)
end

return DoorService
