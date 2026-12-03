--// Picos de Geada, ao norte: duas rampas de escada, uma saliência e uma caverna.
--// Luau puro.
local Peaks = {}

Peaks.Ledge = 36 -- altura da saliência e do piso da caverna
Peaks.Half = 18 -- altura do primeiro patamar
Peaks.Cave = { minX = -20, maxX = 20, minZ = -820, maxZ = -758 }
-- Bolas de terreno que dão forma à montanha: { material, x, y, z, raio }
Peaks.Mounds = {
	{ "Rock", -124, 8, -822, 44 }, { "Rock", 124, 8, -822, 44 },
	{ "Rock", -84, 44, -864, 40 }, { "Rock", 84, 44, -864, 40 },
	{ "Rock", 0, 84, -840, 34 }, { "Snow", 0, 108, -840, 22 },
	{ "Snow", -70, 80, -854, 20 }, { "Snow", 70, 80, -854, 20 },
	-- crista irregular na frente, para a montanha não parecer um caixote.
	-- Perto da trilha nada passa de z -760, a face da montanha
	{ "Rock", -62, 70, -792, 24 }, { "Rock", -20, 66, -782, 18 }, { "Rock", 22, 72, -796, 22 },
	{ "Rock", 52, 74, -788, 22 }, { "Rock", 92, 62, -790, 22 },
	{ "Snow", -62, 86, -798, 14 }, { "Snow", 52, 90, -796, 13 },
	{ "Rock", -52, 36, -776, 15 }, { "Rock", -82, 18, -778, 18 }, { "Rock", -108, 4, -788, 26 },
	{ "Rock", 108, 34, -778, 16 }, { "Rock", 116, 4, -780, 22 },
	{ "Rock", -98, 46, -828, 30 }, { "Rock", 98, 46, -828, 30 },
}

function Peaks.build(ctx)
	local add, G = ctx.add, ctx.G
	local ledge, half, cave = Peaks.Ledge, Peaks.Half, Peaks.Cave

	-- Terreno: a montanha, a geada no pé e a caverna cortada nela. O terreno liso
	-- avança 2 studs: a face da montanha fica em z -758 e o piso da caverna o cobre
	ctx.op({ kind = "paint", material = "Snow", x = 0, z = -730, radius = 96 })
	ctx.fill("Rock", -96, 96, -4, 72, -880, -760)
	for _, mound in Peaks.Mounds do
		ctx.op({ kind = "ball", material = mound[1], x = mound[2], y = mound[3], z = mound[4], radius = mound[5] })
	end
	ctx.fill("Air", cave.minX, cave.maxX, ledge - 4, ledge + 20, cave.minZ, -756)
	-- Rocha que sustenta a saliência
	ctx.fill("Rock", cave.minX, 82, -4, ledge - 8, -760, -744)
	ctx.clear({ minX = -170, maxX = 170, minZ = -900, maxZ = -690 })

	ctx.path({ -300, 140 }, { -300, -120 }, { -300, -320 }, { -200, -480 }, { -40, -640 }, { 80, -690 }, { 80, -713 })

	-- Degrau fino sobre pilares espaçados: por baixo há vãos, não um muro maciço
	local TREAD = 1.4
	local function onPillars(steps, crossMin, crossMax, topAt)
		ctx.addAll("EscadaDosPicos", "cliff", steps)
		for x = 18, 66, 8 do
			add("PilarDosPicos", "cliff", x - 1, x + 1, -1, topAt(x) - 0.5, crossMin, crossMax)
		end
		return steps
	end

	-- Primeira rampa sobe para o oeste; a segunda volta para o leste
	local first = onPillars(G.stairs({
		axis = "x", crossMin = -718, crossMax = -708, from = 70, to = 14, fromY = 0, toY = half, thickness = TREAD,
	}), -718, -708, function(x)
		return (70 - x) / 56 * half
	end)
	ctx.banister(first, "x", -708.6, -708)
	ctx.banister(first, "x", -718, -717.4)
	add("PatamarDoPico", "cliff", 2, 14, half - TREAD, half, -740, -708)
	for _, x in { 4, 12 } do
		add("PilarDosPicos", "cliff", x - 1, x + 1, -1, half - 0.5, -740, -708)
	end
	add("GuardaCorpo", "rail", 2, 2.6, half, half + 3.5, -740, -708)
	add("GuardaCorpo", "rail", 2, 14, half, half + 3.5, -708.6, -708)
	add("GuardaCorpo", "rail", 13.4, 14, half, half + 3.5, -730, -718)

	local second = onPillars(G.stairs({
		axis = "x", crossMin = -740, crossMax = -730, from = 14, to = 70, fromY = half, toY = ledge, thickness = TREAD,
	}), -740, -730, function(x)
		return half + (x - 14) / 56 * (ledge - half)
	end)
	ctx.banister(second, "x", -730.6, -730)
	add("PatamarDoPico", "cliff", 70, 82, ledge - TREAD, ledge, -740, -730)
	for _, x in { 72, 80 } do
		add("PilarDosPicos", "cliff", x - 1, x + 1, -1, ledge - 0.5, -740, -730)
	end
	add("GuardaCorpo", "rail", 70, 82, ledge, ledge + 3.5, -730.6, -730)
	add("GuardaCorpo", "rail", 81.4, 82, ledge, ledge + 3.5, -740, -730)

	-- Saliência até a boca da caverna
	add("Saliencia", "cliff", cave.minX, 82, ledge - 3, ledge, cave.maxZ, -740)
	add("GuardaCorpo", "rail", cave.minX, 70, ledge, ledge + 3.5, -740.6, -740)
	add("GuardaCorpo", "rail", cave.minX, cave.minX + 0.6, ledge, ledge + 3.5, cave.maxZ, -740)
	add("GuardaCorpo", "rail", 81.4, 82, ledge, ledge + 3.5, cave.maxZ, -740)

	add("PisoDaCaverna", "ice", cave.minX, cave.maxX, ledge - 3, ledge, cave.minZ, cave.maxZ)
end

return Peaks
