--// RemoteEvents usados para comunicação cliente <-> servidor
-- O servidor cria os eventos; o cliente espera por eles.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local function getFolder()
	if RunService:IsServer() then
		local folder = ReplicatedStorage:FindFirstChild("Remotes")
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = "Remotes"
			folder.Parent = ReplicatedStorage
		end
		return folder
	end
	return ReplicatedStorage:WaitForChild("Remotes")
end

local folder = getFolder()

local function getEvent(name)
	if RunService:IsServer() then
		local event = folder:FindFirstChild(name)
		if not event then
			event = Instance.new("RemoteEvent")
			event.Name = name
			event.Parent = folder
		end
		return event
	end
	return folder:WaitForChild(name)
end

-- Cliente -> servidor: pedido para lançar um feitiço (nome, posição do alvo)
Remotes.CastSpell = getEvent("CastSpell")
-- Servidor -> cliente: mensagem para mostrar na tela
Remotes.Notify = getEvent("Notify")
-- Servidor -> cliente: fala de quem ensina (nome, texto)
Remotes.Dialogue = getEvent("Dialogue")

return Remotes
