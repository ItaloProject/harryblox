# Clima, parte 1 (dias, noite, chuva e relâmpago): plano de construção

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (nesta sessão, autorizada pelo dono do projeto).

**Spec:** `docs/superpowers/specs/2026-12-03-clima-por-dia-design.md`

**Architecture:** `shared/Weather.lua` (Luau puro) calcula relógio, tipo de cada dia e condições a partir de uma semente e do tempo decorrido. `server/WeatherService.lua` só publica a semente, o início e os relâmpagos; `client/WeatherClient.client.lua` desenha céu, chuva, clarão e o aviso.

## Global Constraints

- Dia de 1440 s: amanhecer 120 (5,5h–7h), dia 720 (7h–17h), entardecer 180 (17h–19h), noite 420 (19h–5,5h). A partida começa às 7h.
- Nunca três dias iguais, no máximo três sem chuva, nunca duas tempestades seguidas.
- Relâmpago a cada 8 a 20 s. Chuva só ao ar livre; no toque, mais rala.
- Só o que já vem no Roblox; áudio em `Effects.Sounds`, vazio.

## Review Focus

- Salto brusco de céu ou chuva na virada do dia.
- Noite escura demais para jogar.
- Chuva dentro de casa ou no subsolo.
- Jogador que entra no meio do dia vendo outro tempo.
- Aviso cobrindo mensagens ou placar.

## Tarefas

1. [ ] `tests/weather.test.luau` falhando.
2. [ ] `shared/Weather.lua`.
3. [ ] `server/WeatherService.lua`, `client/WeatherClient.client.lua`, ligar em `Main.server.lua`; áudios em `Effects`.
4. [ ] Testes, compilação, execução simulada; README.
