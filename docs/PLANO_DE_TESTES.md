# Plano de testes — Harryblox (protótipo)

Use este roteiro no Roblox Studio para conferir cada parte do jogo. Marque ☐ → ☑ conforme passar. Se algo falhar, anote o que aconteceu e a mensagem que aparecer em **View > Output**.

## 0. Preparação

1. Na pasta do projeto, rode `rojo serve` (ou `aftman install` antes, se ainda não tiver o Rojo).
2. No Studio, crie um lugar em branco e conecte o plugin **Rojo** (botão *Connect*).
3. Em *Game Settings > Security*, ative **Enable Studio Access to API Services** (necessário para a parte de salvamento).
4. Abra **View > Output**. Erros vermelhos devem ser reportados antes de continuar.
5. Para testar com outros jogadores: *Test > Players* = 2 (ou *Clients and Servers*, se disponível).

Itens esperados no Explorer após o *Play*:

- ☐ `Workspace > Mundo` (com `Castelo`, `Natureza`, `Spawn`, pedestais `Pedestal_*`, caldeirões `Caldeirao` e pasta `Inimigos`)
- ☐ `ReplicatedStorage > Shared` e `ReplicatedStorage > Remotes` (com `CastSpell` e `Notify`)
- ☐ `ServerScriptService > Server` com os módulos
- ☐ `StarterPlayer > StarterPlayerScripts > Client > SpellClient`

## 1. Inicialização

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 1.1 | Dê *Play* | Nenhum erro vermelho no Output | ☐ |
| 1.2 | Olhe a tela | Aparecem a barra de feitiço (embaixo, "1 - Lumen"), a barra azul de mana e o placar com "Pontos" | ☐ |
| 1.3 | Abra o placar (Tab) | Mostra `Pontos` com valor inicial (0 para jogador novo) | ☐ |
| 1.4 | Abra a Mochila (Backpack) | Existe uma **Varinha** | ☐ |

## 2. Varinha e seleção de feitiços

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 2.1 | Equipe a Varinha (tecla 1 ou clique nela na mochila) | Ela aparece na mão do personagem | ☐ |
| 2.2 | Aperte 2 | Barra mostra "2 - Ignis (não aprendido)" | ☐ |
| 2.3 | Aperte 3 e 4 | Mostra "3 - Glacio (não aprendido)" e "4 - Repelo (não aprendido)" | ☐ |
| 2.4 | Aperte 1 e clique com o botão esquerdo, **sem** a varinha equipada | Nada acontece | ☐ |
| 2.5 | Escolha 2 (Ignis) e clique com a varinha equipada | Mensagem: "Você ainda não aprendeu Ignis" | ☐ |
| 2.6 | Morra e reaparece | Nova Varinha na mochila; mana volta ao máximo (100) | ☐ |

## 3. Lumen (feitiço inicial)

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 3.1 | Selecione 1 (Lumen), varinha equipada, clique | Uma luz quente aparece no personagem; a mana cai 10 (de 100 para 90) | ☐ |
| 3.2 | Clique de novo logo em seguida | Nada acontece por causa do cooldown (1 segundo) | ☐ |
| 3.3 | Espere 1 segundo e clique | Lança de novo; a mana cai mais 10 | ☐ |
| 3.4 | Espere ~10 segundos | A luz some | ☐ |
| 3.5 | Gaste mana até ficar abaixo de 10 e tente lançar | Mensagem: "Mana insuficiente" | ☐ |
| 3.6 | Fique parado sem lançar | A mana volta a subir (~8 por segundo) até 100 | ☐ |

