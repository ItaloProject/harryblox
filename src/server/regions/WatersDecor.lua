--// Enfeites do lago (píer, ancoradouro, barcos) e das estufas e hortas
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Props = require(script.Parent.Parent:WaitForChild("castle"):WaitForChild("Props"))
local Lakeside = require(script.Parent:WaitForChild("Lakeside"))
local Gardens = require(script.Parent:WaitForChild("Gardens"))

local WatersDecor = {}

local box, sign, window = Props.box, Props.sign, Props.window

local NEON = Enum.Material.Neon
local PLANKS = Enum.Material.WoodPlanks
local WOOD = Enum.Material.Wood
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local FABRIC = Enum.Material.Fabric
local GLASS = Enum.Material.Glass
local GRASS = Enum.Material.Grass

local DARK_WOOD, GLOW = Props.DARK_WOOD, Props.GLOW
local TIMBER = Color3.fromRGB(110, 76, 48)
local IRON = Color3.fromRGB(45, 45, 52)
local FRAME = Color3.fromRGB(70, 105, 90)
local ROPE = Color3.fromRGB(180, 155, 110)
local LANTERN = Color3.fromRGB(150, 225, 255)
local PUMPKIN = Color3.fromRGB(225, 120, 30)
local LEAVES = { Color3.fromRGB(60, 120, 65), Color3.fromRGB(95, 145, 60), Color3.fromRGB(45, 100, 80) }

local random

local function ball(parent, name, x, y, z, diameter, color, material)
	return Kit.decor(Kit.ball(parent, name, Vector3.new(x, y, z), diameter, color, material))
end

local function column(parent, name, x, y, z, radius, height, color, material)
	return Kit.decor(Kit.column(parent, name, Vector3.new(x, y, z), radius, height, color, material))
end

local function lantern(parent, x, y, z, range, color)
	ball(parent, "Lanterna", x, y, z, 1, color or LANTERN, NEON)
	if range then
		Kit.lamp(parent, Vector3.new(x, y + 0.7, z), color or LANTERN, range, 1.1)
	end
end

-- Barco a remo; position = meio do casco na linha d'água
local function boat(parent, position, turn)
	local base = CFrame.new(position) * CFrame.Angles(0, math.rad(turn), 0)
	local function part(name, size, offset, color, material)
		return Kit.decor(Kit.block(parent, name, size, base * offset, color, material or PLANKS))
	end
	part("Casco", Vector3.new(4.6, 0.4, 10), CFrame.new(0, 0, 0), DARK_WOOD)
	for _, side in { -1, 1 } do
		part("Bordo", Vector3.new(0.4, 1.6, 10), CFrame.new(side * 2.4, 0.8, 0), TIMBER)
		-- Proa em ponta
		part("Proa", Vector3.new(0.4, 1.6, 3.8), CFrame.new(side * 1.2, 0.8, -6.4) * CFrame.Angles(0, -side * math.rad(40), 0), TIMBER)
		local oar = CFrame.new(side * 3.8, 1.7, 0.8) * CFrame.Angles(0, 0, -side * math.rad(14))
		part("Remo", Vector3.new(5, 0.25, 0.25), oar, ROPE, WOOD)
		part("Pa", Vector3.new(1.4, 0.15, 0.8), oar * CFrame.new(side * 3, 0, 0), ROPE, WOOD)
	end
	part("Popa", Vector3.new(5.2, 1.6, 0.4), CFrame.new(0, 0.8, 5), TIMBER)
	for _, z in { -2, 2.4 } do
		part("Banco", Vector3.new(4.6, 0.3, 1.1), CFrame.new(0, 1, z), ROPE)
	end
end

