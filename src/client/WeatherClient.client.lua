--// Desenha o tempo: céu e luz conforme a hora, nuvens, neblina, vento, chuva ao
--// ar livre, relâmpagos e o aviso do dia
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Effects = require(Shared:WaitForChild("Effects"))
local Weather = require(Shared:WaitForChild("Weather"))

local player = Players.LocalPlayer
local touch = UserInputService.TouchEnabled
local random = Random.new()

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Dia segue o fim de tarde de server/Ambience; a noite é azulada, mas jogável
local DAY = {
	brightness = 2.7, ambient = rgb(82, 80, 100), outdoor = rgb(138, 128, 148),
	air = rgb(205, 195, 210), decay = rgb(150, 118, 130), clouds = rgb(255, 236, 224),
}
local NIGHT = {
	brightness = 1.8, ambient = rgb(78, 80, 116), outdoor = rgb(96, 108, 158),
	air = rgb(74, 84, 124), decay = rgb(40, 46, 84), clouds = rgb(112, 124, 166),
}
local OVERCAST = rgb(128, 132, 146)

while ReplicatedStorage:GetAttribute("ClimaInicio") == nil do
	task.wait(0.2)
end

-- Os efeitos criados por server/Ambience são achados pela classe: o nome padrão
-- nem sempre é igual a ela (ColorCorrectionEffect se chama "ColorCorrection")
local function effect(parent, class)
	local found = parent:FindFirstChildOfClass(class)
	while not found do
		task.wait(0.2)
		found = parent:FindFirstChildOfClass(class)
	end
	return found
end

local atmosphere = effect(Lighting, "Atmosphere")
local correction = effect(Lighting, "ColorCorrectionEffect")
local rays = effect(Lighting, "SunRaysEffect")
local clouds = effect(Workspace.Terrain, "Clouds")

-- Chuva: uma placa invisível que acompanha a câmera --------------------------
local cloudPlate = Instance.new("Part")
cloudPlate.Name = "NuvemDeChuva"
cloudPlate.Anchored = true
cloudPlate.CanCollide = false
cloudPlate.CanQuery = false
cloudPlate.CanTouch = false
cloudPlate.Transparency = 1
cloudPlate.Size = Vector3.new(80, 1, 80)
cloudPlate.Parent = Workspace

local drops = Instance.new("ParticleEmitter")
drops.Texture = "rbxasset://textures/particles/SquareParticle.png"
drops.Color = ColorSequence.new(rgb(190, 208, 240))
drops.Size = NumberSequence.new(0.14)
drops.Squash = NumberSequence.new(2.4)
drops.Transparency = NumberSequence.new(0.45)
drops.Lifetime = NumberRange.new(0.5, 0.65)
drops.Speed = NumberRange.new(60, 75)
drops.EmissionDirection = Enum.NormalId.Bottom
drops.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
drops.WindAffectsDrag = true
drops.Drag = 0.2
drops.LightInfluence = 0.7
drops.Rate = 0
drops.Parent = cloudPlate

local function sound(id)
	if id == "" then
		return nil
	end
	local instance = Instance.new("Sound")
	instance.SoundId = id
	instance.Parent = cloudPlate
	return instance
end

local rainSound = sound(Effects.Sounds.rain)
if rainSound then
	rainSound.Looped = true
	rainSound.Volume = 0
	rainSound:Play()
end
local thunder = sound(Effects.Sounds.thunder)

-- Há um teto sobre a câmera, ou ela está no subsolo?
local function indoors(eye)
	if eye.Y < -3 then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if player.Character then { player.Character } else {}
	return Workspace:Raycast(eye, Vector3.new(0, 120, 0), params) ~= nil
end

-- Aviso do dia ---------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "ClimaHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 58) -- abaixo das mensagens do jogo
label.Size = UDim2.fromOffset(250, 22)
label.BackgroundColor3 = rgb(20, 20, 30)
label.BackgroundTransparency = 0.45
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.Gotham
label.TextSize = 13
label.Parent = gui

