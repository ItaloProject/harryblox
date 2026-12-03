--// Quem ensina e trabalha na Academia Lumária. Sem tipos do Roblox, para poder
--// ser testado fora do Studio. Cores em { r, g, b }; o lugar vem da planta.
local Teachers = {}

Teachers.List = {
	{
		id = "venn",
		name = "Prof. Aurélia Venn",
		subject = "Feitiços",
		robe = { 40, 70, 120 },
		trim = { 235, 190, 80 },
		hair = { 120, 70, 40 },
		lines = {
			"Bem-vindo à sala de Feitiços. Aqui a varinha obedece a quem está calmo, não a quem grita.",
			"O Tomo das Chamas Antigas fica no alto da Grande Escadaria. Leia com cuidado, e longe das cortinas.",
			"Cada feitiço gasta mana. Respire entre um e outro e ela volta sozinha.",
		},
	},
	{
		id = "monteluz",
		name = "Prof. Iara Monteluz",
		subject = "Runas",
		robe = { 75, 40, 105 },
		trim = { 130, 220, 230 },
		hair = { 30, 25, 35 },
		lines = {
			"Runas não se decoram: se escutam. Chegue perto da pedra e repare como ela pulsa.",
			"As ruínas do Bosque Sussurrante têm um círculo mais antigo que a própria escola.",
			"Os Espreitadores não atravessam as muralhas. As runas do portão cuidam disso.",
		},
	},
	{
		id = "pena",
		name = "Otávio Pena",
		subject = "Biblioteca",
		robe = { 95, 70, 45 },
		trim = { 200, 175, 130 },
		hair = { 190, 185, 180 },
		lines = {
			"Fale baixo, por favor. Alguns destes livros acordam com facilidade.",
			"A escada à sua frente leva ao mezanino. A Seção Reservada fica atrás da grade.",
			"Pela galeria do andar de cima você volta à Grande Escadaria sem descer um degrau.",
		},
	},
	{
		id = "celeste",
		name = "Diretora Celeste Âmbar",
		subject = "Direção",
		robe = { 130, 80, 30 },
		trim = { 245, 215, 120 },
		hair = { 215, 215, 220 },
		lines = {
			"Seja bem-vindo à Lumária. As quatro Ordens existem para aprender umas com as outras.",
			"Este castelo ainda guarda salas fechadas. Explore sem pressa: ele gosta de quem presta atenção.",
			"Fora das muralhas, ande com a varinha pronta. Aqui dentro você está em casa.",
		},
	},
	{
		id = "caio",
		name = "Mestre Caio Ferraz",
		subject = "Duelos",
		robe = { 110, 30, 35 },
		trim = { 40, 40, 45 },
		hair = { 45, 30, 20 },
		lines = {
			"Na pista, primeiro a reverência. Depois, se quiser, a pressa.",
			"Repelo não machuca, mas coloca o adversário onde você quer.",
			"Glacio compra tempo. Um duelista sem tempo é um duelista no chão.",
		},
	},
	{
		id = "dalva",
		name = "Dalva Rocha",
		subject = "Enfermaria",
		robe = { 225, 230, 235 },
		trim = { 70, 160, 150 },
		hair = { 150, 85, 50 },
		lines = {
			"Sentiu-se fraco? Deite um instante. A vida volta com descanso.",
			"Poção do Vigor dá pressa nas pernas. Não a use para correr nos corredores.",
			"Os Espreitadores do bosque machucam. Saia de lá antes de ficar sem fôlego.",
		},
	},
	{
		id = "corvalho",
		name = "Prof. Bento Corvalho",
		subject = "Poções",
		robe = { 45, 80, 60 },
		trim = { 190, 230, 120 },
		hair = { 90, 80, 70 },
		lines = {
			"Cuidado com o degrau. Aqui embaixo quem tropeça leva o caldeirão junto.",
			"Poção boa se faz sem pressa: mexa, espere o cheiro mudar e só então beba.",
			"A adega guarda mais que garrafas. Mas isso você não ouviu de mim.",
		},
	},
	{
		id = "sarca",
		name = "Prof. Teodoro Sarça",
		subject = "Ervas e Criaturas",
		robe = { 85, 95, 40 },
		trim = { 215, 140, 70 },
		hair = { 130, 120, 110 },
		lines = {
			"Cuidado onde pisa: metade destas mudas morde e a outra metade se ofende.",
			"Criatura nenhuma é má por capricho. Observe primeiro, aproxime-se depois.",
			"Os cogumelos que brilham no bosque marcam as clareiras. Não os arranque.",
		},
	},
}

-- Fala da vez para quem já ouviu "times" falas desta pessoa
function Teachers.line(teacher, times)
	return teacher.lines[times % #teacher.lines + 1]
end

return Teachers
