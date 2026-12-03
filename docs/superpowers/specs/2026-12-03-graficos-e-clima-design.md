# Gráficos e clima (desenho para aprovação)

Data: 03/12/2026

## Intenção

Fogo, água, vento, luz e fenômenos naturais convincentes. Hoje as lareiras são bolas coloridas paradas e não há partículas.

## Objetivos

- Fogo com labareda, fumaça, brasas e luz que tremula.
- Clima que varia sozinho e é igual para todos os jogadores.
- Água, vento e natureza com movimento.
- Continuar jogável no celular.

## Fora desta etapa

Ciclo de dia e noite; clima que afete o jogo (frio, dano, feitiços); texturas ou modelos enviados à conta.

## Etapas (cada uma publicável)

| Etapa | O que entra |
|---|---|
| 1. Fogo | Lareiras do castelo, torres e estalagem; velas; caldeirões; poeira de brasa |
| 2. Clima | Céu limpo → nublado → chuva → tempestade → limpo; chuva só ao ar livre; relâmpago com clarão |
| 3. Água e vento | Jatos e respingos nas fontes; ondas e névoa no lago; folhas caindo; estandartes balançando; vento que acompanha o clima |
| 4. Natureza | Neve nos picos, neblina e vaga-lumes no bosque |

Tempos sugeridos do ciclo: limpo 5 min, nublado 1,5 min, chuva 2,5 min, tempestade 1,5 min. Relâmpago a cada 8 a 20 segundos.

## Como construir

| Opção | Prós | Contras |
|---|---|---|
| **B. Servidor decide o clima, cada aparelho desenha (escolhida)** | Todos veem o mesmo tempo; efeitos leves na rede; dá para reduzir no celular | Mais código no cliente |
| A. Servidor desenha tudo | Simples | Pesa na rede e não se ajusta por aparelho |
| C. Cada aparelho decide sozinho | Muito simples | Um vê chuva e outro sol |

## Regras que valem

- A sequência do clima é Luau puro, com testes.
- Só texturas de partícula que já vêm no Roblox.
- No celular: menos partículas e chuva mais rala.
- Dentro de construções não chove.

## Som

Trovão, chuva e estalo de lareira precisam de áudio da biblioteca do Roblox. O código fica pronto com os números de áudio num único arquivo; enquanto estiverem vazios, os efeitos ficam mudos.

## Como conferir

- Testes: a sequência e os tempos do clima; cada lareira recebe fogo; limites de partículas.
- Fora do Studio: contagem de peças e emissores.
- No jogo: aparência, chuva dentro de casa e desempenho no celular.

## Fica a cargo de quem constrói

Cores, tamanhos e taxas das partículas, intensidade das luzes.