local shownDay, announceUntil = nil, 0
local function announce(state)
	if state.day ~= shownDay then
		shownDay = state.day
		announceUntil = os.clock() + 6
	end
	local big = os.clock() < announceUntil
	label.TextSize = if big then 17 else 13
	label.Size = UDim2.fromOffset(if big then 310 else 250, if big then 32 else 22)
	label.Text = string.format("Dia %d · %s", state.day, state.label)
end

-- Relâmpago ------------------------------------------------------------------
local flash, inside = 0, false

ReplicatedStorage:GetAttributeChangedSignal("Relampago"):Connect(function()
	flash = if inside then 0.18 else 0.55
	task.delay(0.22, function()
		flash = math.max(flash, if inside then 0.12 else 0.4) -- segundo clarão
	end)
	if thunder then
		task.delay(random:NextNumber(0.4, 2.5), function()
			thunder.Volume = if inside then 0.35 else 0.8
			thunder:Play()
		end)
	end
end)

-- Laço -----------------------------------------------------------------------
local sinceRoof, rainRate = 1, 0

local function apply(state)
	local night = Weather.night(state.clock)
	local function mix(field)
		return DAY[field]:Lerp(NIGHT[field], night)
	end
	local gray = state.cloud * 0.45

	Lighting.ClockTime = state.clock
	local brightness = DAY.brightness + (NIGHT.brightness - DAY.brightness) * night
	Lighting.Brightness = brightness * state.sun * (1 - 0.18 * state.cloud) + flash * 3
	Lighting.Ambient = mix("ambient")
	Lighting.OutdoorAmbient = mix("outdoor"):Lerp(OVERCAST, gray * (1 - night))

	atmosphere.Color = mix("air"):Lerp(OVERCAST, gray * (1 - night))
	atmosphere.Decay = mix("decay")
	atmosphere.Density = 0.25 + 0.22 * state.fog + 0.03 * state.cloud
	atmosphere.Haze = 1 + 2.2 * state.fog

	clouds.Cover = 0.18 + 0.78 * state.cloud
	clouds.Density = 0.35 + 0.5 * state.cloud
	clouds.Color = mix("clouds"):Lerp(rgb(120, 124, 140), state.rain * 0.8)

	correction.Brightness = -0.02 + flash
	correction.Saturation = 0.07 - 0.28 * state.rain + math.max(state.sun - 1, 0) * 0.4
	rays.Intensity = 0.07 * state.sun * (1 - state.cloud) * (1 - night)

	Workspace.GlobalWind = Vector3.new(16 * state.wind, 0, 7 * state.wind)
	Workspace.Terrain.WaterWaveSize = 0.1 + 0.28 * state.wind
	Workspace.Terrain.WaterWaveSpeed = 8 + 14 * state.wind
end

while true do
	local step = task.wait(0.1)
	local seed, start = ReplicatedStorage:GetAttribute("ClimaSemente"), ReplicatedStorage:GetAttribute("ClimaInicio")
	local state = Weather.state(seed, Workspace:GetServerTimeNow() - start)

	local camera = Workspace.CurrentCamera
	local eye = camera.CFrame.Position
	sinceRoof += step
	if sinceRoof >= 0.25 then
		sinceRoof = 0
		inside = indoors(eye)
	end

	local wanted = if inside then 0 else Effects.rate(state.rain * 800, touch)
	rainRate += (wanted - rainRate) * math.min(step * 4, 1)
	drops.Rate = if rainRate < 1 then 0 else rainRate
	local look = camera.CFrame.LookVector
	cloudPlate.CFrame = CFrame.new(eye + Vector3.new(look.X * 18, 28, look.Z * 18))
	if rainSound then
		rainSound.Volume = state.rain * (if inside then 0.18 else 0.6)
	end

	apply(state)
	flash = math.max(flash - step * 2.6, 0)
	announce(state)
end