## 4. Livros e aprendizado

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 4.1 | Vá aos 3 pedestais: 2º andar da Grande Escadaria (Ignis), ponta do píer do Lago Espelhado (Glacio) e ruínas do bosque (Repelo) | Cada um tem um livro colorido em cima | ☐ |
| 4.2 | Chegue perto de um pedestal | Aparece o aviso "Ler livro" com o título do tomo | ☐ |
| 4.3 | Segure **E** por menos de 1,5 segundo | Nada acontece | ☐ |
| 4.4 | Segure **E** por 1,5 segundo | Mensagem: "+25 pontos: você aprendeu Ignis" (o nome muda conforme o livro) | ☐ |
| 4.5 | Abra o placar | `Pontos` aumentou 25 | ☐ |
| 4.6 | Leia o mesmo livro de novo | Mensagem: "Você já conhece Ignis." Sem pontos extras | ☐ |
| 4.7 | Selecione o feitiço aprendido (tecla 2) | Barra mostra "2 - Ignis" sem o aviso "(não aprendido)" | ☐ |
| 4.8 | Leia os 3 livros | Os 3 feitiços ficam aprendidos (+75 pontos no total) | ☐ |

## 5. Feitiços (projéteis e instantâneos)

Use **Espreitadores** como alvo quando possível (ver seção 6) ou um segundo jogador (*Test > Players = 2*).

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 5.1 | Ignis (custo 20 de mana, cooldown 2 s) | Uma bola de fogo laranja viaja até o ponto clicado e some ao bater no chão ou em algo | ☐ |
| 5.2 | Ignis acerta um inimigo | O inimigo perde 25 de vida (de 80) | ☐ |
| 5.3 | Glacio (custo 20, cooldown 2,5 s) | Bola azul clara viaja mais devagar que a de fogo | ☐ |
| 5.4 | Glacio acerta um inimigo ou outro jogador | Causa 10 de dano e deixa o alvo lento por 3 segundos (anda bem mais devagar) | ☐ |
| 5.5 | Repelo (custo 15, cooldown 2 s) | Um raio roxo aparece na hora e empurra o alvo para trás (alcance 70) | ☐ |
| 5.6 | Clique em um ponto muito longe | Ignis e Glacio param no alcance máximo (150 e 130 studs), sem erro | ☐ |
| 5.7 | Lance Ignis contra você mesmo (parede próxima) | A bola não acerta o próprio personagem | ☐ |

## 6. Espreitadores (inimigos)

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 6.1 | Procure `Workspace > Mundo > Inimigos` | Existem 18 modelos chamados "Espreitador", encapuzados e de olhos vermelhos, na floresta | ☐ |
| 6.2 | Observe alguns minutos sem se aproximar | Eles andam pelo território, de forma aleatória, em volta do ponto de nascimento | ☐ |
| 6.3 | Aproxime-se a menos de ~60 studs | O espreitador mais próximo passa a te seguir | ☐ |
| 6.4 | Fique a menos de 6 studs | Você perde vida (10 de dano a cada 1,5 segundo) | ☐ |
| 6.5 | Derrote um espreitador (80 de vida, ~4 Ignis) | Ele some depois de ~3 segundos; você ganha "+10 pontos: Espreitador derrotado" | ☐ |
| 6.6 | Espere 15 segundos após a morte | Um novo espreitador aparece em outro ponto do mapa | ☐ |
| 6.7 | Acerte um inimigo e deixe ele vivo; depois, mate-o com outro feitiço | O último que acertou recebe a recompensa | ☐ |
| 6.8 | Acerte um inimigo, espere mais de 10 segundos e então termine de matá-lo com um feitiço | Quem deu o golpe final recebe a recompensa (o prazo de 10 s só importa se a morte vier de outra causa) | ☐ |
| 6.9 | Use Glacio num inimigo | Ele anda mais devagar por 3 segundos | ☐ |

**Atenção:** se os espreitadores ficarem parados, caindo ou sem andar, anote. Isso é o ponto de maior risco do protótipo (o modelo não tem um corpo completo de personagem).

