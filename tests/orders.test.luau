--// A Ordem de cada aprendiz acompanha a cor das vestes
local Orders = require("../src/shared/Orders")

assert(#Orders.List == 4, "são quatro Ordens")
for index, name in { "Sol", "Maré", "Bosque", "Brasa" } do
	local order = Orders.List[index]
	assert(order.name == name, "ordem " .. index .. " deveria ser " .. name)
	assert(string.find(order.tower, name, 1, true), "a torre leva o nome da Ordem")
end

-- mesmo cálculo usado nas vestes: UserId % 4 + 1
assert(Orders.index(8) == 1 and Orders.index(9) == 2 and Orders.index(10) == 3 and Orders.index(11) == 4)
assert(Orders.index(-1) == 4, "jogadores de teste do Studio têm UserId negativo")
assert(Orders.of(9).name == "Maré")

print("orders: OK")
