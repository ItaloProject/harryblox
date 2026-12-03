--// Relógio, dias e condições do tempo. Luau puro: tudo sai de uma semente e dos
--// segundos desde o começo da partida, então todos os jogadores calculam igual
local Weather = {}

local DAWN, DAY, DUSK, NIGHT = 120, 720, 180, 420 -- segundos de cada momento
Weather.DayLength = DAWN + DAY + DUSK + NIGHT
local START = DAWN -- a partida começa às 7h
local BLEND = 60 -- na virada, o tempo de ontem vira o de hoje neste prazo

-- A ordem importa para o sorteio
local ORDER = { "sol", "limpo", "nublado", "pancadas", "chuva", "tempestade" }
Weather.Types = {
	sol = { label = "Sol forte", chance = 20 },
	limpo = { label = "Céu limpo", chance = 25 },
	nublado = { label = "Nublado", chance = 20 },
	pancadas = { label = "Pancadas de chuva", chance = 18, rainy = true },
	chuva = { label = "Chuva o dia todo", chance = 12, rainy = true },
	tempestade = { label = "Tempestade", chance = 5, rainy = true },
}

local function positionInDay(seconds)
	local total = seconds + START
	return total % Weather.DayLength, math.floor(total / Weather.DayLength) + 1
end

-- { day, clock (0 a 24), moment }
function Weather.time(seconds)
	local p, day = positionInDay(seconds)
	local clock, moment
	if p < DAWN then
		clock, moment = 5.5 + p / DAWN * 1.5, "Amanhecer"
	elseif p < DAWN + DAY then
		clock, moment = 7 + (p - DAWN) / DAY * 10, "Dia"
	elseif p < DAWN + DAY + DUSK then
		clock, moment = 17 + (p - DAWN - DAY) / DUSK * 2, "Entardecer"
	else
		clock, moment = (19 + (p - DAWN - DAY - DUSK) / NIGHT * 10.5) % 24, "Noite"
	end
	return { day = day, clock = clock, moment = moment }
end

-- 0 = dia claro, 1 = noite fechada
function Weather.night(clock)
	if clock >= 7 and clock <= 17 then
		return 0
	elseif clock > 17 and clock < 19.5 then
		return (clock - 17) / 2.5
	elseif clock > 5 and clock < 7 then
		return (7 - clock) / 2
	end
	return 1
end

local cache = {} -- [seed] = lista de dias já sorteados e estado do sorteio

local function extend(seed, count)
	local entry = cache[seed]
	if not entry then
		entry = { days = {}, state = (seed * 7919 + 17) % 2147483647, dry = 0 }
		for _ = 1, 5 do
			entry.state = (entry.state * 48271) % 2147483647
		end
		cache[seed] = entry
	end
	local days = entry.days
	while #days < count do
		local last, before = days[#days], days[#days - 1]
		local allowed, total = {}, 0
		for _, kind in ORDER do
			local info = Weather.Types[kind]
			local blocked = (entry.dry >= 3 and not info.rainy)
				or (kind == last and kind == before)
				or (kind == "tempestade" and last == "tempestade")
			if not blocked then
				table.insert(allowed, kind)
				total += info.chance
			end
		end
		entry.state = (entry.state * 48271) % 2147483647
		local roll = entry.state / 2147483647 * total
		local chosen = allowed[#allowed]
		for _, kind in allowed do
			roll -= Weather.Types[kind].chance
			if roll <= 0 then
				chosen = kind
				break
			end
		end
		entry.dry = if Weather.Types[chosen].rainy then 0 else entry.dry + 1
		table.insert(days, chosen)
	end
	return days
end

function Weather.schedule(seed, count)
	local days = extend(seed, count)
	return table.move(days, 1, count, 1, {})
end

function Weather.dayType(seed, day)
	return extend(seed, day)[day]
end

local function conditions(cloud, rain, fog, sun, wind, lightning)
	return { cloud = cloud, rain = rain, fog = fog, sun = sun, wind = wind, lightning = lightning or false }
end

-- Condições de um tipo de dia "p" segundos depois do amanhecer. Valores de 0 a 1
-- (sun é um multiplicador do brilho)
function Weather.conditions(kind, p)
	if kind == "sol" then
		return conditions(0.12, 0, 0, 1.2, 0.15)
	elseif kind == "limpo" then
		return conditions(0.4, 0, 0, 1, 0.25)
	elseif kind == "nublado" then
		return conditions(0.85, 0, 0.15, 0.72, 0.35)
	elseif kind == "pancadas" then
		-- a cada 6 minutos, 3 de sol e 3 de chuva, entrando e saindo em 30 s
		local pos = p % 360
		local amount = math.clamp((pos - 180) / 30, 0, 1) * math.clamp((360 - pos) / 30, 0, 1)
		return conditions(0.45 + 0.45 * amount, 0.65 * amount, 0.05 + 0.15 * amount, 1 - 0.3 * amount, 0.25 + 0.3 * amount)
	elseif kind == "chuva" then
		return conditions(0.95, 0.6, 0.35, 0.6, 0.45)
	end
	return conditions(1, 1, 0.3, 0.45, 1, true)
end

-- Tudo sobre o instante "seconds" da partida
function Weather.state(seed, seconds)
	local p, day = positionInDay(seconds)
	local kind = Weather.dayType(seed, day)
	local now = Weather.conditions(kind, p)
	if p < BLEND and day > 1 then
		local before = Weather.conditions(Weather.dayType(seed, day - 1), Weather.DayLength)
		local t = p / BLEND
		for _, field in { "cloud", "rain", "fog", "sun", "wind" } do
			now[field] = before[field] + (now[field] - before[field]) * t
		end
	end
	local time = Weather.time(seconds)
	now.day, now.clock, now.moment = time.day, time.clock, time.moment
	now.kind, now.label = kind, Weather.Types[kind].label
	return now
end

-- Espera até o próximo relâmpago; r entre 0 e 1
function Weather.strikeDelay(r)
	return 8 + 12 * r
end

return Weather
