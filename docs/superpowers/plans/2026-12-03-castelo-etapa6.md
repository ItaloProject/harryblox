# Etapa 6: vila, ponte, lago, estufas, bosque e picos

> Execução: nesta sessão (superpowers:executing-plans), com TDD na planta. Sem git: backup em `backup-antes-etapa6`.

**Goal:** As seis regiões em volta do castelo, todas alcançáveis a pé.

**Architecture:** `src/server/regions/` descreve em Luau puro o que bloqueia passagem, as operações de terreno e os caminhos (`Map.build(G)`); `RegionBuilder` converte em peças; `*Decor` enfeita; `NatureBuilder` aplica o terreno e os caminhos do mapa. O teste `tests/regions.test.luau` anda por castelo + regiões + um chão simulado com os mesmos buracos do terreno.

**Spec:** `docs/superpowers/specs/2026-12-03-castelo-design.md`

## Global Constraints

- Mapa de 2048; x = leste, z = sul.
- Todo ambiente é alcançável a pé, sem pular; degraus de no máximo 1 stud.
- Funciona em computador e celular: no máximo 40 luzes novas.
- Design e nomes originais.
- Prof. Teodoro Sarça (Ervas e criaturas) nas estufas.
- Terreno liso avança até 2 studs: carvas em múltiplos de 4, com folga.

## Planta

| Região | x | z | Conteúdo |
|---|---|---|---|
| Desfiladeiro | -260..260 | 280..340 | fundo em y -40, escada de volta na parede norte (x 40..110) |
| Ponte Velha | -9..9 | 272..348 | parapeitos e dois pilares |
| Vila do Candeeiro | -140..140 | 380..600 | rua, praça, 4 lojas, estalagem, casas fechadas |
| Lago Espelhado | centro (430, 160), raio 140 | | píer 266..346, ancoradouro, casa de barcos, barcos |
| Estufas e hortas | -330..-186 | 214..272 | duas estufas, canteiros, Prof. Sarça |
| Bosque Sussurrante | em volta de (-420, 80) | | arco antigo, torre caída, poço |
| Picos de Geada | -140..140 | -880..-700 | duas rampas de escada, saliência e caverna em y 36 |

## Review Focus

1. Cair no desfiladeiro e não ter como sair.
2. Terreno refazendo o desfiladeiro (caminho pintado por cima) ou engolindo escadas, portas e a caverna.
3. Árvores ou Espreitadores dentro da vila, das estufas, da torre ou das trilhas.
4. Cair das escadas e da saliência dos picos ou da Ponte Velha.
5. Peças e luzes demais no celular.

## Task 1: mapa, desfiladeiro e Ponte Velha

**Files:** `regions/Map.lua`, `regions/Gorge.lua`, `tests/regions.test.luau`

**Interfaces:** `Map.build(G) -> plan` com `pieces`, `terrain` (lista de `{ kind, material, ... }`, aplicada na ordem), `paths` (lista de listas de `{ x, z }`), `holes` (retângulos sem chão), `safeZones`, `noTrees`, `anchors = { teachers, books, cauldrons }`.

- [ ] Testes: rota do portão até o outro lado da ponte; fundo do desfiladeiro até o chão pela escada; parapeitos; carvas em múltiplos de 4; leito acima da carva; nenhum caminho sobre buraco.
- [ ] Ver falhar, implementar, ver passar.

## Task 2: Vila do Candeeiro

**Files:** `regions/Village.lua`

- [ ] Testes: da ponte para dentro das cinco construções abertas; casas fechadas não deixam entrar; vila dentro de zona segura.
- [ ] Ver falhar, implementar, ver passar.

## Task 3: lago, ancoradouro e estufas

**Files:** `regions/Lakeside.lua`, `regions/Gardens.lua`, `src/shared/Teachers.lua`, `tests/teachers.test.luau`

- [ ] Testes: saída da passagem ao fim do píer e à casa de barcos; livro Glacio apoiado no píer; do portão às duas estufas; Sarça com chão e espaço livre; sem árvores e zona segura nas estufas.
- [ ] Ver falhar, implementar, ver passar.

## Task 4: bosque e picos

**Files:** `regions/Woods.lua`, `regions/Peaks.lua`

- [ ] Testes: caminho até o círculo de runas e para dentro da torre caída; do bosque até o fundo da caverna; lados das escadas e da saliência protegidos; caverna carvada com folga.
- [ ] Ver falhar, implementar, ver passar.

## Task 5: construir no jogo

**Files:** `RegionBuilder.lua`, `regions/VillageDecor.lua`, `regions/WildsDecor.lua`, `regions/WatersDecor.lua`, `NatureBuilder.lua`, `WorldService.lua`, `EnemyService.lua`, `Config.lua`

- [ ] Ligar peças, terreno, caminhos, árvores, zonas seguras, professor, livro e caldeirões; enfeitar.
- [ ] Testes, compilação, `rojo build` e nomes indefinidos limpos.

## Task 6: Studio e documentação

- [ ] Andar as rotas, falar com o professor, ler o livro do píer, ver imagens, medir peças, luzes, quadros por segundo e erros, procurar terreno dentro das construções.
- [ ] README, plano de testes, registro de decisões.
