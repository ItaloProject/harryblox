--// Medidas dos efeitos visuais. Luau puro, para ser testado fora do Studio.
local Effects = {}

-- Áudios da biblioteca do Roblox ("rbxassetid://..."). Vazio = sem som
Effects.Sounds = {
	fireplace = "", -- estalo da lareira
	rain = "", -- chuva (em repetição)
	thunder = "", -- trovão
}

Effects.CandleRange = 35 -- só velas a até esta distância ganham partículas
Effects.CandleLimit = 16

-- Partículas de um fogo com "width" studs de largura. lifetime = { mín, máx }
function Effects.fire(width)
	local w = math.clamp(width, 1.5, 10)
	return {
		flames = { rate = 8 + w * 4, lifetime = { 0.45, 0.8 } },
		smoke = { rate = 1 + w * 0.4, lifetime = { 1.2, 1.8 } },
		embers = { rate = 1 + w * 0.5, lifetime = { 0.9, 1.6 } },
		light = { range = 18 + w * 1.4, brightness = 1.5 },
	}
end

-- No celular (tela de toque) as partículas caem pela metade
function Effects.rate(rate, touch)
	return if touch then rate / 2 else rate
end

-- Multiplicador do brilho de uma luz de fogo no instante t; seed separa as luzes
function Effects.flicker(t, seed)
	return 1 + 0.18 * math.clamp(math.noise(t * 5.3, seed * 13.7, 0.31), -1, 1) + 0.09 * math.sin(t * 17 + seed * 5)
end

-- Índices dos pontos { x, y, z } mais próximos, dentro do alcance das velas
function Effects.nearest(points, x, y, z)
	local found = {}
	for i, p in points do
		local distance = (p.x - x) ^ 2 + (p.y - y) ^ 2 + (p.z - z) ^ 2
		if distance <= Effects.CandleRange ^ 2 then
			table.insert(found, { index = i, distance = distance })
		end
	end
	table.sort(found, function(a, b)
		return a.distance < b.distance
	end)
	local list = {}
	for i = 1, math.min(#found, Effects.CandleLimit) do
		list[i] = found[i].index
	end
	return list
end

return Effects
