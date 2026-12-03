# Harryblox (protótipo)

Jogo de magia em mundo aberto para o Roblox, com um universo original (sem marcas de terceiros).

## O que tem neste protótipo

- **Varinha**: entregue automaticamente ao nascer. Equipe-a e clique com o botão esquerdo para lançar o feitiço selecionado.
- **Feitiços** (teclas 1 a 4): `Lumen` (luz), `Ignis` (fogo), `Glacio` (gelo, deixa o alvo lento), `Repelo` (empurra o alvo).
- **Mana**: gasta a cada feitiço e regenera com o tempo. Feitiços têm cooldown.
- **Academia Lumária** (castelo-escola): muralhas, portão com ponte, torres, pátio com fonte e arcadas, Grande Escadaria com dois andares de galerias e Salão Principal com as quatro Ordens (Sol, Maré, Bosque e Brasa). Biblioteca de dois andares com mezanino e Seção Reservada, salas de Feitiços e de Runas e corredores ligando tudo. Nos andares de cima: História da Magia, Criaturas, Galeria dos Fundadores, Gabinete da Direção, Sala dos Troféus e Encantamentos. Em volta: claustro, cozinhas com despensa, sala dos professores, quartos, enfermaria e salão de duelos. Nos quatro cantos, as Torres das Ordens (Sol, Maré, Bosque e Brasa), cada uma com salão comunal e dois andares de dormitórios, ligadas às alas por passarelas no 2º andar. Atrás do Salão Principal, o Observatório, com escada em espiral, terraço com luneta, Sala de Astronomia e Mapas Celestes. No subsolo, o Laboratório de Poções, o depósito de ingredientes, a adega, uma sala trancada e uma passagem secreta, escondida na adega, que sai perto do píer do lago.
- **Caminho secreto até a Doceria**: barris falsos na parede sul do vestíbulo do subsolo, túnel sob o pátio, Gruta dos Cristais (com um nicho), galeria envidraçada sob a Ponte Velha e escada até o depósito nos fundos da Doces do Candeeiro. Conferido pelos testes; falta ver no jogo.
- **Portas e assentos**: o portão e as passagens comuns abrem sozinhos; Direção, Troféus, Sala dos Professores, Enfermaria, Torres das Ordens e lojas pedem **Abrir**; a Sala Trancada continua fechada. Cadeiras, bancos, sofás, poltronas e camas têm o aviso **Sentar** (pular levanta). Conferido pelos testes; falta ver no jogo.
- **Fogo** (etapa 1 dos gráficos): lareiras e fogareiros dos caldeirões com labaredas, fumaça, fagulhas, toras e luz que tremula; velas próximas ganham chama viva; no celular, metade das partículas. Som ainda sem áudio escolhido (`src/shared/Effects.lua`). Falta ver no jogo.
- **Dias e clima** (parte 1): dia de 24 minutos com amanhecer, dia, entardecer e noite; seis tipos de dia misturados (sol forte, limpo, nublado, pancadas, chuva o dia todo e tempestade com relâmpagos); chuva só ao ar livre e aviso "Dia N · tempo". Regiões (neblina, neve) ficam para a parte 2. Falta ver no jogo.
- **Mapa do Aprendiz** (parte 1, tela nova): botão **Mapa** (canto de cima, à direita) ou tecla **M**; pergaminho na mão e painel quase em tela cheia, com a planta centrada no jogador (sempre a posição dele ao abrir, no andar dele, com a seta "Você" bem visível; se ele mudar de andar com o mapa aberto, o mapa acompanha), efeito de magia só de código (anéis de luz e brilho ao abrir, faíscas e pulsos enquanto aberto), zoom (pinça, roda do mouse, botões + e -) e arrasto, nomes dos lugares em plaquinhas sob marcadores coloridos por tipo, salas coloridas por tipo e com tom diferente das vizinhas, degraus nas escadas e corredores nomeados (aulas, Ordens, serviço, gabinetes, passagens, segredos). Abas do subsolo aos andares e do mundo; lista de destinos numa gaveta recolhida (botão **Destinos**); avisos do jogo (como a descoberta de um segredo) aparecem na faixa de cima. Com o mapa aberto a mochila some e o jogador fica parado. O túnel, a gruta e a passagem do lago só aparecem depois de descobertos, e isso é salvo. Rotas, luz-guia e gestos de magia ficam para a parte 2. Falta ver no jogo (celular).
- **Professores**: Aurélia Venn (Feitiços), Iara Monteluz (Runas), Otávio Pena (Biblioteca), Diretora Celeste Âmbar (Direção), Mestre Caio Ferraz (Duelos), Dalva Rocha (Enfermaria), Bento Corvalho (Poções) e Teodoro Sarça (Ervas e Criaturas, nas estufas) respondem com falas ao segurar E. As salas novas ainda não têm aulas, duelos nem cura: são lugares para explorar.
- **Mundo aberto**, tudo alcançável a pé, sem pular (o cenário é o mesmo em todas as partidas):
  - ao sul, a **Ponte Velha** sobre um desfiladeiro (com escada para quem cai) e a **Vila do Candeeiro**: praça, quatro lojas e a estalagem onde se entra, e casas fechadas;
  - a leste, o **Lago Espelhado**, com píeres, casa de barcos e barcos (de enfeite);
  - a sudoeste, as **estufas e hortas**;
  - a oeste, o **Bosque Sussurrante**, com arco antigo, ruínas, torre caída e o Poço dos Sussurros;
  - ao norte, os **Picos de Geada**, com escadaria na rocha e uma caverna de gelo;
  - floresta e montanhas em volta.
