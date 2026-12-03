# Dias, noites e clima por região (desenho para aprovação)

Data: 03/12/2026. Substitui a etapa 2 de `2026-12-03-graficos-e-clima-design.md`.

## Intenção

Um clima que dê vida ao mundo: cada dia é diferente e cada região tem seu jeito.

## Objetivos

- Dia do jogo de 24 minutos, com amanhecer, dia, entardecer e noite.
- Seis tipos de dia, bem misturados.
- Regiões com mais ou menos chuva, neblina e neve.
- Todos os jogadores no mesmo servidor veem o mesmo tempo.

## Fora desta etapa

Clima que afete o jogo (frio, dano, feitiços, inimigos), estações do ano, calendário real.

## O dia

| Momento | Duração | Relógio do céu |
|---|---|---|
| Amanhecer | 2 min | 5h30 às 7h |
| Dia | 12 min | 7h às 17h |
| Entardecer | 3 min | 17h às 19h |
| Noite | 7 min | 19h às 5h30 |

Noite clara o bastante para jogar; lanternas, janelas, velas e fogueiras ganham destaque. A partida começa de manhã.

## Tipos de dia

| Tipo | Como é | Chance |
|---|---|---|
| Sol forte | Céu aberto, luz intensa, calor no ar | 20% |
| Limpo | Algumas nuvens | 25% |
| Nublado | Céu fechado, sem chuva | 20% |
| Pancadas | Alterna sol e chuva várias vezes | 18% |
| Chuva o dia todo | Chuva contínua e neblina | 12% |
| Tempestade | Chuva forte, vento, relâmpagos e trovões | 5% |

Mistura garantida: nunca três dias iguais seguidos, no máximo três dias sem chuva, e nunca duas tempestades seguidas.

## Regiões

| Região | Característica |
|---|---|
| Castelo e vila | O clima do dia |
| Bosque Sussurrante | Chuva mais forte e frequente; neblina |
| Lago Espelhado | Névoa, mais densa ao amanhecer |
| Picos de Geada | Neve no lugar da chuva; nevasca nas tempestades |
| Estufas e hortas | Menos chuva e mais sol |

Ao cruzar de uma região para outra, o tempo muda aos poucos. Dentro de construções e no subsolo não chove nem neva.

## Na tela

Um aviso pequeno no canto, como "Dia 3 · Pancadas de chuva", e uma mensagem quando o dia vira.

## Como construir

| Opção | Prós | Contras |
|---|---|---|
| **Servidor decide dia, hora e tipo; cada aparelho desenha conforme a região (escolhida)** | Todos veem o mesmo; cada região tem seu clima; leve na rede | Mais código no cliente |
| Servidor desenha tudo | Simples | O céu seria igual no mapa inteiro |
| Cada aparelho decide sozinho | Muito simples | Um vê chuva e outro sol |

A sequência dos dias, o relógio e as regiões são Luau puro, com testes. Chuva, neve e neblina usam só o que já vem no Roblox; no celular, mais ralas.

## Som

Chuva e trovão ficam mudos até serem escolhidos áudios da biblioteca do Roblox.

## Entrega em duas partes

1. Dia e noite, tipos de dia, chuva, relâmpago e aviso na tela.
2. Regiões: neblina, neve nos picos e ajustes por área.

## Como conferir

- Testes: sequência e mistura dos dias, relógio, perfil de cada região e transições.
- No jogo: luzes à noite, chuva dentro de casa, desempenho no celular.

## Fica a cargo de quem constrói

Cores do céu, intensidades, taxas de partículas e tamanho das transições.
