--// Luz, céu, nuvens, água e cores do terreno: um fim de tarde dourado
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local Ambience = {}

-- Reaproveita o efeito que já exista, para não empilhar a cada partida
local function effect(parent, class, properties)
	local instance = parent:FindFirstChildOfClass(class) or Instance.new(class)
	for name, value in properties do
		instance[name] = value
	end
	instance.Parent = parent
	return instance
end

local TERRAIN = {
	LeafyGrass = Color3.fromRGB(100, 140, 64),
	Grass = Color3.fromRGB(100, 140, 64),
	Cobblestone = Color3.fromRGB(152, 138, 120),
	Rock = Color3.fromRGB(116, 112, 112),
	Snow = Color3.fromRGB(232, 238, 250),
	Sand = Color3.fromRGB(212, 192, 148),
	Slate = Color3.fromRGB(112, 108, 134),
}

function Ambience.apply()
	Lighting.ClockTime = 16.6
	Lighting.GeographicLatitude = 28
	Lighting.Brightness = 2.7
	Lighting.Ambient = Color3.fromRGB(82, 80, 100) -- baixo, para os salões não estourarem
	Lighting.OutdoorAmbient = Color3.fromRGB(138, 128, 148)
	Lighting.ColorShift_Top = Color3.fromRGB(242, 233, 212) -- menos laranja dentro de casa
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.ShadowSoftness = 0.2
	Lighting.GlobalShadows = true

	effect(Lighting, "Atmosphere", {
		Density = 0.27,
		Offset = 0.2,
		Color = Color3.fromRGB(205, 195, 210),
		Decay = Color3.fromRGB(150, 118, 130),
		Glare = 0.12,
		Haze = 1.2,
	})
	effect(Lighting, "Sky", {
		SunAngularSize = 8,
		MoonAngularSize = 11,
		StarCount = 3000,
	})
	effect(Lighting, "BloomEffect", { Intensity = 0.32, Size = 18, Threshold = 1.95 })
	effect(Lighting, "ColorCorrectionEffect", {
		Brightness = -0.02,
		Contrast = 0.07,
		Saturation = 0.07,
		TintColor = Color3.fromRGB(250, 246, 240),
	})
	effect(Lighting, "SunRaysEffect", { Intensity = 0.05, Spread = 0.55 })

	local terrain = Workspace.Terrain
	effect(terrain, "Clouds", {
		Cover = 0.58,
		Density = 0.62,
		Color = Color3.fromRGB(255, 232, 220),
	})
	terrain.WaterColor = Color3.fromRGB(44, 108, 138)
	terrain.WaterReflectance = 0.85
	terrain.WaterTransparency = 0.35
	terrain.WaterWaveSize = 0.1
	terrain.WaterWaveSpeed = 8
	for material, color in TERRAIN do
		terrain:SetMaterialColor(Enum.Material[material], color)
	end
end

return Ambience
