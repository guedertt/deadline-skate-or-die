# Tabela de força

Gerada por `ferramentas/qa/tabela_de_forca.gd` com o código real do jogo (não edite à mão). Cada número é a mediana
de 9 corridas sorteadas. Montagem **fraca** = cartas ao acaso; **média** = metade das cartas pensando em dano;
**boa** = sempre a melhor carta de dano. Golpes contados sem combo, sem crítico e sem poderes.

<!-- depois -->
## Depois (v6.3), dificuldade Quebrada

Nível do jogador mediano (começo / meio / chefe / depois do Sufoco):

| Fase | Começo | Meio | Chefe | Depois | Três cartas em |
|---|---|---|---|---|---|
| 1. A Pista Velha | 1 | 9 | 14 | 18 | 36 s |
| 2. Pizzaria 24h | 1 | 12 | 16 | 19 | 28 s |
| 3. Metrô Linha Final | 1 | 14 | 19 | 21 | 20 s |
| 4. Glub Park | 1 | 15 | 19 | 21 | 19 s |
| 5. Usina Nuclear | 1 | 15 | 19 | 22 | 12 s |
| 6. Marco Zero | 1 | 16 | 20 | 22 | 12 s |

Manobras fáceis (Shove-it) para derrubar cada zumbi, por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 3 · **3** · 3 | 2 · **2** · 2 | 3 · **3** · 3 | — | — | 16 · **16** · 16 |
| 1. A Pista Velha | meio | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **3** · 3 | — | — | 13 · **11** · 11 |
| 1. A Pista Velha | fim | 2,1 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | — | — | 12 · **9** · 8 |
| 2. Pizzaria 24h | começo | 1,4 | 3 · **3** · 2 | 2 · **2** · 2 | 4 · **3** · 3 | 5 · **3** · 3 | — | 20 · **14** · 13 |
| 2. Pizzaria 24h | meio | 2,3 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | — | 13 · **10** · 9 |
| 2. Pizzaria 24h | fim | 2,9 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | — | 12 · **8** · 8 |
| 3. Metrô Linha Final | começo | 1,6 | 4 · **3** · 3 | 2 · **2** · 2 | 5 · **3** · 3 | 5 · **3** · 3 | 15 · **9** · 9 | 22 · **14** · 14 |
| 3. Metrô Linha Final | meio | 2,7 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 6 | 14 · **9** · 8 |
| 3. Metrô Linha Final | fim | 3,4 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 5 | 13 · **8** · 7 |
| 4. Glub Park | começo | 1,6 | 4 · **3** · 3 | 3 · **2** · 2 | 5 · **3** · 3 | 6 · **4** · 4 | 16 · **10** · 10 | 23 · **15** · 15 |
| 4. Glub Park | meio | 2,8 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **3** · 2 | 10 · **7** · 6 | 14 · **10** · 9 |
| 4. Glub Park | fim | 3,4 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 10 · **6** · 6 | 14 · **9** · 8 |
| 5. Usina Nuclear | começo | 1,6 | 4 · **3** · 3 | 3 · **2** · 2 | 5 · **3** · 3 | 6 · **4** · 4 | 17 · **11** · 11 | 25 · **16** · 16 |
| 5. Usina Nuclear | meio | 2,8 | 3 · **2** · 2 | 2 · **1** · 1 | 4 · **2** · 2 | 5 · **3** · 2 | 12 · **7** · 6 | 18 · **10** · 8 |
| 5. Usina Nuclear | fim | 3,8 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 11 · **6** · 6 | 15 · **9** · 9 |
| 6. Marco Zero | começo | 1,6 | 4 · **3** · 3 | 3 · **2** · 2 | 5 · **4** · 4 | 6 · **4** · 4 | 18 · **11** · 11 | 26 · **16** · 16 |
| 6. Marco Zero | meio | 3,2 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **3** · 3 | 11 · **7** · 7 | 16 · **10** · 10 |
| 6. Marco Zero | fim | 3,5 | 3 · **2** · 2 | 2 · **1** · 1 | 4 · **2** · 2 | 4 · **3** · 3 | 12 · **7** · 7 | 16 · **10** · 9 |

