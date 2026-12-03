# Castelo, etapa 1: plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Execução nesta sessão (sem subagentes). Steps use checkbox (`- [ ]`) syntax.

**Goal:** Mapa de 2048 studs com o castelo novo: muralhas, torres externas, portão, pátio, Grande Escadaria (térreo, 1º e 2º andar) e Salão Principal, todos percorríveis a pé.

**Architecture:** A geometria que bloqueia passagem é descrita em módulos Luau puros (sem tipos do Roblox), testados fora do Studio. `CastleBuilder` converte as peças em Parts; `Decor` acrescenta enfeites.

**Tech Stack:** Luau, Rojo 7.4.1, `C:/Users/ytalo/tools/luau/luau.exe` para testes.

**Spec:** `docs/superpowers/specs/2026-12-03-castelo-design.md` (aprovada em 03/12/2026). O projeto não é um repositório git: não há commits.

## Global Constraints

- x = leste, z = sul. Castelo em x -180..180, z -280..135.
- Pisos: térreo 0.6, 1º andar 22.6, 2º andar 44.6.
- Corredores com pelo menos 14 de largura; portas com pelo menos 10 x 14.
- Escadas com degraus de no máximo 1 stud. Todo ambiente alcançável sem pular.
- Design e nomes originais. Sem modelos ou imagens enviados à conta.

## Review Focus

- Jogador sobe até o 2º andar sem pular nem bater a cabeça (teste de rota).
- Vão ou degrau alto no caminho do nascimento ao salão (teste de rota).
- Livro e caldeirões novos ficam apoiados num piso, fora de paredes (teste de âncoras).
- Espreitadores não perseguem ninguém dentro do castelo (conferir no Studio).
- Progresso salvo antes continua valendo (nada muda em `SaveService`).

### Task 1: Geometria pura

**Files:** Create `src/server/castle/Geometry.lua`, `tests/geometry.test.luau`.

**Interfaces — Produces:**
- `Box = { minX, maxX, minY, maxY, minZ, maxZ }`
- `Geometry.box(minX, maxX, minY, maxY, minZ, maxZ): Box`
- `Geometry.wall(spec: { axis: "x"|"z", from, to, at, thickness, base, height, openings: {{ center, width, height, sill: number? }}? }): {Box}` (`axis` = direção em que a parede corre; `at` = linha central)
- `Geometry.stairs(spec: { axis: "x"|"z", crossMin, crossMax, from, to, fromY, toY, thickness: number? }): {Box}` (`from`/`to` ao longo de `axis`; sem `thickness`, degraus maciços desde `fromY`)

- [ ] Teste: parede sem vãos = 1 caixa; porta central = 3 caixas (dois lados e verga) e nada dentro do vão; janela com `sill` = 4 caixas; escada de 22 de altura = 22 degraus, subida ≤ 1, sem frestas, topo final = `toY`; escada descendo ao longo do eixo (`to < from`) funciona.
- [ ] Rodar `luau.exe tests/geometry.test.luau`: falha.
- [ ] Implementar. Rodar de novo: passa.

### Task 2: Planta do castelo

**Files:** Create `src/server/castle/Layout.lua`, `tests/walk.luau`, `tests/castle.test.luau`.

**Interfaces — Consumes:** `Geometry`. **Produces:**
- `Layout.build(Geometry): { pieces: {Piece}, anchors: Anchors }`
- `Piece = { name: string, style: string, box: Box }` (todas bloqueiam passagem). Estilos: `floor`, `wall`, `innerWall`, `planks`, `stone`, `rail`, `wood`, `ceiling`.
- `Anchors = { ignisBook = {x,y,z}, cauldrons = {{x,y,z}} }`
- `Walk.check(pieces, start: {x,y,z}, waypoints: {{x,z}}): (boolean, string, number)` — anda em passos de 0,5; sobe/desce no máximo 1,2; exige espaço livre de 2 x 5,7 acima de 1,3 do piso; devolve a altura final.

