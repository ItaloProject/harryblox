--// Testes dos enfeites de parede, quadros e brasão do uniforme.
--// Rodar: bash tests/run.sh
local Geometry = require("../src/server/castle/Geometry")
local Trim = require("../src/server/Trim")

local failures = {}
local function check(name, case)
	local ok, message = pcall(case)
	if not ok then
		table.insert(failures, name .. ": " .. tostring(message))
	end
end

local function wall(length, base, height)
	return { style = "innerWall", box = Geometry.box(0, length, base, base + height, -1, 1) }
end

local function panelsOf(piece)
	local list = {}
	for _, trim in Trim.walls({ piece }, { 0.5 }) do
		if trim.name == "Painel" then
			table.insert(list, trim)
		end
	end
	return list
end

check("painéis ficam centralizados na parede", function()
	for _, length in { 9, 14, 19, 23, 40 } do
		local low, high = math.huge, -math.huge
		for _, trim in panelsOf(wall(length, 0.5, 20)) do
			low = math.min(low, trim.box.minX)
			high = math.max(high, trim.box.maxX)
		end
		assert(low >= 1 and high <= length - 1, "painel encostado na ponta, parede " .. length)
		assert(math.abs(low - (length - high)) < 0.01, string.format("parede %d: sobra %.1f de um lado e %.1f do outro", length, low, length - high))
	end
end)

check("trecho acima de porta não ganha painel", function()
	assert(#panelsOf(wall(10, 14.5, 8)) == 0, "painel acima da porta")
end)

check("painel que atravessa um objeto é retirado", function()
	local panels = panelsOf(wall(9, 0.5, 20))
	assert(#panels == 2, "esperava um painel em cada face")
	-- placa atravessando o painel da face z maior; a própria parede só encosta
	local sign = Geometry.box(3, 6, 3, 4, 1, 1.5)
	local left = Trim.clear(panels, { wall(9, 0.5, 20).box, sign })
	assert(#left == 1, "sobraram " .. #left)
	assert(left[1].box.minZ < 0, "retirou o painel do lado errado")
	-- objeto afastado da parede não conta
	assert(#Trim.clear(panels, { Geometry.box(3, 6, 3, 4, 1.4, 3) }) == 2, "retirou painel livre")
end)

check("estrelas se espalham pelo céu sem cobrir a lua nem o castelo", function()
	local values, index = { 0.1, 0.9, 0.35, 0.7, 0.55, 0.2, 0.8, 0.45 }, 0
	local stars = Trim.stars(function()
		index = index % #values + 1
		return values[index]
	end, 4)
	assert(#stars == 4, "esperava 4 estrelas")
	local low, high = math.huge, -math.huge
	for _, star in stars do
		low, high = math.min(low, star.along), math.max(high, star.along)
		assert(math.abs(star.along) <= 2.1 and star.drop >= -2.7 and star.drop <= 0.4, "estrela fora do céu")
		assert(math.abs(star.along - Trim.MOON.along) > 0.7 or math.abs(star.drop - Trim.MOON.drop) > 0.7, "estrela sobre a lua")
	end
	assert(high - low >= 2, "estrelas empilhadas na mesma vertical")
end)

check("emblema do quadro é um losango", function()
	local strips = Trim.diamond()
	assert(#strips >= 5, "poucas faixas para parecer um losango")
	local middle = (#strips + 1) // 2
	for i = 2, middle do
		assert(strips[i].halfWidth > strips[i - 1].halfWidth, "não alarga até o meio")
		assert(strips[#strips - i + 1].halfWidth == strips[i].halfWidth, "não é simétrico")
	end
	for i = 2, #strips do
		local above, below = strips[i - 1], strips[i]
		assert(math.abs((above.drop + above.halfHeight) - (below.drop - below.halfHeight)) < 0.01, "faixas com fresta ou sobrepostas")
	end
end)

check("emblema contrasta com o fundo em todas as Ordens", function()
	local function light(c)
		return (c[1] * 0.3 + c[2] * 0.59 + c[3] * 0.11) / 255
	end
	assert(#Trim.CRESTS == 4, "uma combinação por Ordem")
	for i, look in Trim.CRESTS do
		assert(math.abs(light(look.field) - light(look.emblem)) >= 0.25, "emblema some no fundo da Ordem " .. i)
	end
end)

check("montanha da paisagem sai da terra e afina até o pico", function()
	local peaks = {}
	for _, layer in Trim.mountain() do
		assert(math.abs(layer.along) + layer.halfWidth <= 2.3, "montanha passa da tela")
		peaks[layer.peak] = peaks[layer.peak] or {}
		table.insert(peaks[layer.peak], layer)
	end
	assert(#peaks >= 2, "esperava ao menos dois picos")
	for _, layers in peaks do
		assert(#layers >= 4, "pico com poucas camadas")
		local ground = 0.7 -- topo da faixa de terra
		for i, layer in layers do
			assert(math.abs(layer.drop + layer.halfHeight - ground) < 0.01, "camada solta no ar")
			assert(i == 1 or layer.halfWidth < layers[i - 1].halfWidth, "pico não afina")
			ground = layer.drop - layer.halfHeight
		end
		assert(layers[#layers].snow, "pico sem neve no alto")
	end
end)

check("brasão do uniforme não cobre o broche nem as lapelas", function()
	for _, size in { { 2, 1.6 }, { 1.7, 1.5 }, { 2.4, 2 } } do
		local chest = Trim.chest(size[1], size[2])
		local crest, brooch, lapel = chest.crest, chest.brooch, chest.lapel
		local half = crest.side * math.sqrt(2) / 2
		local apartX = math.abs(crest.x - brooch.x) >= half + brooch.width / 2
		local apartY = math.abs(crest.y - brooch.y) >= half + brooch.height / 2
		assert(apartX or apartY, "brasão sobre o broche")
		assert(math.abs(crest.x) + half <= size[1] / 2 and math.abs(crest.y) + half <= size[2] / 2, "brasão fora do peito")
		-- losango contra a borda externa da lapela do mesmo lado
		for step = -10, 10 do
			local y = crest.y + half * step / 10
			local reach = half - math.abs(y - crest.y)
			local edge = lapel.x + (y - lapel.y) * math.tan(lapel.tilt) + lapel.width / 2 / math.cos(lapel.tilt)
			assert(math.abs(crest.x) - reach >= edge, "brasão sobre a lapela")
		end
	end
end)

if #failures > 0 then
	error("ambiente: " .. #failures .. " falha(s)\n  " .. table.concat(failures, "\n  "))
end
print("ambiente: OK")
