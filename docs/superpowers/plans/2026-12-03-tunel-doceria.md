# Túnel até a Doceria: plano de construção

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (execução nesta sessão, autorizada pelo dono do projeto).

**Goal:** caminho secreto, a pé, do vestíbulo do subsolo à Doces do Candeeiro.

**Architecture:** o trecho dentro da área do castelo (até z 150) é planta do subsolo (`castle/Cellar.lua`); dali em diante é uma região (`regions/Tunnel.lua`), porque o teste do mapa proíbe peças de região dentro do castelo. Enfeites em `CellarDecor.lua` e `regions/TunnelDecor.lua`.

**Tech Stack:** Luau puro nas plantas; testes com `bash tests/run.sh`.

**Spec:** `docs/superpowers/specs/2026-12-03-tunel-doceria-design.md`

## Global Constraints

- Piso -21,4 e teto -10,4 (iguais a `Cellar.Floor` e `Cellar.PassageTop`); paredes de 2.
- Tudo a pé, sem pular; enfeites não colidem; plantas sem tipos do Roblox.
- Terreno retirado em caixas na grade de 4, com folga atrás das paredes.
- Menos de 600 peças a mais.

## Review Focus

- Fresta em parede ou teto deixando o personagem cair fora do mapa.
- Vão da escada no depósito sem guarda-corpo.
- Caminho pintado ou piso da superfície aberto sobre o poço da escada.
- Escada do desfiladeiro, leito e ponte bloqueados pela galeria.
- Porta nova da Doceria tapada pela vitrine.

## Medidas

| Trecho | Interior (x; z) | Onde |
|---|---|---|
| Entrada (vão de 10 na parede sul do vestíbulo) | 42..54; -74..-60 | Cellar |
| Cotovelo | -6..56; -60..-48 | Cellar |
| Sob o pátio | -6..6; -48..150 | Cellar |
| Gruta e nicho | -18..18; 152..200 e -28..-18; 170..178 | Tunnel |
| Até o desfiladeiro | -6..6; 200..280 | Tunnel |
| Galeria (3 janelas de cada lado, com vidro) | -6..6; 280..340 | Tunnel |
| Sob a vila | -6..6; 340..467 | Tunnel |
| Cotovelo leste | -6..63; 467..479 | Tunnel |
| Escada (22 degraus, pé em z 479, topo em z 505) | 53..63 | Tunnel |
| Depósito (por fora) | 50..66; 478..522, piso 0,6 | Tunnel |
| Porta Doceria → depósito | parede leste, centro z 515, largura 7 | Village |

## Tarefas

### 1. Testes do caminho (falhando)
- [ ] `tests/tunnel.test.luau`: vestíbulo (48, -90) → Doceria (40, 515, altura 0,6) e volta; gruta → nicho; nenhuma queda saindo de lado em qualquer ponto do caminho; janelas barram; `Gorge.Gallery` bate com as alturas do túnel; túnel usa as mesmas alturas do subsolo.
- [ ] Incluir `Tunnel` nas listas de áreas de `regions.test.luau` e `trim.test.luau`.
- [ ] `bash tests/run.sh`: falha por não existir o módulo.

### 2. Planta
- [ ] `Cellar.lua`: vão na parede sul do vestíbulo, `secretWay(ctx)` com piso, paredes, teto e terreno retirado de z 112 a 152.
- [ ] `regions/Tunnel.lua`: `Tunnel.build(ctx)`, `Tunnel.Floor`, `Tunnel.Top`, `Tunnel.Windows` (centros z das janelas).
- [ ] `regions/Gorge.lua`: `Gorge.Gallery = { bottom = -23, top = -8.8 }`; pilares divididos nessa faixa.
- [ ] `regions/Village.lua`: porta `back` na Doceria; vitrine só até z 509.
- [ ] `WorldService.lua`: `"Tunnel"` na lista de áreas.
- [ ] `bash tests/run.sh`: tudo passa.

### 3. Enfeites
- [ ] `CellarDecor.lua`: barris falsos na entrada e lanternas no trecho do castelo.
- [ ] `regions/TunnelDecor.lua` (`apply(parent)`): lanternas, cristais, baú no nicho, grades nas janelas, depósito com caixas, potes e telhado; chamada em `RegionBuilder.lua`; pote da vitrine encurtado em `VillageDecor.lua`.

### 4. Conferência
- [ ] Testes; contagem de peças e imagem pelo simulador; registrar no README.