## 7. Poções (caldeirões)

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 7.1 | Chegue perto de um `Caldeirao` (2 no Laboratório de Poções, no subsolo, 1 no Boticário da Lua, 1 no lago, 1 nas ruínas) | Aparece "Mexer o caldeirão" | ☐ |
| 7.2 | Segure E por 0,5 segundo | Mensagem: "Você bebeu: Poção do Vigor (+velocidade)" **ou** "Essência Arcana (+regeneração de mana)" | ☐ |
| 7.3 | Se for o Vigor | Você anda mais rápido (velocidade ~24, contra 16 normal) por 20 segundos, depois volta ao normal | ☐ |
| 7.4 | Se for a Essência | A mana volta mais rápido (~14 por segundo, contra 8) por 30 segundos | ☐ |
| 7.5 | Mexa o mesmo caldeirão de novo logo em seguida | Mensagem: "O caldeirão ainda está fervendo..." (espera de 8 segundos) | ☐ |
| 7.6 | Mexa em outro caldeirão depois de 8 segundos | Funciona normalmente | ☐ |
| 7.7 | Tome um Vigor e depois um Glacio em você (com outro jogador) | Você fica lento (efeito do Glacio), e o bônus de Vigor volta quando o Glacio passar | ☐ |

## 8. Salvamento (DataStore)

Só funciona com **Enable Studio Access to API Services** ativado.

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 8.1 | Ganhe pontos e aprenda um feitiço (ex.: leia o livro Ignis) | Placar sobe e o feitiço fica aprendido | ☐ |
| 8.2 | Clique em *Stop* e depois dê *Play* de novo | Pontos e feitiços aprendidos continuam os mesmos | ☐ |
| 8.3 | Verifique o Output | Nenhum aviso de `[SaveService]` | ☐ |
| 8.4 | Fique jogando por mais de 2 minutos e não saia; depois saia | Mesmos dados na próxima entrada (o autosave rodou) | ☐ |
| 8.5 | Desative **Enable Studio Access to API Services** e dê *Play* | Aviso na tela: "Não foi possível carregar seu progresso..." e os avisos `[SaveService]` no Output. O jogo continua funcionando | ☐ |
| 8.6 | Reative a opção e confirme que o salvamento volta | Dados voltam a ser salvos | ☐ |

## 9. Dois jogadores (multiplayer)

Use *Test > Players = 2*.

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 9.1 | Os dois jogadores entram | Cada um tem seu placar, sua varinha e sua mana | ☐ |
| 9.2 | Um lança Ignis contra o outro | O outro perde vida; a mana do que lançou diminui | ☐ |
| 9.3 | Um mata um espreitador que o outro acertou antes | Quem deu o último golpe recebe os pontos | ☐ |
| 9.4 | Um lê um livro | Só o jogador que leu ganha os pontos e o feitiço | ☐ |
| 9.5 | Um sai do jogo | Os pontos dele são salvos; o outro continua jogando sem erros | ☐ |

## 10. Mundo e visual

