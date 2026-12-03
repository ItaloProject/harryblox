# Passagem para o Cursor — Harryblox

Estado em **03/12/2026**, fim da sessão no Claude Code. Responda em português.

Leia também: [README](../README.md), [próximos passos antigos](PROXIMOS_PASSOS.md) (regras que não podem quebrar, seção 3), [plano de testes](PLANO_DE_TESTES.md) e os desenhos em `docs/superpowers/specs/`.

## Onde paramos

Tudo está no GitHub (`master`, repositório privado `ItaloProject/harryblox`).

| Entrega | Código | Visto no jogo |
|---|---|---|
| Controles de toque (botões de feitiço, toque para lançar) | pronto | ✅ celular |
| Acertos do "Lote A" (painéis, quadros, brasão) | pronto | parcial: cadeiras e uniforme |
| Túnel do castelo à Doceria (gruta, galeria sob a ponte, depósito) | pronto | ❌ falta andar nele |
| Portas, portão e assentos (`DoorService`, `SeatService`) | pronto | sentar ✅; falta ver porta abrindo |
| Fogo (gráficos, etapa 1: `FireKit`, `EffectsClient`) | pronto | ✅ o dono viu o fogo |
| Clima, parte 1 (`Weather`, `WeatherService`, `WeatherClient`) | pronto, **com correção ainda não publicada** | ❌ |
| Mapa do Aprendiz, parte 1 (`MapData`, `MapDraw`, `MapService`, `MapClient`) | pronto, **o dono não gostou do resultado** | ✅ abre no celular |

## Publicação pendente

O lugar de teste **Harryblox Celular** (privado, placeId `140718662585586`) está com a versão do commit `f9feb3a`. **Falta publicar** o commit seguinte, que traz:

- correção do clima: o cliente esperava o efeito `ColorCorrectionEffect` pelo nome (o nome padrão é `ColorCorrection`) e ficava parado;
- botão **Mapa** no canto superior direito.

Para publicar: no Studio, `rojo serve default.project.json`, conectar o plugin Rojo e **Alt+P**. No celular, fechar o Roblox e esperar uns 90 s para não cair no servidor antigo. Não sobrescrever as experiências "Harryblox" e "Harryblox Teste" sem o dono pedir.

## Prioridade 1: refazer a tela do mapa

Reclamação do dono: "o mapa não ficou legal". Problemas vistos no celular deitado (2400×1080):

- a planta fica **pequena**, com muito espaço vazio (limitada pela altura; os limites do castelo são 364×434);
- o botão **Varinha** da mochila aparece por cima da borda de baixo do painel;
- visual simples: linhas finas, pontos sem nome, pouca cara de pergaminho.

Ideias (confirmar com o dono antes): painel quase em tela cheia; planta com zoom e arrasto centrada no jogador; nomes dos lugares sobre a planta; salas preenchidas com cor; lista de destinos recolhível; esconder a mochila (`StarterGui:SetCoreGuiEnabled`) enquanto o mapa estiver aberto; conferir no computador se o botão no canto direito não bate no placar.

## Depois, na ordem combinada

1. **Mapa, parte 2:** rotas próprias testadas a pé, **luz-guia** e gestos de varinha por código (`2026-12-03-mapa-do-aprendiz-design.md`). A luz nunca passa por segredo não descoberto.
2. **Clima, parte 2:** regiões (bosque chove mais e tem neblina, névoa no lago, neve nos picos, estufas chovem menos) com transição suave (`2026-12-03-clima-por-dia-design.md`).
3. **Gráficos:** água e vento (jatos, respingos, folhas, estandartes), depois natureza (neblina, vaga-lumes) (`2026-12-03-graficos-e-clima-design.md`).
4. **Interações, etapa 2:** baús, candeiros que acendem com Lumen, alavancas, livros flutuantes.
5. **Mundo:** retrato que abre passagem, sala do espelho, sala que só aparece às vezes, torre das corujas, cabana do guarda, árvore brava e casa abandonada, câmara antiga, arena de voo, estação e trem. Nomes e desenhos sempre originais.
6. **Missões** (adiadas: o mundo vem primeiro).

## Pendências menores

- Áudios vazios em `src/shared/Effects.lua` (`fireplace`, `rain`, `thunder`): o dono escolhe na Caixa de ferramentas.
- Brasão do uniforme parece encostar na ponta da lapela.
- Almofadas das torres parecem bolas grandes.
- Terreno do túnel: a pintura dos caminhos invadia o teto; corrigido (`Map.PathDepth`), sem nova medição no Studio.
- Desempenho no celular nunca foi medido (o mundo cresceu: cerca de 400 peças do túnel, 360 de portas/assentos, 224 avisos de assento).
- Testes da Fase 1 (inimigos, poções, nado, salvamento, dois jogadores).

## Como trabalhar

```powershell
& "C:\Program Files\Git\bin\bash.exe" tests/run.sh
```

```powershell
& "$HOME\tools\rojo\rojo.exe" serve default.project.json
```

- Neste PC: projeto em `C:\harryblox`, Rojo 7.4.1 e Luau em `~\tools\`. `git push` usa a conta `ItaloProject` (configurado no `.git/config`).
- Um commit por mudança pronta, com push.
- Lógica nova em Luau puro: teste primeiro (`tests/*.test.luau`).
- Testes não cobrem tela nem efeitos: o que for visual só está conferido depois de visto no jogo.
- O dono está na empresa: **não controlar o Studio na tela dele sem pedir**.

## Pedido para colar no Cursor

```text
Responda em português. Leia docs/PASSAGEM_PARA_CURSOR.md e o README.
Vamos refazer a tela do Mapa do Aprendiz (Prioridade 1).
Antes de mudar código, mostre como a nova tela vai ficar e quais arquivos vai tocar.
No fim, rode os testes e diga o que preciso conferir no celular.
```
