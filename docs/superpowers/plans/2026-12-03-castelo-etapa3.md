# Castelo, etapa 3: plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Execução nesta sessão (sem subagentes). Steps use checkbox (`- [ ]`) syntax.

**Goal:** Andares de cima das alas, Gabinete da Direção, enfermaria, sala dos professores e quartos, salão de duelos, cozinhas, claustro e mais três personagens.

**Architecture:** `castle/Layout` continua sendo a planta (Luau puro) e passa a receber áreas: `Layout.build(G, areas)`, onde cada área é um módulo com `build(ctx)`. Áreas novas: `castle/Grounds` (claustro, cozinhas, blocos do pátio) e `castle/Upper` (andares de cima). Enfeites em `castle/GroundsDecor` e `castle/UpperDecor`.

**Spec:** `docs/superpowers/specs/2026-12-03-castelo-design.md`. Sem git: não há commits.

## Global Constraints

- Térreo 0.6, 1º andar 22.6, 2º andar 44.6, topo das alas 66.6. Laje 1.5.
- Corredores com pelo menos 14 de largura; portas com pelo menos 10 x 14; degraus de até 1 stud.
- Todo ambiente alcançável sem pular e fechado (paredes e teto), menos pátio e jardim do claustro.
- Nomes e design originais. Falas de até 160 caracteres.

## Medidas

- Alas: paredes em três faixas (térreo, 1º, 2º). Fechamento sobre a muralha em x ±177.
- Saguão: portas nas paredes x ±55: térreo e 1º em z -114; 2º em z -49.
- 1º leste: História (z -128..-86) e Criaturas (z -84..-42), x 75..176.
- 2º oeste: Gabinete da Direção (z -128..-86) e Sala dos Troféus (z -84..-42), x -176..-75. 2º leste: Sala de Encantamentos, x 75..176.
- Claustro: x -140..-57, z -215..-132, passeio coberto de 14. Cozinha x 57..112 e despensa x 113..140, z -215..-132; Galeria dos Fundadores em cima.
- Sala dos professores x -176..-96, z -38..9; enfermaria z 11..58; quartos no 1º andar, com escada dentro da sala.
- Salão de duelos x 96..176, z -38..58, teto 30.6.
- Portas novas: Salão Principal→claustro e →cozinha em z -185; corredores→claustro e →cozinha em x ±65 (z -130); pátio→professores z -16, →enfermaria z 32, →duelos z 16.
- Personagens: Celeste (-171, 45.6, -107), Caio (166, 0.6, 16), Dalva (-112, 0.6, 24).

## Review Focus

- Parede ou teto faltando em sala nova ou antiga (teste de fechamento).
- Buraco da escada dos quartos sem guarda-corpo (teste de bordas).
- Sala sem caminho a pé (testes de rota para cada ambiente).
- Janela de fachada aparecendo dentro de sala nova (conferir no Studio).
- Desempenho com o dobro de interiores (medir no Studio).

### Task 1: Planta

- [ ] Testes de rota, fechamento, bordas e lugares dos personagens. Rodar: falha. Implementar. Rodar: passa.

### Task 2: Personagens e enfeites

- [ ] Três entradas em `shared/Teachers` (teste existente). `GroundsDecor`, `UpperDecor`, placas e fachadas. Compilar, testar, construir.

### Task 3: Studio e documentação

- [ ] Play: 0 erros; percorrer rotas; conversar; conferir runas; peças e quadros por segundo; imagens. Documentar.