Manobras médias (Kickflip, no meio da onda), por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 2 · **2** · 2 | 1 · **1** · 1 | 2 · **2** · 2 | — | — | 9 · **9** · 9 |
| 1. A Pista Velha | meio | 1,6 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 2 | — | — | 8 · **6** · 6 |
| 1. A Pista Velha | fim | 2,1 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | — | — | 7 · **5** · 5 |
| 2. Pizzaria 24h | começo | 1,4 | 2 · **2** · 2 | 1 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | — | 11 · **8** · 7 |
| 2. Pizzaria 24h | meio | 2,3 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | — | 7 · **6** · 5 |
| 2. Pizzaria 24h | fim | 2,9 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **1** · 1 | — | 7 · **5** · 4 |
| 3. Metrô Linha Final | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 8 · **5** · 5 | 13 · **8** · 8 |
| 3. Metrô Linha Final | meio | 2,7 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 5 · **4** · 3 | 8 · **5** · 5 |
| 3. Metrô Linha Final | fim | 3,4 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **1** · 1 | 5 · **3** · 3 | 8 · **5** · 4 |
| 4. Glub Park | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 6 | 13 · **8** · 8 |
| 4. Glub Park | meio | 2,8 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 2 | 6 · **4** · 4 | 8 · **6** · 5 |
| 4. Glub Park | fim | 3,4 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 6 · **4** · 3 | 8 · **5** · 5 |
| 5. Usina Nuclear | começo | 1,6 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 9 · **6** · 6 | 14 · **9** · 9 |
| 5. Usina Nuclear | meio | 2,8 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 1 | 3 · **2** · 2 | 7 · **4** · 4 | 10 · **6** · 5 |
| 5. Usina Nuclear | fim | 3,8 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 2 | 6 · **4** · 4 | 9 · **5** · 5 |
| 6. Marco Zero | começo | 1,6 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 10 · **6** · 6 | 15 · **9** · 9 |
| 6. Marco Zero | meio | 3,2 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 2 | 6 · **4** · 4 | 9 · **6** · 6 |
| 6. Marco Zero | fim | 3,5 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 1 | 3 · **2** · 2 | 7 · **4** · 4 | 9 · **6** · 5 |

Segundos para derrubar o minichefe:

| Quem | Vida | Fraca | Média | Boa |
|---|---|---|---|---|
| O Açougueiro (A Pista Velha) | 3800 | 37 s | **36 s** | 27 s |
| O Inchado (Pizzaria 24h) | 8000 | 64 s | **34 s** | 28 s |
| Brutamontes (Metrô Linha Final) | 11400 | 82 s | **42 s** | 33 s |
| O Salva-Vidas (Glub Park) | 11880 | 79 s | **40 s** | 34 s |
| O Vulto (Usina Nuclear) | 13440 | 91 s | **44 s** | 34 s |
| Brutamontes (Marco Zero) | 14820 | 109 s | **44 s** | 39 s |

Segundos para derrubar o chefe da fase:

| Quem | Vida | Fraca | Média | Boa |
|---|---|---|---|---|
| O Zelador (A Pista Velha) | 13600 | 107 s | **87 s** | 62 s |
| Rei do Trânsito (Pizzaria 24h) | 27680 | 170 s | **96 s** | 69 s |
| Mãe do Metrô (Metrô Linha Final) | 39800 | 199 s | **105 s** | 79 s |
| O Glubão (Glub Park) | 40920 | 223 s | **111 s** | 91 s |
| A Prensa (Usina Nuclear) | 45600 | 259 s | **116 s** | 86 s |
| O Pro Morto (Marco Zero) | 45760 | 265 s | **113 s** | 96 s |

O pior caso para o chefe: jogador impecável, montagem boa, só o que tem de mais forte (segundos, com a casca grossa de `TetoDeDanoDoChefe`):

| Chefe | Só Lendárias | Lendárias e Malditas | Lendárias e corrimão turbinado |
|---|---|---|---|
| O Zelador | 79 s | 80 s | 85 s |
| Rei do Trânsito | 79 s | 80 s | 85 s |
| Mãe do Metrô | 79 s | 80 s | 85 s |
| O Glubão | 71 s | 72 s | 76 s |
| A Prensa | 79 s | 80 s | 85 s |
| O Pro Morto | 79 s | 80 s | 85 s |

## Depois (v6.3), dificuldade Rolê

Nível do jogador mediano (começo / meio / chefe / depois do Sufoco):

| Fase | Começo | Meio | Chefe | Depois | Três cartas em |
|---|---|---|---|---|---|
| 1. A Pista Velha | 1 | 9 | 14 | 17 | 45 s |
| 2. Pizzaria 24h | 1 | 11 | 16 | 19 | 34 s |
| 3. Metrô Linha Final | 1 | 14 | 18 | 21 | 24 s |
| 4. Glub Park | 1 | 14 | 19 | 21 | 22 s |
| 5. Usina Nuclear | 1 | 15 | 19 | 22 | 16 s |
| 6. Marco Zero | 1 | 15 | 20 | 22 | 15 s |

