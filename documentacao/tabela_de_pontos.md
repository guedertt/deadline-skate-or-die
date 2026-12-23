# Tabela de pontos

Medição de 22 e 23/12/2026 com três robôs que jogam a fase inteira, do começo ao fim do Sufoco (`ferramentas/qa/medir_pontos.sh`). O resumo sai de
`ferramentas/qa/tabela_de_pontos.py` e o teste das metas lê `testes/medidas_de_pontos.json`.

## Metas de estrelas, antes e depois

| Fase | Antes (v5) | Agora (v6.1) |
|---|---|---|
| 1 · A Pista Velha | 15.000 / 40.000 / 80.000 | 30.000 / 120.000 / 900.000 (6.2; era 40.000 / 130.000 / 900.000) |
| 2 · Pizzaria 24h | 20.000 / 54.000 / 108.000 | 65.000 / 200.000 / 980.000 |
| 3 · Metrô Linha Final | 27.500 / 73.000 / 146.000 | 110.000 / 265.000 / 1.300.000 |
| 4 · Glub Park | 32.000 / 85.000 / 170.000 | 175.000 / 540.000 / 2.600.000 |
| 5 · Usina Nuclear | 37.000 / 98.500 / 197.000 | 260.000 / 730.000 / 3.200.000 |
| 6 · Marco Zero | 50.000 / 133.000 / 265.500 | 430.000 / 1.150.000 / 4.800.000 |

Com as metas antigas, quase todo robô fazia três estrelas. O alvo é: uma estrela em 85% das vitórias do iniciante, duas em 55% das do médio e três em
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

## Pista Velha menor (6.2)

O mapa da fase 1 encolheu de 172 para 131 m e foi medido de novo com 60 partidas na Quebrada. A primeira meta desceu de 40 para 30 mil e a segunda de 130
para 120 mil; a terceira ficou. As linhas da fase 1 em Rolê e Deadline ainda são do mapa antigo.

**Cuidado ao ler:** a 6.2 foi medida em outro computador, e nele os robôs fazem menos pontos. No fechamento a 6.1.0 rodou ali também, com os mesmos robôs:

| Fase | Robô | 6.1 na máquina antiga | 6.1 na máquina nova | 6.2 na máquina nova |
|---|---|---|---|---|
| 1 | iniciante | 45.078 | 39.733 (10) | 38.434 (4) |
| 1 | medio | 142.641 | 157.670 (10) | 168.297 (4) |
| 2 | iniciante | 75.567 | 65.952 (4) | 57.571 (4) |
| 2 | medio | 223.093 | 192.421 (4) | 202.750 (4) |
| 3 | iniciante | 124.958 | 93.072 (4) | 94.042 (4) |
| 3 | medio | 289.416 | 253.629 (4) | 291.666 (4) |
| 4 | iniciante | 212.233 | 152.990 (4) | 137.885 (4) |
| 4 | medio | 423.589 | 501.722 (4) | 518.138 (4) |
| 5 | iniciante | 249.014 | 125.119 (4) | 129.788 (4) |
| 5 | medio | 552.624 | 515.008 (4) | 622.162 (4) |
| 6 | iniciante | 416.086 | 207.359 (4) | 199.932 (4) |
| 6 | medio | 972.835 | 823.930 (4) | 855.463 (4) |

Mediana dos pontos até o chefe; entre parênteses, quantas partidas.

Comparando na mesma máquina, a 6.2 não mudou os pontos das fases 2 a 6 além da variação normal, e nem o mapa menor mudou muito os da fase 1. Ou seja, a
descida das duas metas da Pista Velha vem mais do computador que do mapa. Ficou assim porque a diferença é pequena e só facilita a primeira fase; para voltar,
40 / 130 / 900 mil em `ferramentas/gerar_dados.py`. Nunca misture medidas de dois computadores para mudar meta.

## Limites da medição

- As partidas foram jogadas antes do último ajuste do abate e recontadas: a parcela do abate é guardada separada e foi cortada pela metade.
- Jogaram com o shape de fábrica. O robô bom repetiu 8 partidas com o Caixão, o shape de efeito mais forte: média de 1,90 milhão na fase 1 e 2,42 milhões na
  fase 3, contra 2,00 e 2,33 com o de fábrica. A diferença cabe na variação de uma partida para outra, então as metas valem para qualquer shape.
