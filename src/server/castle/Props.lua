--// Enfeites usados em várias partes do castelo
local CollectionService = game:GetService("CollectionService")
local Kit = require(script.Parent.Parent:WaitForChild("BuildKit"))
local Geometry = require(script.Parent:WaitForChild("Geometry"))
local Trim = require(script.Parent.Parent:WaitForChild("Trim"))

local Props = {}

Props.DARK_WOOD = Color3.fromRGB(70, 45, 30)
Props.GLOW = Color3.fromRGB(255, 205, 110) -- chama de vela e lareira: quente de propósito
Props.LAMP = Color3.fromRGB(233, 230, 222) -- luz de corredor e sala: neutra, sem o laranja
Props.WINDOW = Color3.fromRGB(165, 124, 76) -- mais escuro que a chama, para não ofuscar
Props.FRAME = Color3.fromRGB(214, 204, 186) -- pedra clara das molduras
Props.LEAD = Color3.fromRGB(72, 54, 42)
Props.PURPLE = Color3.fromRGB(95, 45, 130)
Props.CANDLE = Color3.fromRGB(240, 235, 215)
Props.GOLD = Color3.fromRGB(200, 165, 80)
Props.ROOF = Color3.fromRGB(55, 50, 100)

Props.BOOK_COLORS = {
	Color3.fromRGB(150, 40, 40),
	Color3.fromRGB(40, 90, 60),
	Color3.fromRGB(45, 60, 130),
	Color3.fromRGB(170, 130, 60),
	Color3.fromRGB(100, 50, 110),
}

-- Caixa que não atrapalha o caminho nem os feitiços
function Props.box(parent, name, minX, maxX, minY, maxY, minZ, maxZ, color, material)
	return Kit.decor(Kit.box(parent, name, minX, maxX, minY, maxY, minZ, maxZ, color, material))
end

-- Forração de piso que deixa livres os vãos das escadas que descem
function Props.floor(parent, name, rect, holes, color, material)
	for _, b in Geometry.floor(rect, holes) do
		Props.box(parent, name, b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, color, material)
	end
end

-- Janela acesa com moldura; wooden = moldura de madeira (vila)
function Props.window(parent, minX, maxX, minY, maxY, minZ, maxZ, wooden)
	local glass = { minX = minX, maxX = maxX, minY = minY, maxY = maxY, minZ = minZ, maxZ = maxZ }
	local color = if wooden then Props.DARK_WOOD else Props.FRAME
	local material = if wooden then Enum.Material.WoodPlanks else Enum.Material.Limestone
	for _, part in Trim.window(glass) do
		local b = part.box
		local lead = part.name == "Pinazio" -- grade escura, como chumbo de vitral
		local tint = if lead then Props.LEAD else color
		local look = if lead then Enum.Material.Metal else material
		Props.box(parent, part.name, b.minX, b.maxX, b.minY, b.maxY, b.minZ, b.maxZ, tint, look).CastShadow = false
	end
	return Props.box(parent, "Janela", minX, maxX, minY, maxY, minZ, maxZ, Props.WINDOW, Enum.Material.Neon)
end

-- Placa com letreiro; face = lado em que o texto aparece
function Props.sign(parent, name, minX, maxX, minY, maxY, minZ, maxZ, face, text)
	local panel = Props.box(parent, name, minX, maxX, minY, maxY, minZ, maxZ, Props.DARK_WOOD, Enum.Material.WoodPlanks)
	Kit.sign(panel, face, text)
	return panel
end

function Props.candle(parent, base, flameSize)
	Kit.decor(Kit.column(parent, "Vela", base, 0.25, 1.4, Props.CANDLE))
	local size = flameSize or 0.45
	local flame = Kit.decor(Kit.ellipsoid(parent, "Chama", base + Vector3.new(0, 1.75, 0), Vector3.new(size * 0.7, size * 1.5, size * 0.7), Props.GLOW, Enum.Material.Neon))
	CollectionService:AddTag(flame, "ChamaDeVela")
	return flame