| # | Passo | Resultado esperado | ☐ |
|---|---|---|---|
| 10.1 | Dê *Play* | Você nasce no pátio, de frente para a Grande Escadaria | ☐ |
| 10.2 | Entre pela porta, siga o tapete até o Salão Principal | Há quatro mesas, estandartes das quatro Ordens, mesa dos mestres e velas flutuantes | ☐ |
| 10.3 | Saia pelo portão, cruze a ponte e siga os caminhos | Um leva ao Lago Espelhado e outro às ruínas do Bosque Sussurrante | ☐ |
| 10.3a | Suba as escadas dos dois lados até o 2º andar, sem pular | Dá para subir até o recanto de leitura sem ficar preso nem bater a cabeça | ☐ |
| 10.3b | Ande pelas bordas das galerias | Há guarda-corpo onde não há escada | ☐ |
| 10.3c | Entre pelas portas laterais da escadaria e pelas duas portas do pátio | Corredores com tapete, quadros e armaduras; placas "Biblioteca" e "Salas de Aula" | ☐ |
| 10.3d | Na biblioteca, suba a escada, passe pela Seção Reservada e saia pela porta do mezanino | Você chega ao 1º andar da Grande Escadaria sem pular nem cair | ☐ |
| 10.3e | Visite as salas de Feitiços e de Runas | Cada uma tem móveis, luz e quadro próprios; os sinais rúnicos brilham | ☐ |
| 10.3f | Segure E perto de Aurélia Venn, Iara Monteluz e Otávio Pena, várias vezes | Aparece uma caixa com o nome e a fala; as falas se alternam | ☐ |
| 10.3g | Pelas portas laterais do Salão Principal, visite o claustro e as cozinhas | Placas "Claustro" e "Cozinhas"; jardim com poço de um lado; fornalha, bancadas e despensa do outro | ☐ |
| 10.3h | No pátio, entre na Sala dos Professores, na Enfermaria e no Salão de Duelos | Cada porta tem placa; na sala dos professores há uma escada para os quartos | ☐ |
| 10.3i | No 1º andar, visite História da Magia, Criaturas e a Galeria dos Fundadores | Quadros-negros legíveis; viveiros com bichos; quatro estátuas | ☐ |
| 10.3j | No 2º andar, visite a Direção, os Troféus e Encantamentos | Cada sala tem enfeites próprios e nenhum buraco nas paredes | ☐ |
| 10.3k | Segure E perto de Celeste Âmbar, Caio Ferraz e Dalva Rocha, várias vezes | Aparece a caixa com o nome e a fala; as falas se alternam | ☐ |
| 10.3l | No 2º andar, vá até o fim dos corredores e atravesse as quatro passarelas | Cada uma chega a uma torre; há guarda-corpo dos dois lados | ☐ |
| 10.3m | Em cada torre, suba do salão comunal aos dois andares de dormitórios | Estandarte, tapete e camas na cor da Ordem; dá para subir sem pular nem cair nos vãos | ☐ |
| 10.3n | Saia do claustro e da despensa pelas portas do norte | Placas "Torre do Sol" e "Torre da Maré"; o caminho leva à porta de cada torre | ☐ |
| 10.3o | Atrás da mesa dos mestres, entre no Observatório e suba até o terraço | Salas de Astronomia e Mapas Celestes; no alto, luneta sob a cúpula, com parapeito em volta | ☐ |
| 10.3p | Abra o placar | A coluna "Ordem" combina com a cor das suas vestes | ☐ |
| 10.3q | No saguão da Grande Escadaria, desça pela escada da placa "Subsolo"; ande em volta do vão no térreo | Você chega ao subsolo sem pular nem bater a cabeça; há guarda-corpo onde não há escada | ☐ |
| 10.3r | Visite o Laboratório de Poções e o depósito; segure E perto de Bento Corvalho e de um caldeirão | O professor responde e as falas se alternam; o caldeirão dá uma poção | ☐ |
| 10.3s | Tente entrar na Sala Trancada | A grade não deixa passar; dá para ver o cristal e os livros lá dentro | ☐ |
| 10.3t | Desça à adega pelo corredor do subsolo e depois pela despensa da cozinha | Os dois caminhos chegam à adega; o vão da despensa tem guarda-corpo | ☐ |
| 10.3u | Na parede leste da adega, procure a vela e os riscos no chão e atravesse a estante de garrafas | A estante deixa passar e mostra a passagem secreta | ☐ |
| 10.3v | Siga a passagem até o fim, olhando teto e paredes | Sem grama atravessando; a escada sai junto à placa "Ancoradouro do Lago", perto do píer | ☐ |
| 10.3w | Saia pelo portão, cruze a Ponte Velha e ande pela Vila do Candeeiro | Entra-se no Ateliê de Varinhas, na Livraria, no Boticário, na Doceria e na Estalagem; há guarda-corpo na ponte | ☐ |
| 10.3x | Desça ao fundo do desfiladeiro (pulando) e procure a saída | A escada junto à ponte leva de volta ao lado do castelo | ☐ |
| 10.3y | Vá ao Lago Espelhado e ande pelos píeres e pela Casa de Barcos | Barcos boiando sem água por dentro; livro Glacio na ponta do píer | ☐ |
| 10.3z | Visite as estufas e as hortas; segure E perto de Teodoro Sarça | O professor responde e as falas se alternam | ☐ |
| 10.3za | No Bosque Sussurrante, passe pelo arco até as ruínas e entre na Torre Caída | Sem árvores dentro das construções | ☐ |
| 10.3zb | Siga a trilha norte, suba os Picos de Geada e entre na caverna; volte pelo mesmo caminho | Há guarda-corpo nas rampas e na saliência; a caverna brilha | ☐ |
| 10.3zc | Atraia um Espreitador e entre na vila; depois nas estufas | Ele para de perseguir você | ☐ |
| 10.3zd | Olhe o castelo de fora, o pátio e o Salão Principal | Janelas com moldura e grade, cornijas nas paredes, telhados de torre lisos com ponta dourada, tapetes com barra | ☐ |
| 10.3ze | Ande pelas trilhas do bosque e pela margem do lago | Pedras na beira dos caminhos, arbustos, flores e juncos; nada disso prende o personagem | ☐ |
| 10.3zf | Entre num salão comunal de uma torre | Sofá e poltronas com encosto, na cor da Ordem | ☐ |
| 10.4 | Entre no lago e nade até a margem, pulando | Você consegue sair | ☐ |
| 10.5 | Atraia um Espreitador e entre pelo portão | Ele para de perseguir você | ☐ |
| 10.6 | Olhe o seu personagem | Vestes, capa, chapéu pontudo e detalhes coloridos | ☐ |
| 10.7 | Morra e reapareça | O uniforme volta | ☐ |
| 10.8 | Equipe a varinha e lance um feitiço | A varinha aponta para a frente e a ponta toma a cor do feitiço | ☐ |