Manobras fáceis (Shove-it) para derrubar cada zumbi, por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 3 · **3** · 3 | 2 · **2** · 2 | 3 · **3** · 3 | — | — | 15 · **15** · 15 |
| 1. A Pista Velha | meio | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | — | — | 13 · **11** · 11 |
| 1. A Pista Velha | fim | 2,1 | 2 · **2** · 2 | 1 · **1** · 1 | 3 · **2** · 2 | — | — | 12 · **8** · 7 |
| 2. Pizzaria 24h | começo | 1,4 | 3 · **2** · 2 | 2 · **2** · 2 | 4 · **3** · 3 | 4 · **3** · 3 | — | 19 · **14** · 12 |
| 2. Pizzaria 24h | meio | 2,2 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | — | 12 · **9** · 8 |
| 2. Pizzaria 24h | fim | 2,9 | 2 · **2** · 1 | 1 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | — | 12 · **8** · 7 |
| 3. Metrô Linha Final | começo | 1,6 | 4 · **2** · 2 | 2 · **2** · 2 | 4 · **3** · 3 | 5 · **3** · 3 | 14 · **9** · 9 | 21 · **13** · 13 |
| 3. Metrô Linha Final | meio | 2,7 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 5 | 13 · **9** · 8 |
| 3. Metrô Linha Final | fim | 3,0 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 5 | 13 · **9** · 7 |
| 4. Glub Park | começo | 1,6 | 4 · **3** · 3 | 2 · **2** · 2 | 5 · **3** · 3 | 5 · **3** · 3 | 15 · **9** · 9 | 22 · **14** · 14 |
| 4. Glub Park | meio | 2,7 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 6 | 14 · **9** · 8 |
| 4. Glub Park | fim | 3,4 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 5 | 13 · **8** · 8 |
| 5. Usina Nuclear | começo | 1,6 | 4 · **3** · 3 | 2 · **2** · 2 | 5 · **3** · 3 | 6 · **4** · 4 | 16 · **10** · 10 | 23 · **15** · 15 |
| 5. Usina Nuclear | meio | 2,8 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **3** · 2 | 8 · **7** · 5 | 12 · **10** · 7 |
| 5. Usina Nuclear | fim | 3,1 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **3** · 2 | 9 · **7** · 5 | 12 · **10** · 7 |
| 6. Marco Zero | começo | 1,6 | 4 · **3** · 3 | 3 · **2** · 2 | 5 · **3** · 3 | 6 · **4** · 4 | 16 · **10** · 10 | 24 · **15** · 15 |
| 6. Marco Zero | meio | 3,1 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **3** · 3 | 10 · **6** · 6 | 15 · **9** · 9 |
| 6. Marco Zero | fim | 3,5 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **3** · 3 | 11 · **7** · 7 | 15 · **9** · 9 |

Manobras médias (Kickflip, no meio da onda), por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 2 · **2** · 2 | 1 · **1** · 1 | 2 · **2** · 2 | — | — | 8 · **8** · 8 |
| 1. A Pista Velha | meio | 1,6 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 2 | — | — | 7 · **6** · 6 |
| 1. A Pista Velha | fim | 2,1 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | — | — | 7 · **5** · 4 |
| 2. Pizzaria 24h | começo | 1,4 | 2 · **2** · 1 | 1 · **1** · 1 | 2 · **2** · 2 | 3 · **2** · 2 | — | 11 · **8** · 7 |
| 2. Pizzaria 24h | meio | 2,2 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | — | 7 · **5** · 5 |
| 2. Pizzaria 24h | fim | 2,9 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **1** · 1 | — | 7 · **5** · 4 |
| 3. Metrô Linha Final | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 8 · **5** · 5 | 12 · **8** · 8 |
| 3. Metrô Linha Final | meio | 2,7 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 5 · **4** · 3 | 7 · **5** · 5 |
| 3. Metrô Linha Final | fim | 3,0 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 5 · **4** · 3 | 7 · **5** · 4 |
| 4. Glub Park | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 8 · **5** · 5 | 13 · **8** · 8 |
| 4. Glub Park | meio | 2,7 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 5 · **4** · 3 | 8 · **5** · 5 |
| 4. Glub Park | fim | 3,4 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **1** · 1 | 5 · **3** · 3 | 8 · **5** · 4 |
| 5. Usina Nuclear | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 6 | 13 · **8** · 8 |
| 5. Usina Nuclear | meio | 2,8 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 5 · **4** · 3 | 7 · **6** · 4 |
| 5. Usina Nuclear | fim | 3,1 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 5 · **4** · 3 | 7 · **6** · 4 |
| 6. Marco Zero | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 6 | 14 · **9** · 9 |
| 6. Marco Zero | meio | 3,1 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 2 | 6 · **4** · 4 | 9 · **5** · 5 |
| 6. Marco Zero | fim | 3,5 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 2 | 6 · **4** · 4 | 9 · **5** · 5 |

Segundos para derrubar o minichefe:

| Quem | Vida | Fraca | Média | Boa |
|---|---|---|---|---|
| O Açougueiro (A Pista Velha) | 3420 | 33 s | **33 s** | 25 s |
| O Inchado (Pizzaria 24h) | 7200 | 58 s | **36 s** | 26 s |
| Brutamontes (Metrô Linha Final) | 10260 | 70 s | **38 s** | 33 s |
| O Salva-Vidas (Glub Park) | 10692 | 80 s | **41 s** | 32 s |
| O Vulto (Usina Nuclear) | 12096 | 75 s | **44 s** | 31 s |
| Brutamontes (Marco Zero) | 13338 | 89 s | **39 s** | 39 s |

