# Próximos passos — Harryblox

Documento para continuar o projeto no Cursor. Estado em **03/12/2026**.

Leia junto: [README](../README.md), [plano de testes](PLANO_DE_TESTES.md) e [planta do mundo](superpowers/specs/2026-12-03-castelo-design.md). A pasta `superpowers/plans/` guarda o histórico de como cada etapa foi construída.

## 1. Onde o projeto está

- Jogo de magia em mundo aberto para o Roblox, com **universo original** (Academia Lumária).
- **Mundo pronto:** as seis etapas da planta (castelo com subsolo, três andares, quatro torres e Observatório; vila, ponte e desfiladeiro, lago, estufas, bosque e picos).
- **Acabamento visual pronto:** luz de fim de tarde, molduras e vitrais, cornijas, telhados cônicos, vegetação, medalhão no pátio. **Fase 3 feita no código em 03/12/2026** (rampas dos picos sobre pilares, montanhas em camadas, luz neutra nos interiores, campo em manchas, placas do lago afastadas, vão da espiral do Observatório alargado) — falta a conferência visual no Studio.
- **Jogo ainda simples:** 4 feitiços, 3 livros, 5 caldeirões, 18 inimigos, pontos e salvamento. Não há aulas, missões, compras nem uso para os pontos.
- **Última medição** (computador, um jogador): cerca de 21.900 peças, 280 luzes, 60 quadros por segundo, nenhum erro no servidor. Celular nunca foi medido.

Prioridade definida até aqui: mundo grande, detalhado e bonito vem antes de aulas e missões.

## 2. Como trabalhar no Cursor

### Git (já configurado em 03/12/2026)

O projeto está em Git, com remoto privado em <https://github.com/ItaloProject/harryblox> (branch `master`). Um commit por mudança pronta, com `git push` depois de cada um — assim dá para desfazer.

### Ferramentas

Rojo 7.4.1 em `~/tools/rojo/` e Luau em `~/tools/luau/`. Rode tudo a partir da pasta do projeto.

Testes (precisa do Git Bash):

```powershell
& "C:\Program Files\Git\bin\bash.exe" tests/run.sh
```

Conferir se o projeto monta:

```powershell
& "$HOME\tools\rojo\rojo.exe" build default.project.json -o "$env:TEMP\harryblox.rbxlx"
```

Sincronizar com o Studio (deixe rodando, depois **Connect** no plugin Rojo e **Play**):

```powershell
& "$HOME\tools\rojo\rojo.exe" serve default.project.json
```

Se a porta 34872 estiver ocupada, já existe um `rojo serve` aberto.

O Cursor não enxerga o Studio. Tudo o que for visual, de física ou de rede **só está conferido depois que você der Play** e olhar o painel Output.

## 3. Como o código é organizado

O mundo é criado por código quando a partida começa. No modo de edição o lugar parece vazio, e isso é esperado.

Fluxo: **planta em dados** (Luau puro, testável fora do Studio) → **montador** (cria as peças) → **enfeites** (não bloqueiam nada).

| Quero mudar | Arquivo |
|---|---|
| Parede, piso, escada ou móvel que bloqueia passagem no castelo | `src/server/castle/Layout.lua`, `Grounds.lua`, `Upper.lua`, `Towers.lua`, `Cellar.lua` |
| Enfeite do castelo | os arquivos `*Decor.lua`, `Wings.lua` e `Props.lua` em `src/server/castle/` |
| Uma região | `src/server/regions/` (planta no arquivo com o nome da região; enfeites em `*Decor.lua`) |
| Cor ou material de um tipo de peça | `STYLES` em `CastleBuilder.lua` e `RegionBuilder.lua` |
| Luz, céu, água, cores do terreno | `src/server/Ambience.lua` |
| Árvores, flores, pedras, quantidade de vegetação | `src/server/Flora.lua` |
| Onde a vegetação não pode nascer | `src/server/Scatter.lua` |
| Molduras, cornijas, telhado cônico, encosto de assento, medalhão | `src/server/Trim.lua` |
| Feitiços, inimigos, poções, livros, mapa | `src/shared/Config.lua` |
| Professores e falas | `src/shared/Teachers.lua` |

### Regras que não podem quebrar

