--// Caminho secreto até a Doceria, do portão para fora: gruta dos cristais, galeria
--// sob a Ponte Velha, trecho sob a vila e o depósito com a escada. Luau puro.
--// O começo, dentro da área do castelo, está em castle/Cellar.
local Tunnel = {}

Tunnel.Floor = -21.4 -- topo do piso, igual ao do subsolo
Tunnel.Top = -10.4 -- face de baixo do teto, igual à da outra passagem
Tunnel.Windows = { 290, 310, 330 } -- centros (z) das janelas da galeria
Tunnel.Shaft = { minX = 53, maxX = 63, minZ = 479.5, maxZ = 505 } -- vão da escada
Tunnel.Store = { minX = 50, maxX = 69, minZ = 478, maxZ = 522, floor = 0.6, top = 14.6 }

local FLOOR, TOP = Tunnel.Floor, Tunnel.Top

function Tunnel.build(ctx)
	local add, addAll, G = ctx.add, ctx.addAll, ctx.G

	local function floor(minX, maxX, minZ, maxZ)
		add("PisoDoTunel", "paving", minX, maxX, FLOOR - 1.6, FLOOR, minZ, maxZ)
	end
	local function ceiling(minX, maxX, minZ, maxZ)
		add("TetoDoTunel", "rock", minX, maxX, TOP, TOP + 1.6, minZ, maxZ)
	end
	local function side(minX, maxX, minZ, maxZ)
		add("ParedeDoTunel", "oldStone", minX, maxX, FLOOR, TOP, minZ, maxZ)
	end
	local function straight(fromZ, toZ)
		floor(-8, 8, fromZ, toZ)
		ceiling(-8, 8, fromZ, toZ)
		side(-8, -6, fromZ, toZ)
		side(6, 8, fromZ, toZ)
	end

	-- Gruta dos cristais, com um nicho a oeste
	floor(-20, 20, 150, 202)
	ceiling(-20, 20, 150, 202)
	floor(-30, -20, 168, 180)
	ceiling(-30, -20, 168, 180)
	for _, z in { 150, 200 } do
		side(-20, -6, z, z + 2)
		side(6, 20, z, z + 2)
	end
	side(18, 20, 152, 200)
	side(-20, -18, 152, 170)
	side(-20, -18, 178, 200)
	side(-30, -20, 168, 170)
	side(-30, -20, 178, 180)
	side(-30, -28, 170, 178)
	add("Bau", "wood", -28, -26.5, FLOOR, FLOOR + 2, 172.5, 175.5)

	straight(202, 280)

	-- Galeria sob a ponte: três janelas envidraçadas de cada lado
	floor(-8, 8, 280, 340)
	ceiling(-8, 8, 280, 340)
	local openings = {}
	for _, z in Tunnel.Windows do
		table.insert(openings, { center = z, width = 6, height = 4, sill = 3.5 })
	end
	for _, x in { -7, 7 } do
		ctx.wall("ParedeDaGaleria", "oldStone", "z", 280, 340, x, 2, FLOOR, TOP, openings)
		for _, z in Tunnel.Windows do
			add("VidroDaGaleria", "glass", x - 0.2, x + 0.2, FLOOR + 3.5, FLOOR + 7.5, z - 3, z + 3)
		end
	end

	-- Sob a vila, e o cotovelo para leste
	floor(-8, 8, 340, 465)
	ceiling(-8, 8, 340, 465)
	side(-8, -6, 340, 481)
	side(6, 8, 340, 465)
	floor(-8, 65, 465, 481)
	ceiling(-8, 65, 465, 479)
	ceiling(-8, 53, 479, 481)
	side(6, 65, 465, 467)
	side(-6, 53, 479, 481)
	side(63, 65, 467, 479)

	-- Poço da escada: muros de arrimo até o piso do depósito
	local shaft, store = Tunnel.Shaft, Tunnel.Store
	floor(51, 65, 481, 507)
	for _, x in { 51, 63 } do
		add("ParedeDoPoco", "oldStone", x, x + 2, FLOOR, -1, 479, 507)
	end
	add("ParedeDoPoco", "oldStone", 53, 63, FLOOR, -1, shaft.maxZ, 507)
	add("ParedeDoPoco", "oldStone", 53, 63, TOP + 1.6, -1, 477, 479)
	addAll("EscadaDaDoceria", "oldStone", G.stairs({
		axis = "z", crossMin = shaft.minX, crossMax = shaft.maxX,
		from = 479, to = shaft.maxZ, fromY = FLOOR, toY = store.floor,
	}))

	-- Depósito nos fundos da Doceria; a oeste, a partir de z = 496, é a própria loja
	addAll("PisoDoDeposito", "planks", G.floor({
		minX = store.minX, maxX = store.maxX, minY = -1, maxY = store.floor, minZ = store.minZ, maxZ = store.maxZ,
	}, { shaft }))
	local function room(minX, maxX, minZ, maxZ)
		add("ParedeDoDeposito", "plaster", minX, maxX, store.floor, store.top, minZ, maxZ)
	end
	room(50, 69, 478, shaft.minZ)
	room(50, 69, 520.5, 522)
	room(67.5, 69, shaft.minZ, 520.5)
	room(50, 51.5, shaft.minZ, 496)
	add("ForroDoDeposito", "timber", store.minX, store.maxX, store.top, store.top + 1, store.minZ, store.maxZ)
	add("GuardaCorpo", "rail", shaft.minX - 0.6, shaft.minX, store.floor, store.floor + 3.5, shaft.minZ, shaft.maxZ)
	add("GuardaCorpo", "rail", shaft.maxX, shaft.maxX + 0.6, store.floor, store.floor + 3.5, shaft.minZ, shaft.maxZ)
	for _, z in { 481, 487 } do
		add("Caixote", "wood", 64.5, 67.5, store.floor, store.floor + 3, z, z + 3)
	end

	-- Calçada que tampa o terreno retirado em volta do poço
	add("Calcada", "paving", 48, 50, -1, 0.3, 476, 496)
	add("Calcada", "paving", 50, 68, -1, 0.3, 476, 478)

	-- Terreno retirado (grade de 4), com folga atrás das paredes
	ctx.hole({ minX = 48, maxX = 68, minZ = 476, maxZ = 508 })
	ctx.fill("Air", -32, 24, -24, -8, 148, 204)
	ctx.fill("Air", -12, 12, -24, -8, 200, 284)
	ctx.fill("Air", -12, 12, -24, -8, 336, 468)
	ctx.fill("Air", -12, 68, -24, -8, 460, 484)
	ctx.fill("Air", 48, 68, -24, 4, 476, 508)
end

return Tunnel