- Rolê e Deadline têm menos partidas (três por robô e fase, e oito do bom no Rolê nas fases 1 e 6): servem para ver se dá, não para acertar a meta.

## Resultado

As três últimas colunas são a parte das vitórias que chega a cada estrela, já com o desconto. Os pontos são os do robô, sem desconto.

### Deadline

| Fase | Robô | Partidas | Até o chefe | Com o Sufoco | Abate | Manobra | Corrimão | Extras | 1★ | 2★ | 3★ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | iniciante | 3 | 52.224 | 59.072 | 78% | 15% | 4% | 1% | 100% | 0% | 0% |
| 1 | medio | 3 | 186.506 | 233.920 | 28% | 59% | 6% | 5% | 100% | 100% | 0% |
| 1 | bom | 3 | 1.497.401 | 2.638.249 | 5% | 84% | 3% | 7% | 100% | 100% | 100% |
| 2 | iniciante | 3 | 82.282 | 103.094 | 82% | 16% | 0% | 0% | 100% | 0% | 0% |
| 2 | medio | 3 | 169.639 | 247.966 | 51% | 35% | 7% | 5% | 100% | 33% | 0% |
| 2 | bom | 3 | 640.277 | 2.058.035 | 13% | 71% | 4% | 10% | 100% | 100% | 33% |
| 3 | iniciante | 3 | 113.980 | 126.440 | 87% | 8% | 3% | 0% | 33% | 0% | 0% |
| 3 | medio | 3 | 310.799 | 615.751 | 41% | 44% | 8% | 4% | 100% | 66% | 0% |
| 3 | bom | 3 | 1.086.480 | 2.762.832 | 15% | 71% | 6% | 6% | 100% | 100% | 33% |
| 4 | iniciante | 3 | 220.147 | 300.947 | 93% | 3% | 2% | 1% | 100% | 0% | 0% |
| 4 | medio | 3 | 510.075 | 713.686 | 57% | 28% | 8% | 5% | 100% | 33% | 0% |
| 4 | bom | 3 | 3.911.439 | 8.158.315 | 12% | 68% | 8% | 11% | 100% | 100% | 100% |
| 5 | iniciante | 3 | 285.016 | 404.076 | 96% | 3% | 0% | 0% | 100% | 0% | 0% |
| 5 | medio | 3 | 625.176 | 1.177.661 | 58% | 33% | 3% | 4% | 100% | 100% | 0% |
| 5 | bom | 3 | 5.080.225 | 8.665.463 | 15% | 71% | 2% | 10% | 100% | 100% | 66% |
| 6 | iniciante | 3 | 489.813 | 719.539 | 93% | 5% | 0% | 0% | 100% | 0% | 0% |
| 6 | medio | 3 | 1.215.974 | 2.134.521 | 59% | 34% | 2% | 4% | 100% | 100% | 0% |
| 6 | bom | 3 | 7.851.420 | 11.351.232 | 14% | 73% | 3% | 8% | 100% | 100% | 100% |

### Quebrada (20 partidas por robô e fase)

