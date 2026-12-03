--// Mapa do Aprendiz: andares, destinos e lugares secretos. Luau puro
local MapData = {}

MapData.Floors = {
	{ id = "subsolo", label = "Subsolo", feet = -21.4 },
	{ id = "terreo", label = "Térreo", feet = 0.6 },
	{ id = "primeiro", label = "1º andar", feet = 22.6 },
	{ id = "segundo", label = "2º andar", feet = 44.6 },
	{ id = "mundo", label = "Mundo", feet = 0.6 },
}

MapData.Castle = { minX = -182, maxX = 182, minZ = -282, maxZ = 152 }

local function box(minX, maxX, minY, maxY, minZ, maxZ)
	return { minX = minX, maxX = maxX, minY = minY, maxY = maxY, minZ = minZ, maxZ = maxZ }
end

-- A ordem importa: a gruta fica no meio do túnel. cover = parede que o mapa
-- desenha no vão enquanto o segredo não foi achado
MapData.Secrets = {
	{ id = "gruta", name = "Gruta dos Cristais", boxes = { box(-30, 20, -23, -9, 150, 202) } },
	{
		id = "tunel",
		name = "Túnel da Doceria",
		boxes = { box(-9, 57, -23, -9, -74, 150), box(-9, 9, -23, -9, 202, 465), box(-9, 66, -23, -9, 465, 482), box(50, 66, -23, -9, 482, 508) },
		cover = box(43, 53, -22, -10, -76, -74),
	},
	{ id = "lago", name = "Passagem do Lago", boxes = { box(139, 236, -23, -3, -199, 164) }, cover = box(138, 140, -22, -10, -196, -182) },
}

local function place(id, name, floor, x, y, z, secret)
	return { id = id, name = name, floor = floor, x = x, y = y, z = z, secret = secret }
end

-- y = altura do chão onde se fica de pé
MapData.Places = {
	place("patio", "Pátio de entrada", "terreo", 0, 0.6, 78),
	place("portao", "Portão do castelo", "terreo", 0, 0.6, 104),
	place("escadaria", "Grande Escadaria", "terreo", 0, 0.6, -48),
	place("salao", "Salão Principal", "terreo", 0, 0.6, -145),
	place("biblioteca", "Biblioteca", "terreo", -82, 0.6, -72),
	place("feiticos", "Sala de Feitiços", "terreo", 84, 0.6, -107),
	place("runas", "Sala de Runas", "terreo", 88, 0.6, -63),
	place("claustro", "Claustro", "terreo", -64, 0.6, -180),
	place("cozinhas", "Cozinhas", "terreo", 65, 0.6, -180),
	place("professores", "Sala dos Professores", "terreo", -104, 0.6, -22),
	place("enfermaria", "Enfermaria", "terreo", -102, 0.6, 32),
	place("duelos", "Salão de Duelos", "terreo", 104, 0.6, 16),
	place("astronomia", "Sala de Astronomia", "terreo", -30, 2.6, -260),
	place("torreSol", "Torre do Sol", "terreo", -150, 0.6, -256),
	place("torreMare", "Torre da Maré", "terreo", 150, 0.6, -256),
	place("torreBosque", "Torre do Bosque", "terreo", -150, 0.6, 86),
	place("torreBrasa", "Torre da Brasa", "terreo", 150, 0.6, 86),
	place("vestibulo", "Vestíbulo do Subsolo", "subsolo", 48, -21.4, -95),
	place("pocoes", "Laboratório de Poções", "subsolo", 91, -21.4, -70),
	place("adega", "Adega", "subsolo", 116, -21.4, -176),
	place("historia", "História da Magia", "primeiro", 84, 22.6, -107),
	place("fundadores", "Galeria dos Fundadores", "primeiro", 80, 22.6, -176),
	place("quartos", "Quartos dos Professores", "primeiro", -136, 22.6, 12),
	place("direcao", "Gabinete da Direção", "segundo", -90, 44.6, -107),
	place("trofeus", "Sala dos Troféus", "segundo", -90, 44.6, -63),
	place("encantamentos", "Sala de Encantamentos", "segundo", 88, 44.6, -85),
	place("vila", "Vila do Candeeiro", "mundo", 12, 0.3, 470),
	place("doceria", "Doces do Candeeiro", "mundo", 34, 0.6, 509),
	place("estalagem", "Estalagem do Candeeiro", "mundo", 0, 0.6, 562),
	place("lago_pier", "Píer do Lago Espelhado", "mundo", 320, 1, 160),
	place("estufas", "Estufas", "mundo", -288, 0.6, 249),
	place("ruinas", "Ruínas do Bosque", "mundo", -412, 0, 84),
	place("caverna", "Caverna dos Picos", "mundo", 0, 36, -812),
	place("gruta", "Gruta dos Cristais", "subsolo", 0, -21.4, 176, "gruta"),
	place("tunel", "Túnel da Doceria", "subsolo", 0, -21.4, 60, "tunel"),
	place("lago", "Passagem do Lago", "subsolo", 201, -21.4, 0, "lago"),
}

local function insideCastle(x, z)
	local c = MapData.Castle
	return x >= c.minX and x <= c.maxX and z >= c.minZ and z <= c.maxZ
end

-- Aba do mapa para quem está com os pés em (x, y, z)
function MapData.floorOf(x, y, z)
	if y < -3 then
		return "subsolo"
	elseif not insideCastle(x, z) then
		return "mundo"
	elseif y < 12 then
		return "terreo"
	elseif y < 33 then
		return "primeiro"
	end
	return "segundo"
end

function MapData.secretAt(x, y, z)
	for _, secret in MapData.Secrets do
		for _, b in secret.boxes do
			if x > b.minX and x < b.maxX and y > b.minY and y < b.maxY and z > b.minZ and z < b.maxZ then
				return secret.id
			end
		end
	end
	return nil
end

function MapData.secret(id)
	for _, secret in MapData.Secrets do
		if secret.id == id then
			return secret
		end
	end
	return nil
end

-- found = { [id do segredo] = true }
function MapData.visiblePlaces(found)
	local list = {}
	for _, item in MapData.Places do
		if not item.secret or found[item.secret] then
			table.insert(list, item)
		end
	end
	return list
end

-- Conjunto de segredos a partir do que veio do salvamento
function MapData.clean(saved)
	local found = {}
	if type(saved) == "table" then
		for _, id in saved do
			if type(id) == "string" and MapData.secret(id) then
				found[id] = true
			end
		end
	end
	return found
end

function MapData.list(found)
	local list = {}
	for id in found do
		table.insert(list, id)
	end
	table.sort(list)
	return list
end

return MapData
