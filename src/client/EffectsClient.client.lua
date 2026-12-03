--// Efeitos que cada aparelho desenha: luz de fogo tremulando, menos partículas
--// no celular e chama viva só nas velas próximas
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Effects = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Effects"))

local touch = UserInputService.TouchEnabled
local random = Random.new()

-- Chama fn para o que já tem a etiqueta e para o que ainda vai chegar
local function each(tag, fn)
	for _, instance in CollectionService:GetTagged(tag) do
		fn(instance)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
end

local adjusted = setmetatable({}, { __mode = "k" })
each("ParticulaDeFogo", function(particles)
	if not adjusted[particles] then
		adjusted[particles] = true
		particles.Rate = Effects.rate(particles.Rate, touch)
	end
end)

local lights = {} -- [PointLight] = { base, seed }
each("LuzDeFogo", function(light)
	lights[light] = lights[light] or { base = light.Brightness, seed = random:NextNumber(0, 50) }
end)

local flames = {} -- [Part] = emissor local ou false
each("ChamaDeVela", function(part)
	flames[part] = flames[part] or false
end)

local function candleParticles(part)
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxasset://textures/particles/fire_main.dds"
	particles.Color = ColorSequence.new(Color3.fromRGB(255, 220, 130), Color3.fromRGB(240, 100, 30))
	particles.Size = NumberSequence.new(part.Size.X * 0.9, 0.05)
	particles.Transparency = NumberSequence.new(0.2, 1)
	particles.Lifetime = NumberRange.new(0.18, 0.32)
	particles.Speed = NumberRange.new(0.8, 1.4)
	particles.Rate = Effects.rate(14, touch)
	particles.LightEmission = 1
	particles.LightInfluence = 0
	particles.LockedToPart = true
	particles.Parent = part
	return particles
end

local function updateCandles(eye)
	local parts, points = {}, {}
	for part in flames do
		if part.Parent then
			table.insert(parts, part)
			local p = part.Position
			table.insert(points, { x = p.X, y = p.Y, z = p.Z })
		else
			flames[part] = nil
		end
	end
	local chosen = {}
	for _, index in Effects.nearest(points, eye.X, eye.Y, eye.Z) do
		chosen[parts[index]] = true
	end
	for _, part in parts do
		if chosen[part] and not flames[part] then
			flames[part] = candleParticles(part)
		elseif not chosen[part] and flames[part] then
			flames[part]:Destroy()
			flames[part] = false
		end
	end
end

local sinceCandles = 1
while true do
	local step = task.wait(1 / 15)
	local camera = workspace.CurrentCamera
	local eye = camera.CFrame.Position
	local now = os.clock()
	for light, state in lights do
		local holder = light.Parent
		if not holder then
			lights[light] = nil
		elseif (holder.Position - eye).Magnitude < 90 then
			light.Brightness = state.base * Effects.flicker(now, state.seed)
		end
	end
	sinceCandles += step
	if sinceCandles >= 0.5 then
		sinceCandles = 0
		updateCandles(eye)
	end
end