### O que já foi conferido na etapa 1 do castelo (03/12/2026, um jogador)

- Personagem andou do pátio ao Salão Principal e subiu pelo lado oeste até o 2º andar, sem pular (movimento comandado por script).
- Os três livros foram lidos segurando E; um caldeirão do pátio funcionou.
- Dentro do portão o Espreitador não atacou; fora dele, atacou.
- Nenhum erro no servidor. Cerca de 3.250 peças; 60 quadros por segundo no computador.
- Não conferido: lado leste da escadaria no Studio (só no teste automático), andar com o teclado, ponte e portão a pé, nadar no lago maior, placas das portas laterais, dois jogadores, salvamento e celular.

### O que já foi conferido na etapa 2 do castelo (03/12/2026, um jogador)

- Personagem andou (movimento por script, sem pular) do nascimento à biblioteca, subiu ao mezanino, atravessou a Seção Reservada, voltou pela galeria à Grande Escadaria, desceu e entrou nas salas de Feitiços e de Runas.
- As três pessoas responderam ao segurar E.
- Nenhum erro do jogo no servidor. 4.981 peças, 95 luzes, 60 quadros por segundo (pior momento 53) no computador.
- Não conferido: andar com o teclado, portas do pátio para os corredores no Studio (só no teste automático), dois jogadores, celular.

### O que já foi conferido na etapa 3 do castelo (03/12/2026, um jogador)

- Personagem andou (movimento por script, sem pular) até o claustro, a despensa, a cozinha, os quartos, a enfermaria, o salão de duelos, História, Criaturas, Galeria dos Fundadores, Troféus, Direção e Encantamentos. Várias rotas começaram com o personagem colocado no ponto de partida; a subida do térreo ao 2º andar foi andada.
- Celeste, Caio e Dalva responderam ao segurar E (uma fala cada).
- Os sinais rúnicos da etapa 2 agora aparecem na Sala de Runas.
- Nenhum erro no servidor. 6.655 peças (4.253 do castelo), 172 luzes (145 do castelo), 60 quadros por segundo (pior momento 54) no computador, em cinco pontos de vista.
- Não conferido: andar com o teclado, dois jogadores, celular, salvamento.

