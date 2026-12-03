--// Configurações compartilhadas entre servidor e cliente
local Config = {}

Config.MaxMana = 100
Config.ManaRegenPerSecond = 8
Config.StarterSpell = "Lumen"

-- Mapa do mundo (x = leste, z = sul). O castelo fica no centro.
Config.World = {
	SchoolName = "Academia Lumária",
	Seed = 7, -- mesma semente = mesmo cenário em todas as partidas
	Size = 2048,
	SpawnPosition = Vector3.new(0, 0.8, 78), -- no pátio, de frente para o castelo
	-- Dentro das muralhas os inimigos não perseguem ninguém
	SafeZone = { minX = -182, maxX = 182, minZ = -284, maxZ = 124 },
	-- Onde há árvores e onde os inimigos nascem
	ForestZones = {
		{ MinX = -760, MaxX = -260, MinZ = -520, MaxZ = 520 },
		{ MinX = -240, MaxX = 500, MinZ = -640, MaxZ = -380 },
	},
	TreeCount = 380,
}

-- Uniforme dos aprendizes; cada jogador recebe uma das cores de detalhe
Config.Outfit = {
	RobeColor = Color3.fromRGB(34, 28, 52),
	TrimColors = {
		Color3.fromRGB(225, 175, 55), -- dourado
		Color3.fromRGB(60, 130, 220), -- azul
		Color3.fromRGB(60, 165, 100), -- verde
		Color3.fromRGB(195, 60, 70), -- vermelho
	},
}

-- Ordem dos feitiços na barra (teclas 1, 2, 3, 4)
Config.SpellOrder = { "Lumen", "Ignis", "Glacio", "Repelo" }

-- Speed: se existir, o feitiço vira projétil (Range = distância máxima)
-- Sem Speed, o feitiço acerta instantaneamente (Range = alcance)
Config.Spells = {
	Lumen = {
		Mana = 10,
		Cooldown = 1,
		Damage = 0,
		Range = 0,
		Color = Color3.fromRGB(255, 240, 200),
	},
	Ignis = {
		Mana = 20,
		Cooldown = 2,
		Damage = 25,
		Range = 150,
		Speed = 120,
		Color = Color3.fromRGB(255, 120, 40),
	},
	Glacio = {
		Mana = 20,
		Cooldown = 2.5,
		Damage = 10,
		Range = 130,
		Speed = 100,
		SlowDuration = 3,
		Color = Color3.fromRGB(120, 220, 255),
	},
	Repelo = {
		Mana = 15,
		Cooldown = 2,
		Damage = 0,
		Range = 70,
		Knockback = 80,
		Color = Color3.fromRGB(190, 110, 255),
	},
}

-- Inimigos (Espreitadores) espalhados pelo mundo
Config.Enemy = {
	Name = "Espreitador",
	Count = 18,
	MaxHealth = 80,
	WalkSpeed = 10,
	AggroRange = 60,
	AttackRange = 6,
	AttackDamage = 10,
	AttackCooldown = 1.5,
	RespawnTime = 15,
	Reward = 10, -- pontos ao derrotar (para quem causou o último dano)
}

-- Pontos ao ler um livro e aprender um feitiço novo
Config.BookReward = 25

-- Livros pelo mundo; cada um ensina um feitiço. Anchor = lugar definido na
-- planta do castelo ou das regiões
Config.Books = {
	-- No 2º andar da Grande Escadaria
	{ Title = "Tomo das Chamas Antigas", Spell = "Ignis", Anchor = "ignisBook" },
	-- Na ponta do píer do lago
	{ Title = "Crônicas do Gelo Eterno", Spell = "Glacio", Anchor = "glacioBook" },
	-- Nas ruínas do bosque
	{ Title = "Manual do Repelente Arcano", Spell = "Repelo", Anchor = "repeloBook" },
}

-- Efeitos das poções
Config.Potions = {
	Vigor = {
		Duration = 20,
		Attribute = "WalkSpeedBonus",
		Value = 8,
		Label = "Poção do Vigor (+velocidade)",
	},
	Essencia = {
		Duration = 30,
		Attribute = "ManaRegenBonus",
		Value = 6,
		Label = "Essência Arcana (+regeneração de mana)",
	},
}

return Config