| Fase | Robô | Partidas | Até o chefe | Com o Sufoco | Abate | Manobra | Corrimão | Extras | 1★ | 2★ | 3★ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | iniciante | 20 | 37.883 | 42.943 | 49% | 38% | 8% | 3% | 85% | 0% | 0% |
| 1 | medio | 20 | 143.585 | 178.928 | 17% | 67% | 8% | 6% | 100% | 55% | 0% |
| 1 | bom | 20 | 1.171.203 | 1.904.015 | 2% | 84% | 3% | 8% | 100% | 100% | 45% |
| 2 | iniciante | 20 | 75.567 | 88.387 | 78% | 16% | 3% | 1% | 90% | 0% | 0% |
| 2 | medio | 20 | 223.093 | 291.344 | 42% | 44% | 8% | 4% | 100% | 55% | 0% |
| 2 | bom | 20 | 1.255.851 | 1.995.160 | 10% | 76% | 5% | 8% | 100% | 100% | 35% |
| 3 | iniciante | 20 | 124.958 | 145.244 | 82% | 12% | 3% | 1% | 85% | 0% | 0% |
| 3 | medio | 20 | 289.416 | 433.376 | 51% | 37% | 7% | 3% | 100% | 55% | 0% |
| 3 | bom | 20 | 1.123.509 | 2.478.520 | 16% | 69% | 6% | 6% | 100% | 100% | 30% |
| 4 | iniciante | 20 | 212.233 | 264.826 | 87% | 5% | 4% | 1% | 80% | 0% | 0% |
| 4 | medio | 20 | 423.589 | 782.196 | 53% | 27% | 12% | 6% | 100% | 55% | 0% |
| 4 | bom | 20 | 1.997.055 | 4.906.547 | 14% | 63% | 8% | 12% | 100% | 100% | 35% |
| 5 | iniciante | 20 | 249.014 | 324.147 | 93% | 5% | 1% | 0% | 80% | 0% | 0% |
| 5 | medio | 20 | 552.624 | 1.070.583 | 58% | 34% | 3% | 3% | 100% | 55% | 0% |
| 5 | bom | 20 | 2.907.627 | 6.388.897 | 16% | 71% | 3% | 9% | 100% | 100% | 40% |
| 6 | iniciante | 20 | 416.086 | 597.575 | 93% | 5% | 1% | 0% | 85% | 0% | 0% |
| 6 | medio | 20 | 972.835 | 1.727.470 | 55% | 37% | 2% | 4% | 100% | 60% | 0% |
| 6 | bom | 20 | 5.786.544 | 9.353.516 | 16% | 71% | 2% | 10% | 100% | 100% | 40% |

### Rolê

| Fase | Robô | Partidas | Até o chefe | Com o Sufoco | Abate | Manobra | Corrimão | Extras | 1★ | 2★ | 3★ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | iniciante | 3 | 46.167 | 54.423 | 60% | 29% | 8% | 0% | 100% | 0% | 0% |
| 1 | medio | 3 | 137.162 | 179.626 | 28% | 59% | 6% | 4% | 100% | 33% | 0% |
| 1 | bom | 8 | 1.169.003 | 1.778.819 | 4% | 83% | 4% | 8% | 100% | 100% | 25% |
| 2 | iniciante | 3 | 72.060 | 80.341 | 62% | 31% | 3% | 2% | 66% | 0% | 0% |
| 2 | medio | 3 | 238.012 | 296.321 | 24% | 59% | 9% | 6% | 100% | 66% | 0% |
| 2 | bom | 3 | 1.770.030 | 3.079.165 | 6% | 80% | 4% | 8% | 100% | 100% | 66% |
| 3 | iniciante | 3 | 95.662 | 104.689 | 81% | 12% | 4% | 1% | 33% | 0% | 0% |
| 3 | medio | 3 | 257.813 | 319.689 | 41% | 46% | 7% | 3% | 100% | 33% | 0% |
| 3 | bom | 3 | 1.005.019 | 2.174.044 | 10% | 73% | 5% | 10% | 100% | 100% | 33% |
| 4 | iniciante | 3 | 137.062 | 178.135 | 91% | 5% | 2% | 0% | 0% | 0% | 0% |
| 4 | medio | 3 | 403.971 | 607.873 | 42% | 39% | 10% | 7% | 100% | 33% | 0% |
| 4 | bom | 3 | 1.248.047 | 2.804.110 | 14% | 63% | 9% | 13% | 100% | 100% | 33% |
| 5 | iniciante | 3 | 208.524 | 249.865 | 93% | 4% | 1% | 0% | 0% | 0% | 0% |
| 5 | medio | 3 | 491.832 | 837.240 | 55% | 37% | 3% | 3% | 100% | 0% | 0% |
| 5 | bom | 3 | 2.031.252 | 4.194.551 | 14% | 75% | 2% | 6% | 100% | 100% | 33% |
| 6 | iniciante | 3 | 300.484 | 366.733 | 91% | 7% | 0% | 0% | 0% | 0% | 0% |
| 6 | medio | 3 | 651.388 | 1.175.521 | 47% | 41% | 5% | 5% | 100% | 33% | 0% |
| 6 | bom | 8 | 5.876.160 | 9.616.960 | 13% | 74% | 3% | 8% | 100% | 100% | 25% |