### O que já foi conferido na etapa 4 do castelo (03/12/2026, um jogador)

- Personagem andou (movimento por script, sem pular; colocado no ponto de partida de cada rota) pelas quatro torres do térreo ao 2º andar e dali, pelas passarelas, de volta às alas; nos quatro dormitórios do 1º andar; e pelas duas portas do Salão Principal até o terraço do Observatório.
- Refeitas as rotas mexidas pelos acertos: Grande Escadaria dos dois lados, Feitiços, Runas, Galeria dos Fundadores e claustro. Aurélia Venn e Iara Monteluz responderam no lugar novo.
- O placar mostrou a Ordem (Sol) combinando com as vestes douradas.
- Achados e corrigidos: duas janelas do Observatório atravessavam o piso do terraço; o letreiro do estandarte do Sol não dava para ler.
- Nenhum erro no servidor. 8.831 peças (6.369 do castelo), 236 luzes (205 do castelo), 60 quadros por segundo (pior momento 46) no computador, em três pontos de vista.
- Não conferido: andar com o teclado, as portas das torres pelo lado de dentro com a câmera na mão, dois jogadores, celular, salvamento.

### O que já foi conferido na etapa 5 do castelo (03/12/2026, um jogador)

- Personagem andou (movimento por script, sem pular; colocado no ponto de partida de cada rota): saguão ao laboratório e volta; corredor e laboratório ao depósito; corredor à adega; despensa à adega e volta; adega à saída do lago e volta, atravessando a estante falsa.
- A grade da Sala Trancada barrou o personagem. Bento Corvalho respondeu (uma fala) e um caldeirão do laboratório deu uma poção.
- Achado e corrigido: o terreno atravessava o teto e a parede oeste da passagem e aparecia no fundo do poço de saída. Depois do acerto, 4.451 raios no servidor não encontraram terreno dentro do vão, e a passagem foi andada de novo nos dois sentidos.
- Nenhum erro no servidor. 9.781 peças (7.303 do castelo), 257 luzes (226 do castelo), 60 quadros por segundo no computador, em seis pontos de vista.
- Não conferido: andar com o teclado e a câmera livre (em especial nas escadas sob o piso e na passagem), dois jogadores, celular, salvamento.

### O que já foi conferido na etapa 6 (03/12/2026, um jogador)

- Personagem andou (movimento por script, sem pular; colocado no ponto de partida de cada rota): portão até a estalagem; ateliê, livraria, boticário, doceria e rua de través; fundo do desfiladeiro até o chão; volta pela ponte; castelo ao lago; saída da passagem ao píer; píer à Casa de Barcos e ao segundo píer; as duas estufas e as hortas; arco, ruínas e Torre Caída; bosque até o fundo da caverna dos picos e de volta.
- Teodoro Sarça respondeu (uma fala); os livros Glacio (píer) e Repelo (ruínas) ensinaram o feitiço (+25 cada); os caldeirões do boticário e do lago deram poção.
- Proteção contra Espreitadores: com um deles posto ao lado do personagem por 5 segundos, a vida ficou em 100 na vila, nas estufas e no castelo, e caiu para 73 fora deles.
- 4.442 raios no servidor não encontraram terreno atravessando o piso das lojas, estufas, Casa de Barcos, torre, ponte, píer, escada do desfiladeiro, escadas e saliência dos picos e caverna.
- Achados e corrigidos: barcos com água por dentro; arcos da ponte com frestas; montanha com cara de caixote e paredão liso sob a saliência; paredes sem janelas na vila.
- Nenhum erro no servidor. 12.072 peças (2.325 das regiões), 279 luzes (30 das regiões), 60 quadros por segundo no computador, em seis pontos de vista.
- Não conferido: andar com o teclado e a câmera livre, nadar no lago e voltar à margem, usar o caldeirão das ruínas, dois jogadores, celular, salvamento.

