# Castelo, etapa 4: Torres das Ordens e Observatório

**Spec:** `docs/superpowers/specs/2026-12-03-castelo-design.md`
**Execução:** nesta sessão, com testes da planta antes do código.

## Objetivo

Quatro torres habitáveis (uma por Ordem) e o Observatório, alcançáveis a pé sem pular, e as passarelas do 2º andar.

## Medidas

| Item | x | z | Observação |
|---|---|---|---|
| Torre do Sol (noroeste) | -180..-134 | -270..-224 | porta leste em z -235 |
| Torre da Maré (nordeste) | 134..180 | -270..-224 | espelho |
| Torre do Bosque (sudoeste) | -180..-134 | 72..118 | porta leste em z 95 |
| Torre da Brasa (sudeste) | 134..180 | 72..118 | espelho |
| Observatório (torre) | -15..15 | -280..-250 | terraço em y 102,6 |
| Astronomia e Mapas Celestes | ±15..±45 | -280..-250 | piso em y 2,6 |
| Passarelas | ±60..±74 | do 2º andar às torres | y 44,6, cobertas |

- Cada torre: salão comunal no térreo, dois andares de dormitórios, escada em vai e volta encostada na parede de fora, teto em y 66,6.
- Observatório: escada em espiral quadrada (10 lances de 10 studs) em volta de um pilar; entrada por duas portas atrás da mesa dos mestres.
- Muralha interrompida onde ficam as torres.
- Acesso a pé às torres do norte: porta nova no claustro (x -99) e na despensa (x 106).
- Ordem do aprendiz: a mesma da cor das vestes; aparece no placar.

## Tarefas

1. `tests/orders.test.luau` e `src/shared/Orders.lua`; placar mostra a Ordem.
2. `tests/castle.test.luau` (rotas, salas fechadas, bordas) e `src/server/castle/Towers.lua`; ajustes em `Layout.lua` e `Grounds.lua`.
3. `src/server/castle/TowersDecor.lua`; ajustes em `Decor.lua`, `UpperDecor.lua`, `GroundsDecor.lua`.
4. Teste no Studio, imagens, README e plano de testes.

## Pontos de atenção na revisão

- Cair pelos vãos das escadas das torres, do terraço e pelas bordas das passarelas.
- Cabeça batendo na laje no último lance de cada escada.
- Ameias ou telhados antigos aparecendo dentro das salas novas.
- Quantidade de luzes (celular).
