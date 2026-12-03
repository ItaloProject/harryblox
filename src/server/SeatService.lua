--// Assentos: cada lugar tem um Seat invisível com o aviso "Sentar". Usa a
--// animação padrão do Roblox; pular levanta
local SeatService = {}

local function createSeat(folder, spot)
	local seat = Instance.new("Seat")
	seat.Name = "Assento"
	seat.Anchored = true
	seat.Size = Vector3.new(1.6, 0.2, 1.6)
	local position = Vector3.new(spot.x, spot.y - 0.08, spot.z)
	seat.CFrame = CFrame.lookAt(position, position + Vector3.new(spot.dx, 0, spot.dz))
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanQuery = false
	seat.CanTouch = false -- só se senta pelo aviso, nunca por esbarrar
	seat.Parent = folder

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Sentar"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat

	prompt.Triggered:Connect(function(player)
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 and not humanoid.SeatPart and not seat.Occupant then
			seat:Sit(humanoid)
		end
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		prompt.Enabled = seat.Occupant == nil
	end)
end

-- seats = lista de Seats.list
function SeatService.Init(parent, seats)
	local folder = Instance.new("Folder")
	folder.Name = "Assentos"
	folder.Parent = parent
	for _, spot in seats do
		createSeat(folder, spot)
	end
end

return SeatService