### O que já foi conferido no acabamento visual (03/12/2026, um jogador)

- Fotos do mesmo ângulo antes e depois (castelo, floresta) e fotos do pátio, vila, lago, estufas, picos, Salão Principal e salão comunal.
- Personagem andou (movimento por script, sem pular): portão até a estalagem; arco do bosque até as ruínas; medalhão do pátio ao saguão, contornando a fonte; porta da Torre da Brasa até o salão comunal. O nascimento no medalhão invisível funcionou.
- Achados e corrigidos: interior claro demais; sofás sumindo no tapete; janelas grandes como retângulos lisos; ponto de nascimento como um quadrado roxo.
- Nenhum erro no servidor. 21.906 peças, 280 luzes, 60 quadros por segundo no computador, em seis pontos de vista (medidos antes da última troca de cor das grades).
- Não conferido: andares de cima, subsolo, escadas das torres e picos a pé depois do acabamento (os enfeites novos não colidem); morrer e reaparecer; andar com o teclado; dois jogadores; celular; salvamento.

### O que já foi conferido na Fase 1 (Studio, 03/12/2026, dois jogadores)

- API: **Enable Studio Access to API Services** já estava ativado em *Game Settings > Security* (nada a alterar).
- Dois jogadores (`Test > Players = 2`): Player1 (Ordem Brasa) e Player2 (Ordem Bosque) nasceram no medalhão dourado do pátio, de frente para a Grande Escadaria (placa "Biblioteca" à esquerda), de uniforme escuro com faixa colorida no chapéu.
- HUD conferido: barra "1 - Lumen", barra azul de mana cheia e etiqueta "Varinha"; placar com colunas Ordem e Pontos.
- Morrer e reaparecer (pela barra de comandos): o jogador morreu e voltou ao medalhão, de uniforme, com efeito de surgimento, "1 - Lumen" e mana cheia.
- Andar com o teclado: toques de **W** moveram o personagem do medalhão em direção à Grande Escadaria, com a câmera seguindo. (A câmera livre com o mouse não foi conferida; a navegação entre janelas do Studio ficou instável — várias janelas abertas e a máquina em uso paralelo.)
- Salvamento: Player2 (Bosque) entrou com **75 pontos carregados do DataStore** — o ciclo salvar/carregar funciona com a API ligada. Mudei os pontos para 42 pela barra de comandos, mas não consegui parar e reiniciar a sessão para confirmar a recarga desse valor; aviso com a API desligada (8.5/8.6) não testado.
- Dois jogadores (9.1): cada um com seu placar, varinha e mana (observado). Ignis entre jogadores (9.2), último golpe (9.3), um só lê o livro (9.4) e saída de um sem erro (9.5) não testados.
- **Limitação da ferramenta** (Computer Use): não é possível segurar teclas. Todos os testes de "segurar E" ficaram pendentes — livros (4.x), caldeirões (7.x), falas (10.3f/10.3k/10.3r/10.3z).
- Não conferido nesta fase: rotas a pé completas (10.2–10.3z, 10.4 nado, 10.5), feitiços (2.x/3.x/5.x), inimigos (6.x), poções (7.x), salvamento deliberado (8.2–8.6), multiplayer (9.2–9.5), celular. A geometria de andar/nadar continua validada pelos testes automáticos das etapas 1–6.

## 11. Resumo final

- ☐ Nenhum erro vermelho no Output durante todo o teste
- ☐ Todos os feitiços funcionam como descrito
- ☐ Espreitadores se movem e atacam
- ☐ Salvamento mantém pontos e feitiços entre partidas

## Problemas para anotar

Se algo der errado, escreva:

1. Em qual número do roteiro (ex.: 6.4).
2. O que você fez.
3. O que aconteceu.
4. A mensagem de erro do Output, se houver.