- **Livros de magia**: Ignis no 2º andar da Grande Escadaria, Glacio na ponta do píer do lago e Repelo nas ruínas. Segure E para ler e aprender.
- **Poções**: 5 caldeirões (2 no Laboratório de Poções, no subsolo, 1 no Boticário da Lua, na vila, 1 no lago, 1 nas ruínas). Dão velocidade ou regeneração de mana por um tempo.
- **Espreitadores** (inimigos): assombrações encapuzadas que vivem na floresta, perseguem quem chega perto e atacam. Não perseguem quem está dentro das muralhas, na vila ou nas estufas. Voltam a nascer após 15 segundos.
- **Visual dos aprendizes**: vestes, capa e chapéu pontudo sobre o avatar do jogador, com uma de quatro cores de detalhe, que é a cor da Ordem do aprendiz (mostrada no placar). Chapéus e acessórios de costas do avatar são retirados. A ponta da varinha toma a cor do último feitiço.

- **Acabamento visual**: luz de fim de tarde com céu, nuvens e água; janelas com moldura de pedra (de madeira na vila) e grade de vitral; paredes com soco, rodapé e cornija; telhados de torre lisos com beiral e remate dourado; tapetes com barra; árvores, pinheiros, arbustos, flores, pedras, sebes, juncos e vitórias-régias; um medalhão no pátio marca onde o aprendiz aparece. Imagens em `docs/imagens/visual-*.jpg`.

Toda a lógica de feitiços é validada no servidor (cooldown, mana, feitiço aprendido, varinha equipada). O cliente só pede o lançamento.

## Estrutura

```
default.project.json        Mapeia as pastas src/ para o Roblox (Rojo)
aftman.toml                 Versão do Rojo
src/shared/Config.lua       Todos os números e definições (feitiços, livros, poções)
src/shared/Remotes.lua      RemoteEvents de comunicação cliente <-> servidor
src/shared/Orders.lua       As quatro Ordens e a Ordem de cada aprendiz
src/server/Main.server.lua  Ponto de entrada do servidor
src/server/SpellService.lua Feitiços, mana, varinha
src/server/Projectiles.lua  Projéteis de Ignis e Glacio
src/server/EnemyService.lua Espreitadores: IA, ataque e respawn
src/server/BookService.lua  Livros que ensinam feitiços
src/server/PotionService.lua Caldeirões e efeitos de poção
src/server/RewardService.lua Pontos e Ordem no placar
src/server/SaveService.lua  Salvamento do progresso
src/server/WorldService.lua Monta o mundo, o spawn e posiciona os objetos
src/server/CastleBuilder.lua Monta o castelo a partir da planta
src/server/castle/Geometry.lua Paredes com vãos e escadas (sem tipos do Roblox)
src/server/castle/Layout.lua Planta do castelo: tudo o que bloqueia passagem
src/server/castle/Decor.lua  Torres, telhados, pátio, Grande Escadaria e Salão Principal
src/server/castle/Wings.lua  Enfeites de corredores, biblioteca e salas de aula
src/server/castle/Props.lua  Enfeites repetidos (janelas, placas, velas, lustres, quadros, telhados)
src/server/castle/Upper.lua  Planta da mobília dos andares de cima
src/server/castle/Grounds.lua Planta do claustro, cozinhas, bloco dos professores e duelos
src/server/castle/UpperDecor.lua   Enfeites dos andares de cima
src/server/castle/GroundsDecor.lua Enfeites dos anexos
src/server/castle/Towers.lua  Planta das Torres das Ordens, passarelas e Observatório
src/server/castle/TowersDecor.lua  Enfeites das torres, passarelas e Observatório
src/server/castle/Cellar.lua Planta do subsolo, da passagem secreta e do terreno a retirar
src/server/castle/CellarDecor.lua  Enfeites do subsolo, da passagem e da saída do lago
src/server/regions/Tunnel.lua  Planta do caminho secreto, do portão à Doceria (TunnelDecor: enfeites)
src/server/regions/Map.lua   Junta as regiões: peças, terreno, caminhos e lugares
src/server/regions/          Gorge, Village, Lakeside, Gardens, Woods, Peaks (plantas)
                             e VillageDecor, WatersDecor, WildsDecor (enfeites)
src/server/RegionBuilder.lua Monta as regiões a partir da planta
src/server/TeacherService.lua Figuras dos professores e conversas
src/shared/Teachers.lua      Nomes, cores e falas dos professores
src/shared/MapData.lua      Andares, destinos (com tipo) e segredos do mapa
src/shared/MapView.lua      Zoom, arrasto e escolha dos nomes da planta (Luau puro)
src/server/MapDraw.lua      Desenha as plantas e acha as salas coloridas
src/server/MapService.lua   Entrega as plantas (em cache), segredos achados e pergaminho
src/client/MapClient.client.lua Tela do mapa
tests/                       Testes da planta (bash tests/run.sh)
src/server/NatureBuilder.lua Terreno, caminhos, ruínas e floresta
src/server/Ambience.lua     Luz, céu, nuvens, água e cores do terreno
src/server/Flora.lua        Árvores, arbustos, flores, pedras e juncos
src/server/Scatter.lua      Onde a vegetação pode nascer (sem tipos do Roblox)
src/server/Trim.lua         Medidas de molduras, cornijas, telhados cônicos, barras e assentos (idem)
src/server/BuildKit.lua     Peças básicas do cenário
src/server/OutfitService.lua Uniforme dos aprendizes
src/server/Wand.lua         Aparência da varinha
src/server/Costume.lua      Peças presas a personagens
src/client/SpellClient.client.lua Entrada do jogador e HUD
```

