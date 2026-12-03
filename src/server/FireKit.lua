--// Fogo de verdade: lenha, brasas, labaredas, fumaça, fagulhas e uma luz que o
--// cliente faz tremular (client/EffectsClient). Só texturas que vêm no Roblox
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Effects = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Effects"))
local Kit = require(script.Parent:WaitForChild("BuildKit"))

local FireKit = {}

local FLAME = "rbxasset://textures/particles/fire_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local LOG = Color3.fromRGB(70, 44, 28)
local GLOWING = Color3.fromRGB(255, 96, 28)
local LIGHT = Color3.fromRGB(255, 145, 62)

local function sequence(...)
	local values = { ... }
	local keys = {}
	for i, value in values do
		table.insert(keys, NumberSequenceKeypoint.new((i - 1) / (#values - 1), value))
	end
	return NumberSequence.new(keys)
end

local function emitter(parent, name, spec, properties)
	local particles = Instance.new("ParticleEmitter")
	particles.Name = name
	particles.Rate = spec.rate
	particles.Lifetime = NumberRange.new(spec.lifetime[1], spec.lifetime[2])
	particles.Rotation = NumberRange.new(0, 360)
	for key, value in properties do
		particles[key] = value
	end
	particles.Parent = parent
	CollectionService:AddTag(particles, "ParticulaDeFogo")
	return particles
end

-- source = peça invisível de onde as partículas sobem; scale = tamanho das labaredas
local function particles(source, fire, scale)
	emitter(source, "Labaredas", fire.flames, {
		Texture = FLAME,
		Color = ColorSequence.new(Color3.fromRGB(255, 214, 110), Color3.fromRGB(224, 62, 14)),
		Size = sequence(1.1 * scale, 1.4 * scale, 0.15 * scale),
		Transparency = sequence(0.35, 0.15, 1),
		Speed = NumberRange.new(1.2, 2.6),
		Acceleration = Vector3.new(0, 2.5, 0),
		RotSpeed = NumberRange.new(-60, 60),
		LightEmission = 0.85,
		LightInfluence = 0,
	})
	emitter(source, "Fumaca", fire.smoke, {
		Texture = SMOKE,
		Color = ColorSequence.new(Color3.fromRGB(70, 66, 64)),
		Size = sequence(0.6 * scale, 2 * scale),
		Transparency = sequence(1, 0.8, 1),
		Speed = NumberRange.new(1.4, 2.4),
		RotSpeed = NumberRange.new(-25, 25),
		LightInfluence = 1,
	})
	emitter(source, "Fagulhas", fire.embers, {
		Texture = SPARK,
		Color = ColorSequence.new(Color3.fromRGB(255, 190, 80), Color3.fromRGB(255, 80, 20)),
		Size = sequence(0.22, 0.04),
		Transparency = sequence(0, 1),
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(28, 28),
		Acceleration = Vector3.new(0, 1, 0),
		Drag = 1.5,
		LightEmission = 1,
		LightInfluence = 0,
	})
end

local function source(parent, position, size)
	local part = Kit.decor(Kit.block(parent, "Fogo", size, CFrame.new(position), GLOWING))
	part.Transparency = 1
	return part
end

local function flickering(parent, position, spec)
	local holder = Kit.lamp(parent, position, LIGHT, spec.range, spec.brightness)
	CollectionService:AddTag(holder:FindFirstChildOfClass("PointLight"), "LuzDeFogo")
	return holder
end

-- Lareira: o retângulo é a boca do fogo, no piso "floor"; light = lugar da luz
function FireKit.hearth(parent, minX, maxX, floor, minZ, maxZ, light)
	local alongX = (maxX - minX) >= (maxZ - minZ)
	local width = if alongX then maxX - minX else maxZ - minZ
	local depth = if alongX then maxZ - minZ else maxX - minX
	local fire = Effects.fire(width)
	local x, z = (minX + maxX) / 2, (minZ + maxZ) / 2

	-- duas toras cruzadas e um leito de brasas
	for _, turn in { -0.22, 0.22 } do
		local size = if alongX then Vector3.new(width * 0.8, 0.45, 0.45) else Vector3.new(0.45, 0.45, width * 0.8)
		local cframe = CFrame.new(x, floor + 0.55, z) * CFrame.Angles(0, turn * 0.5, 0)
		Kit.decor(Kit.block(parent, "Tora", size, cframe, LOG, Enum.Material.Wood))
	end
	for i = 1, 5 do
		local t = (i - 0.5) / 5 - 0.5
		local position = Vector3.new(if alongX then x + t * width * 0.8 else x, floor + 0.28, if alongX then z else z + t * width * 0.8)
		local size = Vector3.new(0.55, 0.25, 0.55)
		Kit.decor(Kit.ellipsoid(parent, "Brasas", position, size, GLOWING, Enum.Material.Neon))
	end

	local mouth = if alongX then Vector3.new(width * 0.7, 0.2, depth * 0.6) else Vector3.new(depth * 0.6, 0.2, width * 0.7)
	local base = source(parent, Vector3.new(x, floor + 0.8, z), mouth)
	particles(base, fire, math.clamp(width / 5, 0.7, 1.3))
	flickering(parent, light, fire.light)

	if Effects.Sounds.fireplace ~= "" then
		local sound = Instance.new("Sound")
		sound.SoundId = Effects.Sounds.fireplace
		sound.Looped = true
		sound.Volume = 0.45
		sound.RollOffMaxDistance = 40
		sound.Parent = base
		sound:Play()
	end
end

-- Fogareiro sob um caldeirão
function FireKit.small(parent, position)
	local fire = Effects.fire(1.5)
	local base = source(parent, position, Vector3.new(1.6, 0.2, 1.6))
	particles(base, fire, 0.55)
end

return FireKit
