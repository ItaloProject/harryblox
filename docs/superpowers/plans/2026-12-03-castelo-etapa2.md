# Castelo, etapa 2: plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Execução nesta sessão (sem subagentes). Steps use checkbox (`- [ ]`) syntax.

**Goal:** Biblioteca de dois andares, salas de Feitiços e de Runas, corredores ligando tudo e os três primeiros professores, que respondem com falas.

**Architecture:** O que bloqueia passagem continua em `castle/Layout` (Luau puro, testado fora do Studio). Enfeites das alas novas ficam em `castle/Wings`. Os professores são dados puros em `shared/Teachers`, montados por `TeacherService`.

**Spec:** `docs/superpowers/specs/2026-12-03-castelo-design.md`. Sem git: não há commits.

## Global Constraints

- x = leste, z = sul. Pisos: térreo 0.6, 1º andar 22.6. Laje 1.5.
- Corredores com pelo menos 14 de largura; portas com pelo menos 10 x 14.
- Degraus de no máximo 1 stud. Todo ambiente alcançável sem pular.
- Nomes e design originais, sem modelos ou imagens enviados à conta.
- Falas dos professores: no máximo 160 caracteres cada.

## Medidas

- Alas: paredes norte (z -130) e sul (z -40) de x ±57 a ±176, espessura 4. Oeste até 44.6; leste até 21.1.
- Corredores: interior x -73..-57 e 57..73, z -128..-42. Parede interna em x ±74, espessura 2.
- Portas do térreo: saguão→corredores em z -114 (10 x 14); pátio→corredores em x ±65 na parede z -40 (10 x 14); corredor→biblioteca em z -85 (12 x 14); corredor→Feitiços em z -107 e →Runas em z -63 (10 x 14).
- Portas do 1º andar (só oeste): saguão→galeria oeste em z -114; galeria→mezanino em z -119 (10 x 14). Piso da galeria: x -73..-57 em 22.6.
- Biblioteca: interior x -176..-75, z -128..-42. Mezanino em 22.6: norte z -128..-112 e sul z -58..-42 (x -150..-75); Seção Reservada x -176..-150, z -128..-42, atrás de grade em x -150 com vãos em z -119 e z -50. Escada x -90→-123, z -68..-58, e patamar x -133..-123. Guarda-corpos nas bordas.
- Feitiços: x 75..176, z -128..-86, estrado x 158..176. Runas: x 75..176, z -84..-42, estrado x 160..176.
- Professores: Venn (172, 1.6, -107), Monteluz (172, 1.6, -63), Pena (-92, 0.6, -98).

## Review Focus

- Sair do saguão, do pátio e do mezanino sem pular nem cair (testes de rota).
- Borda de mezanino sem guarda-corpo (teste de bordas nos quatro lados abertos).
- Professor ou móvel tapando uma porta (testes de rota passam pelas portas).
- Fala longa cortada na tela do celular (limite de 160 caracteres e caixa com quebra de linha).
- Torres da fachada tapando as portas novas do pátio (conferir no Studio: as torres são enfeites sólidos).

### Task 1: Planta das alas

**Files:** Modify `src/server/castle/Layout.lua`, `tests/castle.test.luau`.

**Produces:** `plan.shelves: {{ box, faces: {"minX"|"maxX"|"minZ"|"maxZ"} }}`; `plan.anchors.teachers: { venn|monteluz|pena = { x, y, z, lookX, lookZ } }`; estilos novos `shelf`, `desk`, `grille`, `runestone`.

- [ ] Testes: rotas saguão→biblioteca, pátio→corredores, biblioteca→mezanino→seção reservada→galeria oeste→1º andar do saguão, saguão→Feitiços, corredor→Runas, biblioteca→Pena; bordas do mezanino; âncoras dos professores apoiadas e livres.
- [ ] Rodar `bash tests/run.sh`: falha. Implementar. Rodar: passa.

### Task 2: Professores (dados)

**Files:** Create `src/shared/Teachers.lua`, `tests/teachers.test.luau`.

**Produces:** `Teachers.List = {{ id, name, subject, robe, trim, hair: {r,g,b}, lines: {string} }}`; `Teachers.line(teacher, times: number): string` (volta à primeira depois da última).

- [ ] Teste: cada professor tem âncora na planta e vice-versa; 3 falas ou mais, cada uma com até 160 caracteres; `line` dá a volta.
- [ ] Rodar: falha. Implementar. Rodar: passa.

### Task 3: Montagem, enfeites e conversa

**Files:** Create `src/server/castle/Props.lua`, `src/server/castle/Wings.lua`, `src/server/TeacherService.lua`; modify `Decor.lua`, `CastleBuilder.lua`, `WorldService.lua`, `src/shared/Remotes.lua`, `src/client/SpellClient.client.lua`.

**Produces:** `CastleBuilder.Build(folder)` devolve também `teachers`; `TeacherService.Spawn(folder, position: Vector3, lookAt: Vector3, teacher)`; `Remotes.Dialogue` (servidor → cliente: nome, fala).

- [ ] `Props`: peças de enfeite comuns (saídas de `Decor`).
- [ ] `Decor`: tirar as portas "em obras"; torres da fachada passam a nascer sobre os telhados das alas.
- [ ] `Wings`: livros nas estantes, mesas, tapetes, lustres, janelas, quadros, placas das portas, telhados.
- [ ] `TeacherService`: figura parada, placa com nome, aviso "Conversar" (segurar E), uma fala por vez por jogador.
- [ ] Cliente: caixa de fala com quebra de linha, some após 7 s.
- [ ] `luau-compile`, testes e `rojo build` sem erros.

### Task 4: Studio e documentação

- [ ] Play: 0 erros; percorrer rotas; conversar com os três professores; contar peças e quadros por segundo; imagens.
- [ ] Atualizar `README.md` e `docs/PLANO_DE_TESTES.md`.
