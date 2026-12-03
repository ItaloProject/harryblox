--// Mobília dos andares de cima das alas (as paredes estão em castle/Layout)
local Upper = {}

function Upper.build(ctx)
	local add, shelf = ctx.add, ctx.shelf
	local FIRST, SECOND = ctx.levels.First, ctx.levels.Second

	local function studentDesk(x, floor, z)
		add("Carteira", "desk", x, x + 2, floor, floor + 2.8, z - 4, z + 4)
		add("Banco", "wood", x - 3, x - 1.5, floor, floor + 1.6, z - 4, z + 4)
	end

	-- 1º andar, leste: História da Magia
	for _, x in { 96, 112, 128, 144 } do
		for _, z in { -120, -94 } do
			studentDesk(x, FIRST, z)
		end
	end
	add("MesaDeAula", "desk", 164, 167, FIRST, FIRST + 3, -113, -101)

	-- 1º andar, leste: Criaturas (carteiras ao norte, viveiros ao sul)
	for _, x in { 96, 112, 128, 144 } do
		studentDesk(x, FIRST, -77)
	end
	for _, x in { 96, 116, 136, 156 } do
		add("Viveiro", "grille", x, x + 10, FIRST, FIRST + 8, -52, -43)
	end
	add("MesaDeAula", "desk", 164, 167, FIRST, FIRST + 3, -69, -57)

	-- 2º andar, oeste: Gabinete da Direção
	local DAIS = SECOND + 1
	add("Estrado", "stone", -176, -152, SECOND, DAIS, -128, -86)
	add("MesaDaDirecao", "desk", -166, -163, DAIS, DAIS + 3, -113, -101)
	shelf(-148, -100, SECOND, 12, -128, -126, { "maxZ" })
	shelf(-148, -100, SECOND, 12, -88, -86, { "minZ" })
	add("Planetario", "marble", -122, -118, SECOND, SECOND + 3, -119, -115)
	ctx.anchors.teachers.celeste = { x = -171, y = DAIS, z = -107, lookX = -150, lookZ = -107 }

	-- 2º andar, oeste: Sala dos Troféus
	for _, x in { -160, -140, -120, -100 } do
		for _, z in { -75, -51 } do
			add("Vitrine", "wood", x - 3, x + 3, SECOND, SECOND + 4, z - 3, z + 3)
		end
	end

	-- 2º andar, leste: Sala de Encantamentos
	for _, x in { 100, 126, 152 } do
		for _, z in { -115, -55 } do
			add("MesaDeEncanto", "desk", x - 5, x + 5, SECOND, SECOND + 3, z - 3, z + 3)
		end
	end
end

return Upper