Segundos para derrubar o chefe da fase:

| Quem | Vida | Fraca | Média | Boa |
|---|---|---|---|---|
| O Zelador (A Pista Velha) | 12240 | 96 s | **78 s** | 56 s |
| Rei do Trânsito (Pizzaria 24h) | 24912 | 162 s | **88 s** | 62 s |
| Mãe do Metrô (Metrô Linha Final) | 35820 | 212 s | **109 s** | 85 s |
| O Glubão (Glub Park) | 36828 | 210 s | **101 s** | 81 s |
| A Prensa (Usina Nuclear) | 41040 | 208 s | **118 s** | 80 s |
| O Pro Morto (Marco Zero) | 41184 | 233 s | **100 s** | 89 s |

O pior caso para o chefe: jogador impecável, montagem boa, só o que tem de mais forte (segundos, com a casca grossa de `TetoDeDanoDoChefe`):

| Chefe | Só Lendárias | Lendárias e Malditas | Lendárias e corrimão turbinado |
|---|---|---|---|
| O Zelador | 79 s | 80 s | 85 s |
| Rei do Trânsito | 79 s | 80 s | 85 s |
| Mãe do Metrô | 79 s | 80 s | 85 s |
| O Glubão | 71 s | 72 s | 76 s |
| A Prensa | 79 s | 80 s | 85 s |
| O Pro Morto | 79 s | 80 s | 85 s |

## Depois (v6.3), dificuldade Deadline

Nível do jogador mediano (começo / meio / chefe / depois do Sufoco):

| Fase | Começo | Meio | Chefe | Depois | Três cartas em |
|---|---|---|---|---|---|
| 1. A Pista Velha | 1 | 10 | 15 | 18 | 31 s |
| 2. Pizzaria 24h | 1 | 12 | 17 | 19 | 24 s |
| 3. Metrô Linha Final | 1 | 14 | 19 | 21 | 17 s |
| 4. Glub Park | 1 | 15 | 19 | 21 | 16 s |
| 5. Usina Nuclear | 1 | 15 | 19 | 22 | 11 s |
| 6. Marco Zero | 1 | 16 | 20 | 22 | 10 s |

Manobras fáceis (Shove-it) para derrubar cada zumbi, por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 3 · **3** · 3 | 2 · **2** · 2 | 4 · **4** · 4 | — | — | 17 · **17** · 17 |
| 1. A Pista Velha | meio | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | — | — | 13 · **11** · 10 |
| 1. A Pista Velha | fim | 2,2 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | — | — | 12 · **9** · 8 |
| 2. Pizzaria 24h | começo | 1,4 | 3 · **3** · 2 | 2 · **2** · 2 | 4 · **3** · 3 | 5 · **4** · 3 | — | 20 · **15** · 13 |
| 2. Pizzaria 24h | meio | 2,3 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **3** · 2 | — | 13 · **10** · 9 |
| 2. Pizzaria 24h | fim | 3,0 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | — | 12 · **8** · 8 |
| 3. Metrô Linha Final | começo | 1,6 | 4 · **3** · 3 | 2 · **2** · 2 | 5 · **3** · 3 | 5 · **4** · 4 | 15 · **10** · 10 | 23 · **14** · 14 |
| 3. Metrô Linha Final | meio | 2,7 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **3** · 2 | 10 · **7** · 6 | 14 · **10** · 9 |
| 3. Metrô Linha Final | fim | 3,4 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 10 · **6** · 5 | 14 · **8** · 8 |
| 4. Glub Park | começo | 1,6 | 4 · **3** · 3 | 3 · **2** · 2 | 5 · **3** · 3 | 6 · **4** · 4 | 16 · **10** · 10 | 24 · **15** · 15 |
| 4. Glub Park | meio | 2,8 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **3** · 2 | 10 · **7** · 6 | 15 · **10** · 9 |
| 4. Glub Park | fim | 3,4 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 10 · **6** · 6 | 15 · **9** · 8 |
| 5. Usina Nuclear | começo | 1,6 | 4 · **3** · 3 | 3 · **2** · 2 | 5 · **4** · 4 | 6 · **4** · 4 | 17 · **11** · 11 | 25 · **16** · 16 |
| 5. Usina Nuclear | meio | 2,8 | 3 · **2** · 2 | 2 · **1** · 1 | 4 · **2** · 2 | 5 · **3** · 2 | 13 · **7** · 6 | 18 · **10** · 9 |
| 5. Usina Nuclear | fim | 3,8 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 11 · **6** · 6 | 16 · **9** · 9 |
| 6. Marco Zero | começo | 1,6 | 4 · **3** · 3 | 3 · **2** · 2 | 6 · **4** · 4 | 6 · **4** · 4 | 18 · **12** · 12 | 26 · **17** · 17 |
| 6. Marco Zero | meio | 3,2 | 3 · **2** · 2 | 2 · **1** · 1 | 4 · **2** · 2 | 4 · **3** · 3 | 11 · **7** · 7 | 16 · **10** · 10 |
| 6. Marco Zero | fim | 3,5 | 3 · **2** · 2 | 2 · **1** · 1 | 4 · **2** · 2 | 4 · **3** · 3 | 12 · **7** · 7 | 17 · **10** · 9 |

