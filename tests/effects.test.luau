--// Testes das medidas dos efeitos. Rodar: bash tests/run.sh
local Effects = require("../src/shared/Effects")

local function alive(fire)
	local total = 0
	for _, part in { fire.flames, fire.smoke, fire.embers } do
		total += part.rate * part.lifetime[2]
	end
	return total
end

local small, wide, huge = Effects.fire(2), Effects.fire(6), Effects.fire(40)
assert(wide.flames.rate > small.flames.rate, "fogo mais largo precisa de mais labaredas")
assert(huge.flames.rate == Effects.fire(30).flames.rate, "fogo enorme tem teto de partículas")
for _, fire in { small, wide, huge } do
	assert(alive(fire) <= 80, "partículas demais numa lareira: " .. alive(fire))
	assert(fire.flames.lifetime[2] <= 1, "labareda sobe demais e atravessa a lareira")
	assert(fire.light.range >= 10 and fire.light.range <= 32, "alcance da luz")
end

assert(Effects.rate(20, true) == 10 and Effects.rate(20, false) == 20, "no celular, metade")

local low, high = math.huge, -math.huge
for i = 0, 400 do
	local value = Effects.flicker(i * 0.07, 3)
	low, high = math.min(low, value), math.max(high, value)
end
assert(low >= 0.7 and high <= 1.3, "a luz apaga ou estoura")
assert(high - low >= 0.15, "a luz quase não tremula")
assert(Effects.flicker(1.3, 1) ~= Effects.flicker(1.3, 2), "todas as luzes tremulam juntas")

local points = {}
for i = 1, 40 do
	points[i] = { x = i * 2, y = 0, z = 0 }
end
local near = Effects.nearest(points, 0, 0, 0)
assert(#near == 16, "no máximo 16 velas com partículas: " .. #near)
assert(near[1] == 1 and near[16] == 16, "as velas mais próximas vêm primeiro")
assert(#Effects.nearest(points, 500, 0, 0) == 0, "vela longe não ganha partículas")

for _, id in Effects.Sounds do
	assert(type(id) == "string", "áudio é um texto, vazio enquanto não escolhido")
end

print("effects: OK")
