# Tabela de pontos

Medição de 24 e 25/12/2026 (6.3) com três robôs que jogam a fase inteira, do começo ao fim do Sufoco (`ferramentas/qa/medir_pontos.sh`). O resumo sai de
`ferramentas/qa/tabela_de_pontos.py` e o teste das metas lê `testes/medidas_de_pontos.json`.

## Metas de estrelas, antes e depois

| Fase | v5 | 6.2 | Agora (6.3) |
|---|---|---|---|
| 1 · A Pista Velha | 15.000 / 40.000 / 80.000 | 30.000 / 120.000 / 900.000 | 33.000 / 140.000 / 850.000 |
| 2 · Pizzaria 24h | 20.000 / 54.000 / 108.000 | 65.000 / 200.000 / 980.000 | 45.000 / 180.000 / 900.000 |
| 3 · Metrô Linha Final | 27.500 / 73.000 / 146.000 | 110.000 / 265.000 / 1.300.000 | 65.000 / 225.000 / 905.000 |
| 4 · Glub Park | 32.000 / 85.000 / 170.000 | 175.000 / 540.000 / 2.600.000 | 78.000 / 285.000 / 1.800.000 |
| 5 · Usina Nuclear | 37.000 / 98.500 / 197.000 | 260.000 / 730.000 / 3.200.000 | 83.000 / 385.000 / 2.250.000 |
| 6 · Marco Zero | 50.000 / 133.000 / 265.500 | 430.000 / 1.150.000 / 4.800.000 | 110.000 / 570.000 / 2.500.000 |

As metas das últimas fases desceram porque toda fase agora começa no nível 1, com até três melhorias: ninguém chega mais ao Marco Zero com a força da
corrida inteira. As medidas usam a curva final do Sufoco, de onde sai boa parte dos pontos do robô bom.

O alvo é: uma estrela em 85% das vitórias do iniciante, duas em 55% das do médio e três em
35% das do bom, com margem de 15 pontos. As metas são as mesmas nas três dificuldades. Estrela já ganha não é tirada.

## O que mudou na conta dos pontos

O abate sozinho dava de 85 a 97% dos pontos do iniciante e mais da metade dos do médio. Agora:
- o Multiplicador de Rua conta no máximo ×1,5 para abate, e só com combo aberto; fora de combo, o abate vale metade;
- no Sufoco, tudo vale metade;
- o abate paga metade dos pontos do zumbi (`peso_do_abate`).

O iniciante continua vivendo de abate, porque quase não faz combo. Para o bom, a manobra passou a ser a maior fonte.

## Desconto do robô

O robô não erra como gente, e quanto melhor ele joga, maior é a diferença. As taxas de estrela usam os pontos já descontados: ×0,85 no iniciante, ×0,70 no
médio e ×0,47 no bom. O do bom vem de duas vitórias reais do dono, que fizeram 22% e 100% dos pontos dele nas mesmas fases. São só duas partidas: **é a
parte mais frágil da conta** e a primeira a rever quando houver mais partidas de gente.

## Os seis skatistas

Robô médio na Quebrada, seis partidas por fase (36 por skatista, as mesmas sementes). Pontos em relação à média dos seis; o limite combinado é 15% acima.

| Skatista | Pontos | Margem |
|---|---|---|
| Corre | +12% | ±6 |
| Rata | +2% | ±4 |
| Fominha | 0% | ±4 |
| Bode | −2% | ±5 |
| Tijolo | −4% | ±4 |
| Marrom | −8% | ±3 |

O Corre estava em +22%: com toda fase começando no nível 1, recolher XP de longe virava bola de neve. O ímã dele foi de +50% para +20% e a chance de item extra
de 15% para 6%; a velocidade ficou. O robô não usa as passivas como gente: o Fominha, por exemplo, só rende o que deve para quem acerta a batida.

## Limites da medição

- O computador muda o resultado: a mesma versão, medida em duas máquinas, já deu pontos diferentes. Nunca misture medidas de dois computadores para mudar meta.
- Com 20 partidas, cada taxa tem margem de uns 10 pontos para cada lado. As taxas que mais fogem do alvo são as do robô bom nas fases 1 (45%) e 2 (47%), dentro da tolerância de 15; a da fase 2 vem de 40 partidas.
- As metas de três estrelas das três primeiras fases são quase iguais (850, 900 e 905 mil): o robô bom faz pontos parecidos nelas, e a regra é sempre crescer. A do Metrô não sobe mais porque no Rolê só 1 de 20 partidas chegou nela.
- Jogaram com o shape de fábrica. No Rolê só jogou o robô bom, seis vezes por fase (20 no Metrô): serve para ver se dá, não para acertar a meta. O Deadline não foi medido de novo.

