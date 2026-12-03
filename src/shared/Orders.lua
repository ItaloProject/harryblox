--// As quatro Ordens da Academia. Sem tipos do Roblox, para poder ser testado
--// fora do Studio. A ordem da lista é a mesma das cores das vestes
--// (Config.Outfit.TrimColors).
local Orders = {}

Orders.List = {
	{ name = "Sol", tower = "Torre do Sol" },
	{ name = "Maré", tower = "Torre da Maré" },
	{ name = "Bosque", tower = "Torre do Bosque" },
	{ name = "Brasa", tower = "Torre da Brasa" },
}

-- Cada aprendiz fica sempre na mesma Ordem
function Orders.index(userId)
	return userId % #Orders.List + 1
end

function Orders.of(userId)
	return Orders.List[Orders.index(userId)]
end

return Orders