1. `Trim.lua`, `Scatter.lua`, as plantas e `src/shared/Orders.lua` são **Luau puro**: sem `Vector3`, `Instance` ou `game`, senão os testes param de rodar.
2. Todo lugar é alcançável **a pé, sem pular**. Escadas têm degraus de 1 stud.
3. Vãos, galerias, passarelas e poços têm guarda-corpo.
4. Enfeite usa `Props.box` ou `Kit.decor`, para não prender personagem nem barrar feitiço.
5. O terreno do Roblox avança cerca de 2 studs além do que se preenche. O chão é preenchido até y = -2 para aparecer em y = 0; a água fica em y = 0.
6. Toda decisão de jogo (mana, cooldown, pontos) é validada no servidor. O cliente só pede.
7. Nomes, personagens, brasões e plantas **originais**. Copiar Harry Potter pode fazer o Roblox remover o jogo.
8. O Rojo só sincroniza os scripts de `src/`. Propriedades do lugar mudadas no Studio ficam apenas no arquivo do lugar.

Para criar uma região nova: módulo em `regions/`, incluir na lista `AREAS` de `WorldService.lua` e nas listas de `tests/regions.test.luau` e `tests/trim.test.luau`.

## 4. Plano

Faça na ordem. As fases 4 e 5 são **propostas**: ajuste antes de construir.

### Fase 1 — Fechar o que não foi conferido

Rodar no Studio e marcar no [plano de testes](PLANO_DE_TESTES.md):

- [ ] Morrer e reaparecer no medalhão do pátio (o ponto de nascimento ficou invisível e sem colisão); o uniforme e a varinha voltam.
- [ ] Andar com teclado e câmera livre, em especial escadas sob o piso, passagem secreta e escada do Observatório.
- [ ] Refazer a pé, depois do acabamento: andares de cima, subsolo, escadas das torres e picos.
- [ ] Salvamento (seção 8), com **Enable Studio Access to API Services** ligado.
- [ ] Dois jogadores (seção 9 e item 6.7).
- [ ] Nadar no lago e voltar à margem; usar o caldeirão das ruínas.

**Pronto quando:** as seções 1 a 10 estiverem marcadas, sem erro vermelho no Output.

### Fase 2 — Celular (antes de publicar)

O acabamento quase dobrou as peças (de 12.100 para 21.900). Última contagem: castelo 11.247 peças e 226 luzes; regiões 3.320 e 30; natureza 6.807 e 1.

- [ ] Salvar o lugar no Roblox como **privado** e abrir num celular de verdade. O emulador do Studio mostra a tela, não o desempenho.
- [ ] Anotar quadros por segundo no pátio, Salão Principal, vila, bosque e no alto do Observatório.

Se ficar ruim, cortar nesta ordem, medindo a cada passo:

1. Vegetação: reduzir as quantidades em `meadow`, `hedges` e `shore` (`Flora.lua`).
2. Luzes: diminuir alcance e quantidade, principalmente nos corredores.
3. Sombras: `CastShadow = false` nas peças pequenas de enfeite.
4. Conferir `Workspace.StreamingEnabled` no Studio. Se ligar o carregamento por partes, testar nascimento, livros, professores e inimigos de novo.
5. Janelas: usar menos divisões (`Trim.window`); há cerca de 1.300 peças de grade.

**Pronto quando:** o celular de referência ficar jogável (sugestão: 30 quadros por segundo ou mais nos cinco pontos).

### Fase 3 — Visual (feito no código em 03/12/2026; falta conferir no Studio)