Manobras médias (Kickflip, no meio da onda), por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 2 · **2** · 2 | 1 · **1** · 1 | 2 · **2** · 2 | — | — | 10 · **10** · 10 |
| 1. A Pista Velha | meio | 1,6 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 1 | — | — | 8 · **6** · 6 |
| 1. A Pista Velha | fim | 2,2 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | — | — | 7 · **5** · 5 |
| 2. Pizzaria 24h | começo | 1,4 | 2 · **2** · 2 | 1 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | — | 12 · **8** · 7 |
| 2. Pizzaria 24h | meio | 2,3 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 1 | 2 · **2** · 2 | — | 7 · **6** · 5 |
| 2. Pizzaria 24h | fim | 3,0 | 1 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **1** · 1 | — | 7 · **5** · 4 |
| 3. Metrô Linha Final | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 6 | 13 · **8** · 8 |
| 3. Metrô Linha Final | meio | 2,7 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 2 | 6 · **4** · 4 | 8 · **6** · 5 |
| 3. Metrô Linha Final | fim | 3,4 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 1 | 6 · **4** · 3 | 8 · **5** · 4 |
| 4. Glub Park | começo | 1,6 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 3 · **2** · 2 | 9 · **6** · 6 | 14 · **9** · 9 |
| 4. Glub Park | meio | 2,8 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 1 | 2 · **2** · 2 | 6 · **4** · 4 | 8 · **6** · 5 |
| 4. Glub Park | fim | 3,4 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 2 · **2** · 2 | 6 · **4** · 3 | 8 · **5** · 5 |
| 5. Usina Nuclear | começo | 1,6 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **2** · 2 | 10 · **6** · 6 | 14 · **9** · 9 |
| 5. Usina Nuclear | meio | 2,8 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 1 | 3 · **2** · 2 | 7 · **4** · 4 | 10 · **6** · 5 |
| 5. Usina Nuclear | fim | 3,8 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **1** · 1 | 3 · **2** · 2 | 6 · **4** · 4 | 9 · **5** · 5 |
| 6. Marco Zero | começo | 1,6 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **2** · 2 | 4 · **3** · 3 | 10 · **7** · 7 | 15 · **10** · 10 |
| 6. Marco Zero | meio | 3,2 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 2 | 3 · **2** · 2 | 7 · **4** · 4 | 9 · **6** · 6 |
| 6. Marco Zero | fim | 3,5 | 2 · **1** · 1 | 1 · **1** · 1 | 2 · **2** · 1 | 3 · **2** · 2 | 7 · **4** · 4 | 9 · **6** · 5 |

Segundos para derrubar o minichefe:

| Quem | Vida | Fraca | Média | Boa |
|---|---|---|---|---|
| O Açougueiro (A Pista Velha) | 3990 | 37 s | **36 s** | 27 s |
| O Inchado (Pizzaria 24h) | 8400 | 67 s | **35 s** | 29 s |
| Brutamontes (Metrô Linha Final) | 11970 | 86 s | **44 s** | 35 s |
| O Salva-Vidas (Glub Park) | 12474 | 83 s | **42 s** | 36 s |
| O Vulto (Usina Nuclear) | 14112 | 96 s | **46 s** | 36 s |
| Brutamontes (Marco Zero) | 15561 | 115 s | **46 s** | 41 s |

Segundos para derrubar o chefe da fase:

| Quem | Vida | Fraca | Média | Boa |
|---|---|---|---|---|
| O Zelador (A Pista Velha) | 14280 | 103 s | **87 s** | 63 s |
| Rei do Trânsito (Pizzaria 24h) | 29064 | 175 s | **95 s** | 69 s |
| Mãe do Metrô (Metrô Linha Final) | 41790 | 209 s | **111 s** | 83 s |
| O Glubão (Glub Park) | 42966 | 235 s | **117 s** | 95 s |
| A Prensa (Usina Nuclear) | 47880 | 272 s | **122 s** | 91 s |
| O Pro Morto (Marco Zero) | 48048 | 278 s | **119 s** | 101 s |

O pior caso para o chefe: jogador impecável, montagem boa, só o que tem de mais forte (segundos, com a casca grossa de `TetoDeDanoDoChefe`):