## Como rodar

1. Instale o [Aftman](https://github.com/LPGhatguy/aftman) ou o [Rojo](https://rojo.space/) e, na pasta do projeto, rode `aftman install` (ou instale o Rojo direto).
2. No Roblox Studio, crie um lugar em branco, instale o plugin **Rojo** e, no projeto, rode `rojo serve`.
3. No Studio, clique em **Connect** no plugin Rojo e depois em **Play**.

## Testes da planta

`bash tests/run.sh` confere (inclusive o mapa: destinos com chão, salas coloridas por andar sem entregar segredos, zoom e arrasto da planta), fora do Studio, que os caminhos até o Salão Principal, o 2º andar, a biblioteca, as salas de aula, os anexos, as quatro torres, o terraço do Observatório, o subsolo, a passagem secreta e as seis regiões (ida e volta da ponte e dos picos, e a saída do fundo do desfiladeiro) podem ser feitos sem pular, que a sala trancada não abre, que galerias, mezanino, passarelas, terraço, vãos de escada e o poço da saída têm guarda-corpo, que as salas novas estão fechadas (sem buraco nas paredes nem no teto), que o terreno retirado ou colocado em volta da passagem e dos picos deixa folga, que caminhos não tapam o desfiladeiro, que nada das regiões invade o castelo e que cada professor tem um lugar livre. Confere também os acabamentos (molduras que não tapam o vidro nem as portas, telhados cônicos sem frestas, assentos virados para o lado certo) e que a vegetação não nasce em caminhos nem em construções; cores e luz só se conferem olhando no Studio. Usa o `luau.exe` em `~/tools/luau/` (ou defina `LUAU`).

## Limitações conhecidas

- `Ignis` e `Glacio` são projéteis; `Repelo` ainda acerta na hora.
- Os inimigos são formas simples (sem animação).
- Pontos: +10 ao derrotar um Espreitador (quem causou o último dano em até 10 segundos recebe) e +25 ao aprender um feitiço no livro. Os pontos aparecem no placar e são salvos.
- **Progresso salvo** (DataStore): pontos e feitiços aprendidos são salvos ao sair, a cada 2 minutos e ao fechar o servidor. Se o carregamento falhar, o jogador é avisado e o progresso não é salvo nessa partida, para não apagar dados antigos.
- **Para testar o salvamento no Studio**: salve o lugar no Roblox (*File > Save to Roblox*) e, em *Game Settings > Security*, ative **Enable Studio Access to API Services**. Sem isso, o DataStore não funciona no Studio.
- Só os inimigos mudam de lugar a cada partida. Só o progresso do jogador é salvo.
- Os projéteis são movidos pelo servidor. Pode ser preciso suavizar o movimento depois de testar.
- Os Espreitadores andam em linha reta e podem ficar presos em árvores ou muros, inclusive ao voltar para a floresta depois de perseguir alguém até o castelo.
- A escola ainda não tem aulas, missões nem uso para os pontos. A vila não tem lojistas nem compras, e os barcos não navegam.
- O desfiladeiro é um trecho (de x -260 a 260): dá para contorná-lo pelas pontas.
- Cenário, vestes e criaturas são feitos por código, com peças e terreno do Roblox, sem imagens ou modelos enviados à conta.
- O mundo, com o acabamento visual, foi testado no Roblox Studio com um jogador (03/12/2026): cerca de 21.900 peças (antes do acabamento eram 12.100), 280 luzes e 60 quadros por segundo no computador de desenvolvimento. O desempenho em celular ainda não foi medido; com o dobro de peças e muitas luzes, é a primeira coisa a conferir antes de publicar.
- Faltam conferir com dois jogadores o visual e a disputa de recompensa (itens 6.7 e 9.3 do plano de testes), e o salvamento no mundo novo.