local function lake(parent)
	local deck, pier = Lakeside.Deck, Lakeside.Pier

	-- Estacas e lanternas do píer
	for index, x in { pier.minX + 18, pier.minX + 40, pier.minX + 62, pier.maxX - 1 } do
		for _, z in { pier.minZ, pier.maxZ } do
			column(parent, "Estaca", x, -16, z, 0.6, 19, TIMBER, WOOD)
			lantern(parent, x, 3.6, z, if index % 2 == 0 then 22 else nil)
		end
	end
	for _, spot in { { 305, 123 }, { 305, 140 }, { 290, 123 }, { 292, 203 }, { 316, 197 }, { 339, 203 }, { 273, 180 } } do
		column(parent, "Estaca", spot[1], -16, spot[2], 0.6, 18.5, TIMBER, WOOD)
		column(parent, "Corda", spot[1], 1.6, spot[2], 0.75, 0.5, ROPE, FABRIC)
	end
	for _, spot in { { 268, 126 }, { 270.8, 126 }, { 268, 129 }, { 303, 151 } } do
		column(parent, "Barril", spot[1], deck, spot[2], 1.2, 2.8, TIMBER, PLANKS)
	end
	box(parent, "Caixote", 299, 303, deck, deck + 2.6, 124, 128, TIMBER, PLANKS)
	box(parent, "Rede", 292, 297, deck, deck + 0.5, 147, 152, ROPE, FABRIC)

	for _, spot in Lakeside.Boats do
		boat(parent, Vector3.new(spot[1], Lakeside.BoatHeight, spot[2]), spot[3])
	end

	-- Casa de barcos: telhado, janelas, barco no cavalete e remos na parede
	local house = Lakeside.Boathouse
	local top = deck + 13
	local half = (house.maxZ - house.minZ + 3) / 2
	for _, side in { -1, 1 } do
		local cframe = CFrame.new((house.minX + house.maxX) / 2, top + 4, (house.minZ + house.maxZ) / 2 + side * half / 2)
			* CFrame.Angles(0, if side < 0 then 0 else math.pi, 0)
		Kit.decor(Kit.wedge(parent, "Telhado", Vector3.new(house.maxX - house.minX + 3, 8, half), cframe, Color3.fromRGB(55, 80, 100), SLATE))
	end
	local middle = (house.minX + house.maxX) / 2
	local plate = box(parent, "PlacaDaCasaDeBarcos", middle - 8, middle + 8, deck + 10.2, deck + 12.8, house.maxZ + 0.05, house.maxZ + 0.35, DARK_WOOD, PLANKS)
	Kit.sign(plate, Enum.NormalId.Back, "Casa de Barcos")
	for _, x in { middle - 9, middle + 9 } do
		window(parent, x - 1.5, x + 1.5, deck + 4, deck + 8, house.maxZ, house.maxZ + 0.15)
	end
	boat(parent, Vector3.new(house.minX + 4.5, deck + 2.8, (house.minZ + house.maxZ) / 2), 0)
	for i = 0, 3 do
		box(parent, "RemoGuardado", house.maxX - 1.9, house.maxX - 1.6, deck + 1, deck + 8, house.minZ + 5 + i * 2, house.minZ + 5.3 + i * 2, ROPE, WOOD)
	end
	lantern(parent, middle + 3, deck + 10.5, (house.minZ + house.maxZ) / 2, 26, GLOW)

	-- A placa "Ancoradouro do Lago" fica na saída da passagem secreta; esta fica
	-- na ponta do píer, para as duas não ficarem lado a lado na chegada
	local signX = 330
	sign(parent, "Placa", signX, signX + 0.4, 4, 7, 166, 178, Enum.NormalId.Left, "Lago Espelhado")
	column(parent, "Poste", signX + 0.2, 0, 172, 0.35, 4, TIMBER, WOOD)
end