| Chefe | Só Lendárias | Lendárias e Malditas | Lendárias e corrimão turbinado |
|---|---|---|---|
| O Zelador | 79 s | 80 s | 85 s |
| Rei do Trânsito | 79 s | 80 s | 85 s |
| Mãe do Metrô | 79 s | 80 s | 85 s |
| O Glubão | 71 s | 72 s | 76 s |
| A Prensa | 79 s | 80 s | 85 s |
| O Pro Morto | 79 s | 80 s | 85 s |
<!-- fim depois -->

<!-- shapes -->
## Shapes com efeito

Uma partida inteira do robô bom na Pista Velha com cada um. O efeito para em 8% do dano do skatista.

| Shape | Raridade | Dano da peça | Vida | Vezes que o efeito agiu | Dano do efeito |
|---|---|---|---|---|---|
| Amplificador | ÉPICO | +4% | +0 | 82 | 0,0% |
| Aquário | ÉPICO | +0% | +12 | 26 | 0,0% |
| Asfalto Vivo | LENDÁRIO | +6% | +0 | 36 | 0,7% |
| Boca do Inferno | MALDITO | +8% | -10 | 7 | 0,5% |
| Caixão | LENDÁRIO | +3% | +30 | 78 | 4,0% |
| Freezer | ÉPICO | +0% | +20 | 734 | 0,0% |
| Shape Glub Premiado | LENDÁRIO | +5% | +0 | 31 | 0,0% |
| Glub Pura | LENDÁRIO | +0% | +0 | 93 | 0,0% |
| Lava | ÉPICO | +5% | +0 | 28 | 0,1% |
| O Prazo | MALDITO | +0% | -8 | 3 | 0,5% |
| TV de Tubo | ÉPICO | +0% | +0 | 32 | 0,0% |
<!-- fim shapes -->

<!-- fitas -->
## Efeito próprio das manobras (6.2)

O robô bom em 3 partidas (fases 1, 3 e 6). O efeito de cada manobra para em 8% do que ela feriu; quem não aparece com dano só empurra, puxa, prende ou ajuda o skatista. O dano da manobra conta o golpe inteiro, mesmo quando o zumbi morre com muito menos; por isso a parte do efeito parece menor do que se sente, principalmente nas últimas fases.

| Manobra | O que o efeito faz | Dano da manobra | Dano do efeito |
|---|---|---|---|
| 900 do Apocalipse | O chão fica em brasa por 1,5 s. | 2688936 | 0,0% |
| Bigspin Flip | O giro largo deixa três zumbis zonzos. | 1562794 | 0,0% |
| Bode Flip | Chifre no chão: joga cinco zumbis para cima. | 1093051 | 0,0% |
| Boneless | O pé no chão levanta o zumbi mais perto. | 11543 | 0,0% |
| 50-50 Grind | As faíscas do truck pegam o zumbi mais perto. | 11305 | 0,0% |
| Frontside Shove-it | Puxa o zumbi mais longe para dentro da onda. | 20381 | 0,0% |
| Ghetto Bird | A sombra do pássaro bate meio segundo depois. | 1667201 | 0,1% |
| Hardflip | Atravessa o primeiro zumbi e acerta o de trás. | 214514 | 0,0% |
| Heelflip | O calcanhar empurra quem está na frente. | 33414 | 0,0% |
| Heelflip Duplo | Os dois calcanhares riscam uma linha na frente. | 382643 | 0,0% |
| Impossible | Enrola o skate e prende um zumbi por 0,5 s. | 32275 | 0,0% |
| Inward Heelflip | Vira para dentro: puxa três que estavam longe. | 1181906 | 0,0% |
| Kickflip | Uma faísca pula para mais um zumbi. | 39147 | 0,2% |
| Kickflip Duplo | Bate de novo no mesmo zumbi. | 395141 | 0,1% |
| Kickflip Triplo | Bate mais duas vezes no mesmo zumbi. | 1978624 | 0,0% |
| Laser Flip | Um risco reto corta quem estiver na linha. | 1334365 | 0,1% |
| Nosegrind | O nariz abre o trilho: empurra quem está na frente. | 12880 | 0,0% |
| 180 Ollie | De costas para o perigo: 0,25 s sem levar dano. | 102772 | 0,0% |
| 360 Ollie | O vento do giro leva todo mundo de lado. | 461274 | 0,0% |
| Pop Shove-it | Deixa três zumbis lerdos por 1 s. | 29528 | 0,0% |
| Shove-it | O shape varre: quem está em volta sai girando. | 25036 | 0,0% |
| 360 Shove-it | A onda volta: bate fraquinho outra vez. | 617054 | 0,0% |
| Smith Grind | O truck torto risca e deixa lerdo quem está perto. | 22720 | 0,0% |
| 360 Flip | Segura o combo: +0,6 s para emendar a próxima. | 1312536 | 0,0% |
| Varial Heelflip | Abre caminho: joga os da frente para os lados. | 148469 | 0,0% |
| Varial Kickflip | Puxa os zumbis um pouco para o meio. | 326871 | 0,0% |
<!-- fim fitas -->

