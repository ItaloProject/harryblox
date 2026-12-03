--// Clima: o servidor só publica a semente, o começo da partida e os relâmpagos.
--// Cada aparelho calcula o resto com shared/Weather e desenha
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Weather = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Weather"))

local WeatherService = {}

function WeatherService.Init()
	local random = Random.new()
	local seed = random:NextInteger(1, 100000)
	local start = Workspace:GetServerTimeNow()
	ReplicatedStorage:SetAttribute("ClimaSemente", seed)
	ReplicatedStorage:SetAttribute("ClimaInicio", start)
	ReplicatedStorage:SetAttribute("Relampago", 0)

	task.spawn(function()
		local strikes = 0
		while true do
			local state = Weather.state(seed, Workspace:GetServerTimeNow() - start)
			if state.lightning and state.rain > 0.5 then
				task.wait(Weather.strikeDelay(random:NextNumber()))
				strikes += 1
				ReplicatedStorage:SetAttribute("Relampago", strikes)
			else
				task.wait(1)
			end
		end
	end)
end

return WeatherService