local function plant(parent, x, y, z, size)
	ball(parent, "Planta", x, y, z, size, LEAVES[random:NextInteger(1, #LEAVES)], GRASS)
end

local function greenhouse(parent, house, creatures)
	local floor = Gardens.Floor
	local base, top = floor + 3, floor + 14
	local middle = (house.minX + house.maxX) / 2

	-- Armação de ferro verde por fora do vidro
	for x = house.minX, house.maxX, 10 do
		for _, z in { house.minZ - 0.15, house.maxZ - 0.15 } do
			if not (z < house.minZ and math.abs(x - middle) < 5) then
				box(parent, "Armacao", x - 0.2, x + 0.2, base, top, z, z + 0.3, FRAME, METAL)
			end
		end
	end
	for z = house.minZ, house.maxZ, 9.5 do
		for _, x in { house.minX - 0.15, house.maxX - 0.15 } do
			box(parent, "Armacao", x, x + 0.3, base, top, z - 0.2, z + 0.2, FRAME, METAL)
		end
	end
	for _, x in { middle - 5.3, middle + 5 } do
		box(parent, "Batente", x, x + 0.3, floor, floor + 11.4, house.minZ - 0.2, house.minZ + 0.1, FRAME, METAL)
	end
	box(parent, "Batente", middle - 5.3, middle + 5.3, floor + 11, floor + 11.4, house.minZ - 0.2, house.minZ + 0.1, FRAME, METAL)

	-- Telhado de vidro em duas águas (cumeeira norte-sul)
	local half = (house.maxX - house.minX) / 2
	local length = house.maxZ - house.minZ
	for _, side in { -1, 1 } do
		local cframe = CFrame.new(middle + side * half / 2, top + 3.5, (house.minZ + house.maxZ) / 2)
			* CFrame.Angles(0, -side * math.rad(90), 0)
		local pane = Kit.decor(Kit.wedge(parent, "TelhadoDeVidro", Vector3.new(length, 6, half), cframe, Color3.fromRGB(180, 232, 222), GLASS))
		pane.Transparency = 0.65
	end
	box(parent, "Cumeeira", middle - 0.3, middle + 0.3, top + 6.3, top + 6.8, house.minZ, house.maxZ, FRAME, METAL)

	-- Mudas nos canteiros e vasos pendurados
	for _, x in { house.minX + 4, house.maxX - 10 } do
		for _ = 1, 22 do
			local px, pz = x + random:NextNumber(0.8, 5.2), random:NextNumber(house.minZ + 9, house.maxZ - 7)
			plant(parent, px, floor + 2.4, pz, random:NextNumber(0.8, 2))
			if random:NextNumber() < 0.3 then
				ball(parent, "Broto", px, floor + 3.5, pz, 0.45, Color3.fromHSV(random:NextNumber(0.7, 1.0), 0.55, 1), NEON)
			end
		end
	end
	for z = house.minZ + 8, house.maxZ - 6, 8 do
		box(parent, "Corrente", middle - 0.05, middle + 0.05, floor + 11, top, z - 0.05, z + 0.05, IRON, METAL)
		column(parent, "Vaso", middle, floor + 10.6, z, 0.5, 0.6, Color3.fromRGB(150, 90, 65), SLATE)
		plant(parent, middle, floor + 11.3, z, 1)
	end
	if creatures then
		-- Bichinhos de estufa descansando sobre os canteiros
		for _, spot in { { house.minX + 7, house.minZ + 12 }, { house.maxX - 7, house.minZ + 20 }, { house.minX + 7, house.minZ + 27 } } do
			local color = Color3.fromHSV(random:NextNumber(), 0.45, 0.9)
			ball(parent, "Bichinho", spot[1], floor + 4, spot[2], 2, color, FABRIC)
			for _, side in { -0.4, 0.4 } do
				ball(parent, "OlhoDoBichinho", spot[1] + side, floor + 4.3, spot[2] - 0.95, 0.35, IRON, Enum.Material.SmoothPlastic)
				ball(parent, "Orelha", spot[1] + side * 1.6, floor + 5, spot[2], 0.7, color, FABRIC)
			end
		end
	end
	lantern(parent, middle, floor + 9, (house.minZ + house.maxZ) / 2, 30, GLOW)
end

local function gardens(parent)
	for index, house in Gardens.Greenhouses do
		greenhouse(parent, house, index == 2)
	end

	for index, plot in Gardens.Plots do
		for x = plot[1] + 2, plot[2] - 2, 3 do
			for z = plot[3] + 1.5, plot[4] - 1.5, 3 do
				if index == 1 then
					ball(parent, "Abobora", x, 2.2, z, random:NextNumber(1.4, 2.4), PUMPKIN, Enum.Material.SmoothPlastic)
				elseif index == 2 then
					plant(parent, x, 1.9, z, random:NextNumber(1.2, 2))
				else
					column(parent, "Haste", x, 1.4, z, 0.15, 1.4, LEAVES[2], GRASS)
					ball(parent, "ErvaLuminosa", x, 3.1, z, 0.7, Color3.fromRGB(120, 240, 190), NEON)
				end
			end
		end
	end

	-- Espantalho e cerca baixa
	column(parent, "Estaca", -186, 0, 246, 0.25, 6, TIMBER, WOOD)
	box(parent, "Bracos", -186.2, -185.8, 4.2, 4.6, 243.6, 248.4, TIMBER, WOOD)
	ball(parent, "CabecaDoEspantalho", -186, 6.7, 246, 1.8, ROPE, FABRIC)
	column(parent, "Chapeu", -186, 7.4, 246, 1.5, 0.25, Props.PURPLE, FABRIC)
	column(parent, "Chapeu", -186, 7.6, 246, 0.8, 1.4, Props.PURPLE, FABRIC)
	for z = 224, 266, 6 do
		column(parent, "Mourao", -183.5, 0, z, 0.3, 2.8, TIMBER, WOOD)
	end
	box(parent, "Travessa", -183.65, -183.35, 1.9, 2.2, 224, 266, TIMBER, PLANKS)

	sign(parent, "Placa", -196.4, -196, 4, 7, 196, 210, Enum.NormalId.Right, "Estufas")
	column(parent, "Poste", -196.2, 0, 203, 0.35, 4, TIMBER, WOOD)
end

function WatersDecor.apply(parent)
	random = Random.new(67)
	lake(parent)
	gardens(parent)
end

return WatersDecor