end

function Props.chandelier(parent, center, radius, candles, chain)
	Kit.decor(Kit.column(parent, "Corrente", center, 0.2, chain or 14, Props.DARK_WOOD, Enum.Material.Metal))
	Kit.decor(Kit.column(parent, "Aro", center, radius, 0.5, Props.DARK_WOOD, Enum.Material.Metal))
	for i = 1, candles do
		local angle = i / candles * math.pi * 2
		Props.candle(parent, center + Vector3.new(math.cos(angle) * radius, 0.5, math.sin(angle) * radius), 0.5)
	end
	Kit.lamp(parent, center + Vector3.new(0, 2, 0), Props.GLOW, 60, 1.5)
end

-- Moldura e tela de um quadro; devolve a função que desenha as camadas
local function frame(parent, axis, wall, side, along, y, canvasColor)
	local function slab(name, depth, halfWidth, halfHeight, color, material, drop, shift)
		local far = wall + side * depth
		local low, high = math.min(wall, far), math.max(wall, far)
		local middle = y - (drop or 0)
		local center = along + (shift or 0)
		if axis == "z" then
			Props.box(parent, name, low, high, middle - halfHeight, middle + halfHeight, center - halfWidth, center + halfWidth, color, material)
		else
			Props.box(parent, name, center - halfWidth, center + halfWidth, middle - halfHeight, middle + halfHeight, low, high, color, material)
		end
	end
	slab("Moldura", 0.25, 2.8, 3.4, Props.GOLD, Enum.Material.Metal)
	slab("Tela", 0.35, 2.3, 2.9, canvasColor, Enum.Material.Fabric)
	return slab
end

-- Retrato: busto do retratado sobre fundo de cor aleatória
local function portrait(parent, random, axis, wall, side, along, y)
	local slab = frame(parent, axis, wall, side, along, y, Color3.fromHSV(random:NextNumber(), 0.45, 0.35))
	slab("Retrato", 0.42, 0.8, 1, Color3.fromHSV(0.08, 0.35, 0.75), Enum.Material.Fabric)
	slab("Retrato", 0.4, 1.4, 0.7, Color3.fromHSV(random:NextNumber(), 0.3, 0.25), Enum.Material.Fabric, 1.7)
end

-- Paisagem: céu, sol, montanhas e terra
local function landscape(parent, random, axis, wall, side, along, y)
	local slab = frame(parent, axis, wall, side, along, y, Color3.fromHSV(0.55, 0.35, 0.9))
	slab("Sol", 0.45, 0.45, 0.45, Color3.fromRGB(245, 220, 130), Enum.Material.Neon, -1.9, 1.4)
	for _, layer in Trim.mountain() do
		local rock = if layer.peak == 1 then Color3.fromRGB(90, 100, 130) else Color3.fromRGB(115, 122, 150)
		local tint = if layer.snow then Color3.fromRGB(232, 238, 245) else rock
		slab("Montanha", 0.4 + layer.peak * 0.02, layer.halfWidth, layer.halfHeight, tint, Enum.Material.Fabric, layer.drop, layer.along)
	end
	slab("Terra", 0.4, 2.3, 1.1, Color3.fromRGB(80, 120, 70), Enum.Material.Fabric, 1.8)
end

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

