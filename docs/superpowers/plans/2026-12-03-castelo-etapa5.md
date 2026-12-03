# Etapa 5: Subsolo

> Execução: nesta sessão (superpowers:executing-plans), com TDD na planta. Sem git: backup em `backup-antes-etapa5`.

**Goal:** Laboratório de Poções (com o Prof. Bento Corvalho), depósito de ingredientes, adega, sala trancada e passagem secreta até o ancoradouro do lago.

**Architecture:** `castle/Cellar.lua` (Luau puro) descreve tudo o que bloqueia passagem, os vãos no piso térreo e o terreno a retirar; `castle/CellarDecor.lua` põe os enfeites; `CastleBuilder` retira o terreno.

**Spec:** `docs/superpowers/specs/2026-12-03-castelo-design.md`

## Global Constraints

- Subsolo em y -22 (piso: topo em -21,4); degraus de no máximo 1 stud.
- Corredores com pelo menos 14 de largura; portas de 10 x 14.
- Todo ambiente se alcança a pé, sem pular; a sala trancada não abre.
- Design e nomes originais.

## Planta

Interiores em studs (x leste, z sul), paredes por fora.

| Lugar | x | z |
|---|---|---|
| Vão da escada no saguão | 25..39 | -100..-76 |
| Vestíbulo do subsolo | 14..56 | -126..-76 |
| Corredor | 58..152 | -122..-106 |
| Laboratório de Poções | 58..124 | -104..-42 |
| Depósito de ingredientes | 126..170 | -104..-42 |
| Sala trancada | 92..118 | -144..-124 |
| Galeria para a adega | 124..138 | -148..-124 |
| Adega | 62..138 | -214..-150 |
| Vão da escada na despensa | 114..128 | -204..-178 |
| Passagem secreta, trecho leste (parede falsa na adega) | 138..208 | -196..-182 |
| Passagem secreta, trecho sul | 194..208 | -182..160 |
| Escada de saída, perto do píer | 208..234 | 146..160 |

A passagem fora do castelo tem 12 de altura, para ficar abaixo da grama.

## Review Focus

1. Cair nos vãos novos do térreo (saguão e despensa) ou no poço de saída: há guarda-corpo em todos os lados sem escada.
2. Enfeites do térreo (assoalho, tapetes) cobrindo os vãos das escadas.
3. Terreno aparecendo dentro da passagem, ou frestas abertas na grama em volta da saída.
4. Bater a cabeça nas escadas que passam sob o piso.
5. Luzes demais no celular.

## Task 1: piso com vãos

**Files:** `src/server/castle/Geometry.lua`, `tests/geometry.test.luau`

**Interfaces:** `Geometry.floor(rect, holes) -> {Box}`; `rect` e cada vão são `{ minX, maxX, minZ, maxZ }`, `rect` também com `minY, maxY`.

- [ ] Teste: sem vãos devolve uma caixa; com dois vãos, os centros dos vãos ficam livres, o resto fica coberto e nenhuma caixa é vazia.
- [ ] Ver falhar, implementar, ver passar (`bash tests/run.sh`).

## Task 2: planta do subsolo

**Files:** `src/server/castle/Cellar.lua` (novo), `Layout.lua`, `src/shared/Teachers.lua`, `tests/castle.test.luau`, `tests/teachers.test.luau`

**Interfaces:** `Cellar.build(ctx)`; `Cellar.Floor = -21.4`; `Cellar.Holes`; `ctx.hole(hole)` abre o piso térreo; `plan.carves` = caixas de terreno a retirar; `plan.anchors.cauldrons` passa a ser os dois do laboratório; `plan.anchors.teachers.corvalho`.

- [ ] Testes: rotas saguão→laboratório, corredor→depósito, laboratório→depósito, corredor→adega, despensa→adega, adega→saída do lago (ida e volta); sala trancada inacessível; guarda-corpos; salas fechadas; terreno retirado cobre a passagem e nada fica aberto na grama sem peça por cima; professor e caldeirões apoiados.
- [ ] Ver falhar, implementar, ver passar.

## Task 3: enfeites e ligação ao jogo

**Files:** `castle/CellarDecor.lua` (novo), `Decor.lua`, `GroundsDecor.lua`, `CastleBuilder.lua`, `NatureBuilder.lua`, `Config.lua` (comentário)

- [ ] Ligar a área à planta, retirar o terreno, abrir assoalhos e tapetes nos vãos, enfeitar.
- [ ] Testes, compilação, `rojo build` e nomes indefinidos limpos.

## Task 4: Studio e documentação

- [ ] Andar as rotas, falar com o professor, usar um caldeirão, ver imagens, medir peças, luzes, quadros por segundo e erros.
- [ ] README, plano de testes, registro de decisões.
