--// Testes do relógio, dos dias e das condições do tempo. Rodar: bash tests/run.sh
local Weather = require("../src/shared/Weather")

local function close(a, b)
	return math.abs(a - b) < 0.02
end

-- Relógio: a partida começa às 7h do dia 1
local first = Weather.time(0)
assert(first.day == 1 and close(first.clock, 7) and first.moment == "Dia", "começo da partida")
assert(close(Weather.time(720).clock, 17) and Weather.time(721).moment == "Entardecer", "fim do dia")
assert(close(Weather.time(900).clock, 19) and Weather.time(901).moment == "Noite", "começo da noite")
assert(close(Weather.time(1320).clock, 5.5) and Weather.time(1320).day == 2 and Weather.time(1320).moment == "Amanhecer", "virada do dia")
assert(close(Weather.time(1440).clock, 7) and Weather.time(1440).day == 2, "um dia dura 1440 s")
for s = 0, 3000, 7 do
	local clock = Weather.time(s).clock
	assert(clock >= 0 and clock < 24, "relógio fora de 0 a 24")
end

assert(Weather.night(12) == 0 and Weather.night(0) == 1 and Weather.night(23) == 1, "dia claro e noite fechada")
assert(Weather.night(18) > 0 and Weather.night(18) < 1, "o entardecer é gradual")

-- Sequência dos dias
local rainy = { pancadas = true, chuva = true, tempestade = true }
local seen = {}
for seed = 1, 40 do
	local days = Weather.schedule(seed, 200)
	local dry = 0
	for i, kind in days do
		seen[kind] = (seen[kind] or 0) + 1
		dry = if rainy[kind] then 0 else dry + 1
		assert(dry <= 3, "mais de três dias sem chuva, semente " .. seed)
		assert(not (i > 2 and days[i - 1] == kind and days[i - 2] == kind), "três dias iguais, semente " .. seed)
		assert(not (i > 1 and kind == "tempestade" and days[i - 1] == kind), "duas tempestades seguidas")
	end
end
for _, kind in { "sol", "limpo", "nublado", "pancadas", "chuva", "tempestade" } do
	assert((seen[kind] or 0) > 200, "tipo raro demais: " .. kind)
	assert(Weather.Types[kind].label, "sem nome: " .. kind)
end
assert(seen.tempestade < seen.limpo, "tempestade deveria ser a mais rara")
assert(table.concat(Weather.schedule(7, 30), ",") == table.concat(Weather.schedule(7, 30), ","), "mesma semente, mesmos dias")
assert(table.concat(Weather.schedule(7, 30), ",") ~= table.concat(Weather.schedule(8, 30), ","), "sementes diferentes, dias diferentes")
assert(Weather.dayType(7, 12) == Weather.schedule(7, 12)[12], "tipo de um dia")

-- Condições de cada tipo ao longo do dia
local function range(kind, field)
	local low, high = math.huge, -math.huge
	for s = 0, 1439, 5 do
		local value = Weather.conditions(kind, s)[field]
		low, high = math.min(low, value), math.max(high, value)
	end
	return low, high
end
for _, kind in { "sol", "limpo", "nublado" } do
	local _, high = range(kind, "rain")
	assert(high == 0, "chove em dia seco: " .. kind)
end
local low, high = range("pancadas", "rain")
assert(low == 0 and high >= 0.4, "pancadas alternam sol e chuva")
low = range("chuva", "rain")
assert(low >= 0.4, "chuva o dia todo")
assert(Weather.conditions("tempestade", 100).lightning and not Weather.conditions("chuva", 100).lightning, "só tempestade tem relâmpago")
assert(Weather.conditions("sol", 100).sun > Weather.conditions("nublado", 100).sun, "sol forte")

-- Sem saltos, inclusive na virada do dia
for seed = 1, 6 do
	local last = Weather.state(seed, 0)
	for s = 1, 1440 * 4 do
		local now = Weather.state(seed, s)
		assert(math.abs(now.rain - last.rain) < 0.08 and math.abs(now.cloud - last.cloud) < 0.08, "salto no tempo em " .. s)
		last = now
	end
end

for i = 0, 20 do
	local wait = Weather.strikeDelay(i / 20)
	assert(wait >= 8 and wait <= 20, "intervalo dos relâmpagos")
end

print("weather: OK")