| # | Problema | Onde mexer | Ideia | Feito em 03/12/2026 |
|---|---|---|---|---|
| 1 | Rampas dos picos parecem um muro grande | `regions/Peaks.lua`, `regions/WildsDecor.lua` | Rochas encostadas nas laterais, vãos ou arcos sob as rampas | ✅ Degraus finos (1,4) sobre pilares espaçados com vão entre eles, patamares em laje sobre pilares, contrafortes também no lado norte e pedregulhos dos dois lados. Testes travam degrau maciço e vão entre pilares; a rota a pé aos picos continua passando |
| 2 | Montanhas ao longe lisas e arredondadas | `NatureBuilder.lua` | Cristas pontudas, mais camadas de rocha e neve | ✅ Camadas (base, ombro, corpo estreito, neve e pico em bloco escalonado) e um anel mais perto (820–900 studs), sem invadir floresta nem trilhas. Só terreno, sem peças novas — mas as chamadas de terreno subiram (144 → ~504): observar o tempo de inicialização no Studio |
| 3 | Interiores muito alaranjados | lâmpadas nos `*Decor.lua`; `Ambience.lua` | Luz mais neutra nos corredores, quente só em lareiras e velas | ✅ Nova cor `Props.LAMP` neutra só nas lanternas de corredores/salas (`UpperDecor`, `GroundsDecor`, `Decor`, dormitórios em `TowersDecor`); velas, lustres e lareiras continuam quentes. Tint global um pouco menos laranja. Quantidade de luzes não mudou (só a cor) |
| 4 | Campo ralo em alguns trechos | `Flora.lua` | Manchas agrupadas em vez de pontos espalhados (cuidado com a Fase 2) | ✅ Nova `Scatter.clusterSpots` (Luau puro, com teste): mesmos totais de arbustos/flores, mas em manchas. Pedras seguem espalhadas |
| 5 | Placas do lago muito próximas | `regions/WatersDecor.lua` ("Lago Espelhado"), `castle/CellarDecor.lua` ("Ancoradouro do Lago") | Afastar ou juntar numa placa só | ✅ Afastadas: "Lago Espelhado" foi para a ponta sul do píer principal (~95 studs da "Ancoradouro", antes 33). A "Ancoradouro" ficou na saída da passagem |
| 6 | Câmera apertada na escada do Observatório | `castle/Towers.lua` (escada em espiral) | Alargar o vão | ✅ Pilar central de 12 → 8 studs em x e lances oeste/leste de 7 → 9 studs. Norte/sul ficaram em 7 para manter corrida de 12 e degrau com 1,2 de profundidade (alargar tudo deixava o degrau com 0,8 e a cabeça batendo na laje do terraço). Teste trava o vão largo; a rota Salão → terraço continua passando |

Experimento opcional (não feito): no modo de edição do Studio, trocar `Lighting.LightingStyle` para **Realistic**. Dá sombras melhores, pode pesar no celular, e fica salvo só no lugar.

**Pronto quando:** fotos do mesmo ângulo antes e depois mostrarem a melhora (as atuais estão em `docs/imagens/visual-*.jpg`) — falta a conferência no Studio (Fase 1) e as fotos.

### Fase 4 — Dar uso ao mundo: aulas e missões

Ficou adiada em favor do visual. Proposta em partes pequenas, cada uma jogável:

1. **Missões de visita.** `src/shared/Quests.lua` (Luau puro: lista de missões, passos, recompensa) e `tests/quests.test.luau` conferindo que todo destino existe na planta. `src/server/QuestService.lua` valida o progresso. Exemplo: "fale com Aurélia Venn, leia o tomo na Grande Escadaria".
2. **Aulas.** Cada professor ensina um exercício na própria sala (acertar alvos, repetir uma sequência de feitiços, preparar uma poção). Recompensa em pontos.
3. **Salvar o progresso** das missões em `SaveService.lua`, sem apagar os dados que já existem.
4. **Interface:** objetivo atual no canto da tela (`SpellClient.client.lua` ou um script novo em `src/client/`).

**Pronto quando:** um jogador novo consegue completar uma missão do começo ao fim, sair, voltar e o progresso continuar.

### Fase 5 — Mais jogo

- Gastar pontos nas lojas da vila (varinhas, cores de veste, poções). Precisa de lojistas.
- Placar entre as quatro Ordens.
- Inimigos com animação e que contornem obstáculos (`PathfindingService`) em `EnemyService.lua`.
- `Repelo` como projétil; movimento dos projéteis mais suave no cliente.
- Barcos que navegam no lago.
- Feitiços novos ligados às salas (Runas, Encantamentos).
- Som ambiente e música (usar apenas áudio com direito de uso no Roblox).

### Fase 6 — Publicar

- [ ] Fases 1 e 2 concluídas.
- [ ] Revisar textos e placas: nada de nomes ou símbolos de outras obras. Rever também o nome "Harryblox" se ele aparecer como título público do jogo, porque remete à franquia.
- [ ] Preencher o questionário de maturidade do Roblox, criar ícone e imagens do jogo.
- [ ] Testar o salvamento no jogo publicado, ainda privado.
- [ ] Só então tornar público.

## 5. Pedido inicial para colar no Cursor

```text
Responda em português. Leia README.md, docs/PROXIMOS_PASSOS.md e docs/PLANO_DE_TESTES.md.
Vamos trabalhar na Fase <número>, item <item>.

Antes de mudar código, explique o que vai fazer e quais arquivos vai tocar.
Siga as "Regras que não podem quebrar" da seção 3.
Para lógica em Luau puro, escreva o teste primeiro, veja falhar e depois implemente.
No fim, rode os testes, diga o resultado e liste o que eu preciso conferir no Studio.
Não diga que algo visual funciona sem eu ter conferido.
Faça um commit por mudança pronta.
```