<!-- antes -->
## Antes (v5, medida em 22/12/2026)

Nível do jogador mediano (começo / meio / chefe / depois do Sufoco):

| Fase | Começo | Meio | Chefe | Depois |
|---|---|---|---|---|
| 1. A Pista Velha | 1 | 8 | 13 | 17 |
| 2. Pizzaria 24h | 17 | 19 | 20 | 23 |
| 3. Metrô Linha Final | 23 | 24 | 25 | 27 |
| 4. Glub Park | 27 | 28 | 29 | 30 |
| 5. Usina Nuclear | 30 | 31 | 32 | 33 |
| 6. Marco Zero | 33 | 33 | 34 | 35 |

Manobras fáceis (Shove-it) para derrubar cada zumbi, por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 3 · **3** · 3 | 2 · **2** · 2 | 3 · **3** · 3 | — | — | 16 · **16** · 16 |
| 1. A Pista Velha | meio | 1,1 | 4 · **3** · 3 | 2 · **2** · 2 | 4 · **4** · 4 | — | — | 21 · **18** · 18 |
| 1. A Pista Velha | fim | 1,2 | 4 · **3** · 3 | 3 · **2** · 2 | 5 · **4** · 4 | — | — | 25 · **20** · 20 |
| 2. Pizzaria 24h | começo | 1,2 | 4 · **3** · 3 | 2 · **2** · 2 | 5 · **4** · 4 | 5 · **4** · 4 | — | 22 · **20** · 18 |
| 2. Pizzaria 24h | meio | 1,2 | 5 · **4** · 4 | 3 · **3** · 2 | 6 · **5** · 4 | 6 · **6** · 5 | — | 28 · **26** · 22 |
| 2. Pizzaria 24h | fim | 1,2 | 6 · **5** · 4 | 3 · **3** · 3 | 7 · **6** · 5 | 7 · **7** · 6 | — | 35 · **31** · 26 |
| 3. Metrô Linha Final | começo | 1,4 | 5 · **4** · 4 | 3 · **3** · 2 | 6 · **5** · 5 | 7 · **6** · 5 | 19 · **16** · 14 | 32 · **26** · 22 |
| 3. Metrô Linha Final | meio | 1,4 | 6 · **6** · 5 | 4 · **4** · 3 | 8 · **7** · 6 | 8 · **7** · 6 | 23 · **21** · 18 | 39 · **35** · 30 |
| 3. Metrô Linha Final | fim | 1,4 | 8 · **7** · 6 | 5 · **4** · 4 | 9 · **9** · 7 | 10 · **9** · 8 | 29 · **26** · 23 | 48 · **44** · 38 |
| 4. Glub Park | começo | 1,5 | 6 · **5** · 4 | 3 · **3** · 2 | 7 · **6** · 5 | 7 · **6** · 5 | 20 · **17** · 14 | 34 · **29** · 23 |
| 4. Glub Park | meio | 1,5 | 7 · **6** · 5 | 5 · **4** · 3 | 9 · **8** · 6 | 10 · **8** · 7 | 28 · **23** · 19 | 46 · **39** · 31 |
| 4. Glub Park | fim | 1,5 | 9 · **8** · 6 | 6 · **5** · 4 | 11 · **10** · 8 | 12 · **10** · 8 | 35 · **29** · 24 | 58 · **49** · 40 |
| 5. Usina Nuclear | começo | 1,5 | 6 · **5** · 4 | 4 · **3** · 3 | 8 · **7** · 5 | 8 · **7** · 5 | 23 · **20** · 15 | 39 · **33** · 25 |
| 5. Usina Nuclear | meio | 1,5 | 9 · **7** · 6 | 5 · **4** · 3 | 11 · **9** · 7 | 11 · **9** · 7 | 32 · **27** · 21 | 54 · **45** · 34 |
| 5. Usina Nuclear | fim | 1,5 | 11 · **9** · 7 | 6 · **6** · 4 | 13 · **11** · 9 | 14 · **12** · 9 | 41 · **35** · 26 | 69 · **58** · 44 |
| 6. Marco Zero | começo | 1,5 | 8 · **7** · 5 | 5 · **4** · 3 | 10 · **9** · 7 | 11 · **9** · 7 | 31 · **26** · 20 | 52 · **44** · 33 |
| 6. Marco Zero | meio | 1,5 | 12 · **10** · 7 | 7 · **6** · 5 | 14 · **12** · 9 | 15 · **13** · 10 | 44 · **37** · 28 | 74 · **62** · 47 |
| 6. Marco Zero | fim | 1,6 | 15 · **12** · 10 | 9 · **7** · 6 | 18 · **14** · 12 | 20 · **15** · 13 | 57 · **45** · 37 | 96 · **75** · 61 |

