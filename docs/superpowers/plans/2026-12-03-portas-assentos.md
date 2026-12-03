# Portas, portão e assentos: plano de construção

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (nesta sessão, autorizada pelo dono do projeto).

**Goal:** passagens que abrem (automáticas, com aviso e trancada) e lugares onde sentar.

**Architecture:** a planta marca cada vão que ganha porta (`opening.leaf`), e as listas saem prontas em `plan.doors`. `Doors.lua` e `Seats.lua` são Luau puro; `DoorService` e `SeatService` criam as peças e decidem no servidor.

**Spec:** `docs/superpowers/specs/2026-12-03-portas-assentos-design.md`

## Global Constraints

- Porta aberta não colide; fechada barra passagem e feitiços; nunca fecha com jogador a menos de 6.
- Automática abre a 12; Espreitadores não abrem.
- Sentar só pelo aviso; pular levanta; um jogador por lugar.
- Menos de 400 peças a mais.

## Review Focus

- Porta marcada em vão que não existe, ou atravessando móvel quando fechada.
- Jogador preso: porta fechando em cima dele.
- Assento dentro de parede ou sem espaço para a cabeça.
- Banco virado de costas para a mesa.
- Aviso "Sentar" em lugar ocupado.

## Interfaces

- `plan.doors[i] = { axis = "x"|"z", center, at, width, height, base, thickness, kind = "auto"|"ask"|"locked", title }`
- `Doors.leaves(door) -> { { box, hinge = { x, z }, turn = 1|-1 } }` (uma folha até 11 de vão; duas acima)
- `Seats.list(pieces, chairs) -> { { x, y, z, dx, dz } }` (y = topo do assento; dx, dz = para onde olha)
- `Layout.greatHallChairs() -> { { x, y, z, facing = "px"|"nx" } }`

## Tarefas

1. [ ] `tests/interacoes.test.luau` falhando.
2. [ ] Marcar vãos em `Layout`, `Grounds`, `Towers`, `Cellar`, `Village`; registrar em `plan.doors` (`Layout` e `Map`); `Doors.lua`, `DoorService.lua`.
3. [ ] `Seats.lua`, `SeatService.lua`, `Layout.greatHallChairs` usado por `Decor`; ligar em `CastleBuilder` e `WorldService`.
4. [ ] Testes, compilação, contagem e imagem pelo simulador; README.
