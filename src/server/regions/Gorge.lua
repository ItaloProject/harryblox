--// Desfiladeiro ao sul do castelo e a Ponte Velha que o atravessa. Luau puro.
local Gorge = {}

Gorge.Rect = { minX = -260, maxX = 260, minZ = 280, maxZ = 340 }
Gorge.Floor = -40 -- topo do leito
Gorge.Deck = 0.6 -- tabuleiro da ponte
-- Faixa dos pilares por onde passa a galeria secreta (regions/Tunnel)
Gorge.Gallery = { bottom = -23, top = -8.8 }

function Gorge.build(ctx)
	local add, addAll, G = ctx.add, ctx.addAll, ctx.G
	local rect, floor, deck = Gorge.Rect, Gorge.Floor, Gorge.Deck

	-- Rocha por baixo (o chão do mapa é raso) e o vão cortado nela
	ctx.fill("Rock", -276, 276, -64, -24, 264, 356)
	ctx.fill("Air", rect.minX, rect.maxX, floor - 4, 8, rect.minZ, rect.maxZ)
	ctx.hole(rect)
	ctx.clear(rect)
	add("LeitoDoDesfiladeiro", "rock", rect.minX - 2, rect.maxX + 2, floor - 2, floor, rect.minZ - 2, rect.maxZ + 2)

	ctx.path({ 0, 190 }, { 0, 268 })
	ctx.path({ 0, 352 }, { 0, 384 })

	-- Ponte Velha
	add("PonteVelha", "oldStone", -9, 9, -1, deck, 272, 348)
	for _, side in { -9, 8 } do
		add("Parapeito", "oldStone", side, side + 1, deck, deck + 3.5, 272, 348)
	end
	for _, z in { 297, 317 } do
		add("PilarDaPonte", "oldStone", -7, 7, floor, Gorge.Gallery.bottom, z, z + 6)
		add("PilarDaPonte", "oldStone", -7, 7, Gorge.Gallery.top, -1, z, z + 6)
	end
	-- Muretas na beira, dos dois lados da ponte
	for _, z in { 278, 340.6 } do
		add("Mureta", "oldStone", -40, -9, -1, 2.5, z, z + 1.4)
		add("Mureta", "oldStone", 9, 40, -1, 2.5, z, z + 1.4)
	end

	-- Quem cai volta por uma escada encostada na parede norte
	local steps = G.stairs({
		axis = "x", crossMin = 283, crossMax = 291, from = 40, to = 100, fromY = floor, toY = deck,
	})
	addAll("EscadaDoDesfiladeiro", "oldStone", steps)
	ctx.banister(steps, "x", 291, 291.6)
	add("PatamarDoDesfiladeiro", "oldStone", 100, 110, floor, deck, 276, 291)
	add("GuardaCorpo", "rail", 100, 110, deck, deck + 3.5, 291, 291.6)
	add("GuardaCorpo", "rail", 110, 110.6, deck, deck + 3.5, 280, 291.6)
end

return Gorge