Manobras médias (Kickflip, no meio da onda), por montagem **fraca · média · boa**:

| Fase | Momento | Dano ×| Comum | Corredor | Bombado | Cuspidor | Mutante | Tanque |
|---|---|---|---|---|---|---|---|---|
| 1. A Pista Velha | começo | 1,0 | 2 · **2** · 2 | 1 · **1** · 1 | 2 · **2** · 2 | — | — | 9 · **9** · 9 |
| 1. A Pista Velha | meio | 1,1 | 2 · **2** · 2 | 1 · **1** · 1 | 3 · **2** · 2 | — | — | 12 · **10** · 10 |
| 1. A Pista Velha | fim | 1,2 | 3 · **2** · 2 | 2 · **1** · 1 | 3 · **3** · 3 | — | — | 14 · **11** · 11 |
| 2. Pizzaria 24h | começo | 1,2 | 2 · **2** · 2 | 2 · **1** · 1 | 3 · **3** · 2 | 3 · **3** · 2 | — | 12 · **11** · 10 |
| 2. Pizzaria 24h | meio | 1,2 | 3 · **3** · 2 | 2 · **2** · 2 | 3 · **3** · 3 | 4 · **3** · 3 | — | 16 · **14** · 12 |
| 2. Pizzaria 24h | fim | 1,2 | 3 · **3** · 3 | 2 · **2** · 2 | 4 · **4** · 3 | 4 · **4** · 3 | — | 20 · **18** · 15 |
| 3. Metrô Linha Final | começo | 1,4 | 3 · **3** · 2 | 2 · **2** · 2 | 4 · **3** · 3 | 4 · **3** · 3 | 11 · **9** · 8 | 18 · **15** · 13 |
| 3. Metrô Linha Final | meio | 1,4 | 4 · **3** · 3 | 2 · **2** · 2 | 4 · **4** · 4 | 5 · **4** · 4 | 13 · **12** · 10 | 22 · **20** · 17 |
| 3. Metrô Linha Final | fim | 1,4 | 4 · **4** · 4 | 3 · **3** · 2 | 5 · **5** · 4 | 6 · **5** · 5 | 16 · **15** · 13 | 27 · **25** · 21 |
| 4. Glub Park | começo | 1,5 | 3 · **3** · 2 | 2 · **2** · 2 | 4 · **3** · 3 | 4 · **4** · 3 | 12 · **10** · 8 | 19 · **16** · 13 |
| 4. Glub Park | meio | 1,5 | 4 · **4** · 3 | 3 · **2** · 2 | 5 · **4** · 4 | 6 · **5** · 4 | 16 · **13** · 11 | 26 · **22** · 18 |
| 4. Glub Park | fim | 1,5 | 5 · **5** · 4 | 3 · **3** · 2 | 7 · **6** · 5 | 7 · **6** · 5 | 20 · **17** · 13 | 33 · **27** · 22 |
| 5. Usina Nuclear | começo | 1,5 | 4 · **3** · 3 | 2 · **2** · 2 | 5 · **4** · 3 | 5 · **4** · 3 | 13 · **11** · 9 | 22 · **19** · 14 |
| 5. Usina Nuclear | meio | 1,5 | 5 · **4** · 3 | 3 · **3** · 2 | 6 · **5** · 4 | 6 · **5** · 4 | 18 · **15** · 12 | 30 · **25** · 19 |
| 5. Usina Nuclear | fim | 1,5 | 6 · **5** · 4 | 4 · **3** · 3 | 8 · **6** · 5 | 8 · **7** · 5 | 23 · **19** · 15 | 39 · **32** · 25 |
| 6. Marco Zero | começo | 1,5 | 5 · **4** · 3 | 3 · **3** · 2 | 6 · **5** · 4 | 6 · **5** · 4 | 18 · **15** · 11 | 29 · **25** · 19 |
| 6. Marco Zero | meio | 1,5 | 7 · **6** · 4 | 4 · **4** · 3 | 8 · **7** · 5 | 9 · **7** · 6 | 25 · **21** · 16 | 41 · **35** · 26 |
| 6. Marco Zero | fim | 1,6 | 8 · **7** · 6 | 5 · **4** · 3 | 10 · **8** · 7 | 11 · **9** · 7 | 32 · **25** · 21 | 54 · **42** · 34 |

Segundos para derrubar o chefe da fase:

| Chefe | Vida | Fraca | Média | Boa |
|---|---|---|---|---|
| O Zelador | 3200 | 50 s | **43 s** | 36 s |
| Rei do Trânsito | 7800 | 95 s | **76 s** | 55 s |
| Mãe do Metrô | 23100 | 234 s | **167 s** | 128 s |
| O Glubão | 23400 | 205 s | **139 s** | 106 s |
| A Prensa | 23400 | 184 s | **133 s** | 85 s |
| O Pro Morto | 60000 | 431 s | **315 s** | 210 s |
<!-- fim antes -->