Medidas:
- Piso: x -180..180, z -250..120, topo 0.6. Ponte: x -12..12, z 120..150.
- Muralha externa: altura 30, espessura 4; vão do portão ao sul x -12..12, altura 20.
- Saguão: interior x -53..53, z -128..-42; paredes até 66.6; porta sul e porta para o salão com 16 x 18.
- Escada 1 (oeste e leste, |x| 39..53): de z -56 (0.6) a z -100 (22.6), maciça.
- 1º andar: faixa norte z -128..-100, laje 1.5.
- Escada 2 (|x| 25..39): de z -100 (22.6) a z -56 (44.6), laje 1.5.
- 2º andar: faixa sul z -56..-42, laje 1.5.
- Guarda-corpos (altura 3.5) nas bordas das faixas em x -25..25.
- Salão Principal: interior x -53..53, z -246..-132; paredes até 44.6; estrado ao norte em 2 degraus; 4 mesas em x ±16 e ±36, z -216..-150.
- Âncoras: livro `{40, 44.7, -49}`; caldeirões `{60, 0.7, 40}`, `{68, 0.7, 60}`.

- [ ] Teste de rota: nascimento (0, 78) → (16, 50) → (16, 0) → (0, -20) → (0, -60) → salão (0, -135) → (0, -222); e (0,-20) → (0,-50) → (-46,-50) → (-46,-104) → (-32,-104) → (-32,-50) → (40,-49), terminando em y 44.6. Âncoras apoiadas e livres.
- [ ] Rodar: falha. Implementar `Walk` e `Layout`. Rodar: passa.

### Task 3: Montagem no Roblox

**Files:** Rewrite `src/server/CastleBuilder.lua`; create `src/server/castle/Decor.lua`.

**Interfaces — Produces:** `CastleBuilder.Build(folder): Anchors`; `Decor.apply(folder)`.

- [ ] `CastleBuilder`: tabela de estilos (cor e material) e uma Part por peça.
- [ ] `Decor`: torres externas (cantos (±155,-245) e (±155,90), raio 22, altura 90; Observatório (0,-268), raio 16, altura 125), ameias, janelas, portas fechadas das alas com placa "em obras", fonte em (0, 30), arcadas em x ±90, estandartes das quatro Ordens, velas flutuantes, lustres, telhados.
- [ ] `luau-compile` e `rojo build`: sem erros.

### Task 4: Mapa maior

**Files:** Modify `src/shared/Config.lua`, `src/server/NatureBuilder.lua`, `src/server/WorldService.lua`.

- [ ] Config: `Size = 2048`; `SpawnPosition = (0, 0.8, 78)`; `SafeZone = x -182..182, z -284..124`; `Lake = (400, 0, 160), raio 100`; `Clearing = (-420, 0, 80)`; florestas `x -760..-260, z -520..520` e `x -240..500, z -640..-380`; `TreeCount = 380`; `Enemy.Count = 18`.
- [ ] Livros: Ignis usa `Anchor = "ignisBook"`; Glacio `(351, 1, 160)`; Repelo `(-420, 0.1, 80)`. Caldeirões externos `(268, 0, 176)` e `(-406, 0, 94)`; os do pátio vêm das âncoras.
- [ ] Natureza: caminhos portão (0,150) → (0,190) → (150,205) → (278,160) e (0,190) → (-160,205) → (-300,140) → ruínas; chão em blocos de 1024; 72 montanhas a 940..1000, raio 80..170; rocha e vão sob x -184..184, z -288..152; píer e placas calculados a partir de `Lake` e `Clearing`.
- [ ] Compilar, testar, construir.

### Task 5: Teste no Studio

- [ ] Play: 0 erros no servidor; personagem nasce no pátio.
- [ ] Percorrer a rota até o salão e o 2º andar com o personagem; ler o livro; beber de um caldeirão.
- [ ] Ruínas e píer: livros legíveis; inimigos fora, nenhum persegue dentro.
- [ ] Contar peças e medir quadros por segundo; tirar imagens para o usuário.

### Task 6: Documentação

- [ ] Atualizar `README.md` e `docs/PLANO_DE_TESTES.md`; registrar o que foi e o que não foi testado.