## Resultado

As três últimas colunas são a parte das vitórias que chega a cada estrela, já com o desconto. Os pontos são os do robô, sem desconto.

### Quebrada (20 partidas por robô e fase; 40 do bom na 2)

| Fase | Robô | Partidas | Até o chefe | Com o Sufoco | Abate | Manobra | Corrimão | Extras | 1★ | 2★ | 3★ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | iniciante | 20 | 44.257 | 51.638 | 60% | 31% | 5% | 2% | 80% | 0% | 0% |
| 1 | medio | 20 | 169.929 | 210.138 | 23% | 62% | 7% | 5% | 100% | 60% | 0% |
| 1 | bom | 20 | 1.316.064 | 1.798.974 | 5% | 83% | 3% | 7% | 100% | 100% | 45% |
| 2 | iniciante | 20 | 59.442 | 69.017 | 74% | 21% | 3% | 1% | 85% | 0% | 0% |
| 2 | medio | 20 | 200.679 | 269.951 | 40% | 48% | 7% | 3% | 100% | 55% | 0% |
| 2 | bom | 40 | 1.142.532 | 1.910.640 | 11% | 76% | 4% | 7% | 100% | 100% | 47% |
| 3 | iniciante | 20 | 81.295 | 91.374 | 81% | 13% | 3% | 0% | 90% | 0% | 0% |
| 3 | medio | 20 | 255.798 | 329.272 | 45% | 41% | 9% | 3% | 100% | 60% | 0% |
| 3 | bom | 20 | 897.714 | 1.634.408 | 16% | 69% | 6% | 8% | 100% | 100% | 35% |
| 4 | iniciante | 20 | 107.629 | 130.915 | 91% | 4% | 2% | 1% | 90% | 0% | 0% |
| 4 | medio | 20 | 307.075 | 415.195 | 59% | 28% | 7% | 4% | 100% | 55% | 0% |
| 4 | bom | 20 | 1.219.491 | 3.676.103 | 16% | 64% | 7% | 11% | 100% | 100% | 40% |
| 5 | iniciante | 20 | 105.429 | 126.618 | 95% | 3% | 0% | 0% | 85% | 0% | 0% |
| 5 | medio | 20 | 314.785 | 575.538 | 68% | 24% | 3% | 3% | 100% | 55% | 0% |
| 5 | bom | 20 | 1.295.407 | 4.380.869 | 20% | 69% | 2% | 7% | 100% | 100% | 35% |
| 6 | iniciante | 20 | 132.933 | 165.255 | 97% | 1% | 0% | 0% | 85% | 0% | 0% |
| 6 | medio | 20 | 462.605 | 888.994 | 67% | 26% | 2% | 2% | 100% | 55% | 0% |
| 6 | bom | 20 | 1.661.968 | 5.009.170 | 21% | 66% | 2% | 9% | 100% | 100% | 35% |

### Rolê (só o robô bom)

| Fase | Robô | Partidas | Até o chefe | Com o Sufoco | Abate | Manobra | Corrimão | Extras | 1★ | 2★ | 3★ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | bom | 6 | 1.186.739 | 2.334.557 | 4% | 81% | 4% | 8% | 100% | 100% | 50% |
| 2 | bom | 6 | 1.020.391 | 1.813.103 | 9% | 78% | 4% | 7% | 100% | 100% | 33% |
| 3 | bom | 20 | 734.109 | 1.208.105 | 16% | 68% | 8% | 6% | 100% | 100% | 5% |
| 4 | bom | 6 | 1.294.957 | 3.297.445 | 14% | 65% | 8% | 11% | 100% | 100% | 33% |
| 5 | bom | 6 | 1.343.429 | 4.018.111 | 17% | 72% | 2% | 7% | 100% | 100% | 16% |
| 6 | bom | 6 | 1.651.384 | 4.839.560 | 18% | 68% | 2% | 9% | 100% | 100% | 16% |