-- Brasão: losango sobre o esmalte de uma das Ordens
local function crest(parent, random, axis, wall, side, along, y)
	local look = Trim.CRESTS[random:NextInteger(1, #Trim.CRESTS)]
	local slab = frame(parent, axis, wall, side, along, y, rgb(look.field))
	for _, strip in Trim.diamond() do
		slab("Brasao", 0.45, strip.halfWidth, strip.halfHeight, rgb(look.emblem), Enum.Material.Metal, strip.drop)
	end
	slab("Brasao", 0.5, 0.25, 0.25, Color3.fromRGB(245, 235, 200), Enum.Material.Neon, 0)
end

-- Cena: noite estrelada com lua e silhueta do castelo
local function scene(parent, random, axis, wall, side, along, y)
	local slab = frame(parent, axis, wall, side, along, y, Color3.fromRGB(28, 36, 66))
	slab("Lua", 0.45, 0.55, 0.55, Color3.fromRGB(235, 238, 210), Enum.Material.Neon, Trim.MOON.drop, Trim.MOON.along)
	local function chance()
		return random:NextNumber()
	end
	for _, star in Trim.stars(chance, 5) do
		slab("Estrela", 0.42, 0.12, 0.12, Color3.fromRGB(240, 244, 255), Enum.Material.Neon, star.drop, star.along)
	end
	slab("Castelo", 0.42, 1.6, 1, Color3.fromRGB(40, 42, 58), Enum.Material.Fabric, 1.9)
	slab("Torre", 0.44, 0.4, 1.3, Color3.fromRGB(40, 42, 58), Enum.Material.Fabric, 1.6)
end

local KINDS = { portrait, landscape, crest, scene }

-- Quadro numa parede que corre no sentido norte-sul; side = para que lado ele olha
function Props.painting(parent, random, wallX, side, z, y)
	KINDS[random:NextInteger(1, #KINDS)](parent, random, "z", wallX, side, z, y)
end

-- O mesmo numa parede que corre no sentido leste-oeste
function Props.paintingAcross(parent, random, wallZ, side, x, y)
	KINDS[random:NextInteger(1, #KINDS)](parent, random, "x", wallZ, side, x, y)
end

-- Armadura de enfeite num pedestal
function Props.armor(parent, x, z, floor)
	local steel = Color3.fromRGB(150, 155, 165)
	Props.box(parent, "Pedestal", x - 1.2, x + 1.2, floor, floor + 0.8, z - 1.2, z + 1.2, Color3.fromRGB(165, 158, 150), Enum.Material.Marble)
	Props.box(parent, "Pernas", x - 0.6, x + 0.6, floor + 0.8, floor + 3, z - 0.5, z + 0.5, steel, Enum.Material.Metal)
	Props.box(parent, "Peitoral", x - 0.9, x + 0.9, floor + 3, floor + 5.2, z - 0.7, z + 0.7, steel, Enum.Material.Metal)
	Kit.decor(Kit.ball(parent, "Elmo", Vector3.new(x, floor + 5.9, z), 1.4, steel, Enum.Material.Metal))
	Kit.decor(Kit.column(parent, "Lanca", Vector3.new(x + 1.1, floor + 0.8, z), 0.12, 7.5, Props.DARK_WOOD, Enum.Material.Wood))
end

-- Cumeeira, beirais e tábuas inclinadas nas pontas de um telhado de duas águas.
-- axis = direção da cumeeira ("x" ou "z"); along/cross = limites nessa direção e na outra
function Props.roofTrim(parent, axis, alongMin, alongMax, crossMin, crossMax, baseY, height, color, material)
	local function point(along, y, cross)
		return if axis == "x" then Vector3.new(along, y, cross) else Vector3.new(cross, y, along)
	end
	local function beam(from, to, thickness, depth)
		local size = Vector3.new(thickness, depth, (to - from).Magnitude + 0.3)
		Kit.decor(Kit.block(parent, "Remate", size, CFrame.lookAt((from + to) / 2, to), color, material))
	end
	local middle = (crossMin + crossMax) / 2
	beam(point(alongMin - 0.3, baseY + height + 0.1, middle), point(alongMax + 0.3, baseY + height + 0.1, middle), 0.9, 0.7)
	for _, cross in { crossMin, crossMax } do
		beam(point(alongMin - 0.3, baseY, cross), point(alongMax + 0.3, baseY, cross), 0.7, 0.6)
		for _, along in { alongMin - 0.15, alongMax + 0.15 } do
			beam(point(along, baseY, cross), point(along, baseY + height + 0.1, middle), 0.55, 0.7)
		end
	end
end

-- Saco de mantimentos amarrado, apoiado em base
function Props.sack(parent, x, floor, z, size, color)
	Kit.decor(Kit.ellipsoid(parent, "Saco", Vector3.new(x, floor + size * 0.4, z), Vector3.new(size, size * 0.85, size * 0.9), color, Enum.Material.Fabric))
	Kit.decor(Kit.column(parent, "Nó", Vector3.new(x, floor + size * 0.76, z), size * 0.14, size * 0.14, Props.DARK_WOOD, Enum.Material.Fabric))
	Kit.decor(Kit.ellipsoid(parent, "Boca", Vector3.new(x, floor + size * 0.99, z), Vector3.new(size * 0.4, size * 0.22, size * 0.4), color, Enum.Material.Fabric))
end

-- Telhado de duas águas com a cumeeira no sentido leste-oeste
function Props.roof(parent, minX, maxX, minZ, maxZ, baseY, height)
	local half = (maxZ - minZ) / 2
	for _, side in { -1, 1 } do
		local size = Vector3.new(maxX - minX, height, half)
		local cframe = CFrame.new((minX + maxX) / 2, baseY + height / 2, (minZ + maxZ) / 2 + side * half / 2)
			* CFrame.Angles(0, if side < 0 then 0 else math.pi, 0)
		Kit.wedge(parent, "Telhado", size, cframe, Props.ROOF, Enum.Material.Slate)
	end
	Props.roofTrim(parent, "x", minX, maxX, minZ, maxZ, baseY, height, Props.FRAME, Enum.Material.Limestone)
end

-- Quadro-negro numa parede que corre no sentido norte-sul; side = para que lado ele olha
function Props.board(parent, wallX, side, floor, z, text)
	local function span(from, to)
		local a, b = wallX + side * from, wallX + side * to
		return math.min(a, b), math.max(a, b)
	end
	local near, far = span(0, 0.4)
	Props.box(parent, "MolduraQuadro", near, far, floor + 5, floor + 15, z - 11, z + 11, Props.DARK_WOOD, Enum.Material.WoodPlanks).CastShadow = false
	near, far = span(0.4, 0.7)
	local face = if side > 0 then Enum.NormalId.Right else Enum.NormalId.Left
	Props.sign(parent, "QuadroNegro", near, far, floor + 6, floor + 14, z - 10, z + 10, face, text).Color = Color3.fromRGB(35, 55, 50)
end

-- Cadeira de madeira simples: assento, encosto e quatro pés. É enfeite
-- (não bloqueia o caminho nem os feitiços). facing = lado para onde olha.
function Props.chair(parent, x, y, z, facing, color)
	local wood = color or Props.DARK_WOOD
	local seat = y + 1.6
	local function bx(minX, maxX, minY, maxY, minZ, maxZ)
		return Props.box(parent, "Cadeira", minX, maxX, minY, maxY, minZ, maxZ, wood, Enum.Material.WoodPlanks)
	end
	bx(x - 1.1, x + 1.1, seat - 0.2, seat + 0.2, z - 1.1, z + 1.1)
	if facing == "px" then
		bx(x - 1.3, x - 0.9, seat + 0.2, seat + 2.6, z - 1.1, z + 1.1)
	elseif facing == "nx" then
		bx(x + 0.9, x + 1.3, seat + 0.2, seat + 2.6, z - 1.1, z + 1.1)
	elseif facing == "pz" then
		bx(x - 1.1, x + 1.1, seat + 0.2, seat + 2.6, z - 1.3, z - 0.9)
	else
		bx(x - 1.1, x + 1.1, seat + 0.2, seat + 2.6, z + 0.9, z + 1.3)
	end
	for _, dx in { -0.9, 0.9 } do
		for _, dz in { -0.9, 0.9 } do
			bx(x + dx - 0.15, x + dx + 0.15, y, seat - 0.2, z + dz - 0.15, z + dz + 0.15)
		end
	end
end

return Props
