# Planta do castelo e do mundo (aprovada em 03/12/2026)

Data: 03/12/2026

## Intenção

O foco agora é o mundo: um castelo-escola enorme, que o personagem percorre por dentro (andares, corredores, salas, professores, bibliotecas, cômodos, pátios), cercado por regiões e montanhas. O que se busca é imersão na exploração. Design e nomes são originais.

## Situação atual

- O castelo ocupa 148 x 148 studs, tem um só piso e três ambientes (salão principal, biblioteca, sala de poções).
- O mapa tem 1024 studs. Lago, floresta e ruínas estão em posições que o castelo novo ocuparia.
- Tudo é gerado por código no servidor (`CastleBuilder.lua`, `NatureBuilder.lua`).

## Objetivos

- Castelo de cerca de 360 x 400 studs (umas 6 vezes a área atual), com subsolo, térreo, 1º e 2º andar e cinco torres.
- Todo ambiente é alcançável a pé, sem precisar pular.
- Cada sala é reconhecível pela mobília e pela luz.
- Funciona em computador e celular.

## Fora desta etapa

Aulas, missões, uso dos pontos, professores com rotina ou voz, modelos e texturas enviados à conta.

Não queremos: salas vazias repetidas, corredores sem saída que confundem, queda de desempenho que impeça jogar, cópia de castelo, nomes ou personagens de outras obras.

## Como construir

| Opção | Prós | Contras |
|---|---|---|
| **A. Planta descrita em dados, montada por código (escolha proposta)** | Fica nos arquivos do projeto, fácil de mudar uma sala, igual em toda partida | Detalhe limitado a peças e terreno do Roblox |
| B. Construir à mão no Studio | Mais liberdade artística | Muito lento de fazer por controle de tela, fica só no arquivo do lugar |
| C. Modelos prontos da Toolbox | Rápido e detalhado | Podem trazer scripts maliciosos ou cópias protegidas, estilo desigual |

## Medidas

Em studs; x = leste, z = sul. Castelo em x -180..180 e z -280..135.

- Altura de andar: 22. Subsolo em y -22, térreo em 0, 1º em 22, 2º em 44.
- Corredores com pelo menos 14 de largura; portas de 10 x 14.
- Escadas em degraus de 1 stud.
- Torres das Ordens com cerca de 100 de altura; Observatório com cerca de 130.

## Térreo

| Ambiente | x | z |
|---|---|---|
| Observatório (torre) | -45..45 | -280..-250 |
| Salão Principal (pé-direito duplo) | -55..55 | -245..-135 |
| Claustro (jardim coberto) | -140..-65 | -215..-135 |
| Cozinhas e despensa | 65..140 | -215..-135 |
| Saguão da Grande Escadaria | -55..55 | -130..-40 |
| Biblioteca (dois andares) | -180..-65 | -130..-40 |
| Ala das salas de aula (Feitiços, Runas, corredor) | 65..180 | -130..-40 |
| Pátio de entrada (fonte, nascimento) | -90..90 | -35..110 |
| Sala dos professores | -180..-95 | -35..7 |
| Enfermaria | -180..-95 | 12..57 |
| Salão de duelos | 95..180 | -35..57 |
| Torres das Ordens (cantos) | ±130..±180 | -270..-220 e 60..110 |
| Portão e ponte | -20..20 | 112..135 |

## Outros andares

- **Subsolo:** Laboratório de Poções, depósito de ingredientes, adega, sala trancada, passagem secreta até o ancoradouro do lago.
- **1º andar:** mezanino da biblioteca e seção reservada, salas de História da Magia e de Criaturas, Galeria dos Fundadores, quartos dos professores.
- **2º andar:** Gabinete da Direção, Sala de Encantamentos, Sala dos Troféus, passarelas para as torres.
- **Torres das Ordens:** Sol (dourado), Maré (azul), Bosque (verde) e Brasa (vermelho). Cada uma com salão comunal e dois andares de dormitórios. A Ordem de cada aprendiz segue a cor que as vestes dele já recebem.
- **Observatório:** escada em espiral e terraço com luneta.

## Professores e funcionários

Personagens parados em suas salas, que respondem com falas ao segurar E.

| Nome | Função | Local |
|---|---|---|
| Diretora Celeste Âmbar | Direção | Gabinete, 2º andar |
| Prof. Aurélia Venn | Feitiços | Térreo, ala leste |
| Prof. Iara Monteluz | Runas | Térreo, ala leste |
| Prof. Bento Corvalho | Poções | Subsolo |
| Prof. Teodoro Sarça | Ervas e criaturas | Estufas |
| Mestre Caio Ferraz | Duelos | Salão de duelos |
| Otávio Pena | Biblioteca | Biblioteca |
| Dalva Rocha | Enfermaria | Enfermaria |

## Regiões

O mapa passa de 1024 para 2048 studs.

- **Vila do Candeeiro** (sul): lojas, casas e estrada até a ponte do castelo.
- **Desfiladeiro e Ponte Velha:** entre a vila e o portão.
- **Lago Espelhado** (leste, maior): ancoradouro e barcos.
- **Estufas e hortas** (sudoeste).
- **Bosque Sussurrante** (oeste): ruínas e Espreitadores.
- **Picos de Geada** (norte): trilha na montanha e caverna.

## Etapas

Cada etapa termina testada no Studio, com imagens.

1. Mapa maior, gerador de planta, muralhas, portão, pátio, Grande Escadaria e Salão Principal. Livros e caldeirões atuais ganham lugar provisório. Medição de desempenho.
2. Biblioteca, salas de aula, corredores e primeiros professores.
3. Andares de cima, Direção, enfermaria, sala dos professores, duelos, cozinhas e claustro.
4. Torres das Ordens e Observatório.
5. Subsolo.
6. Vila, ponte, lago, estufas, bosque e picos.

## Limites e riscos

- O visual será o de peças do Roblox: detalhado e iluminado, mas sem aparência de filme.
- Um castelo deste porte tem muitas peças. O desempenho em celular só será conhecido após a medição da etapa 1; se for ruim, reduzimos detalhe pequeno antes de reduzir salas.
- Os Espreitadores continuam andando em linha reta. A área do castelo segue protegida.

## Fica a cargo de quem constrói

Mobília, cores, posição exata de portas e janelas, divisão interna das alas e falas dos professores.
