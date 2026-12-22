# Etapa 06 — Shapes novos, raridades e efeitos

Arquivos: `scripts/skate/*`, `scripts/visual/construtor_de_skate.gd`, `estampas_de_skate.gd`, `pecas_do_skate.gd`, `dados/componentes/`,
`ferramentas/gerar_dados.py`, `scripts/progressao/sistema_de_recompensas.gd`.

## Referências (só o princípio)

- Shape de verdade: old school largo, cruiser, longboard, pintura à mão, shape de sucata que moleque faz na garagem.
- *Hades* e *Dead Cells*: raridade se vê no objeto antes de ler o nome.
- Nada de marca, personagem ou arte existente.

## 1. Raridades

`DadosDoComponente` ganha `raridade`: COMUM, RARO, EPICO, LENDARIO, MALDITO. Classifique também as peças atuais (dourados dos skatistas =
épico; shape da Garagem das latinhas douradas = lendário).

| Raridade | O que tem |
|---|---|
| **Comum** | forma e estampa próprias |
| **Raro** | + rastro colorido e brilho nas manobras |
| **Épico** | + estampa que **se mexe**, partículas e um **efeito pequeno no jogo** |
| **Lendário** | + muda de forma nas manobras e deixa marca no chão |
| **Maldito** | + efeito único, som próprio e reação ao combo |

## 2. Os 25 shapes

`formato` hoje tem três opções. Crie as que faltam: cada shape abaixo se reconhece **pela silhueta**.

**Comuns (8)**

| Shape | Forma e visual |
|---|---|
| Tábua de Feira | retângulo cru, lascado, com restos de etiqueta |
| Porta de Geladeira | larga, cantos redondos, ímãs e bilhete |
| Placa de Rua | metal amassado, nome de rua inventado |
| Tábua de Passar | comprida, pontuda na frente, forrada de pano florido |
| Bandeja de Pastel | alumínio com borda, manchada de gordura |
| Capô Velho | lataria curva, ferrugem e faixa de corrida |
| Caixote | ripas com vão no meio, carimbo de fruta |
| Boia Furada | borracha murcha, remendo, listras |

**Raros (7)**

| Shape | Forma e visual | Rastro |
|---|---|---|
| Lixa Neon | clássico, linhas neon nas bordas | risco de luz |
| Raio-X | translúcido, ossos de um pé e um skate dentro | azul fantasma |
| Caixa de Pizza | quadrada, tampa que bate nas manobras | queijo esticando |
| Vitral | cacos coloridos em chumbo | cores no chão |
| Fliperama | botões e alavanca, tela na ponta | pixels |
| Jornal de Ontem | papel machê com manchetes do apocalipse | folhas voando |
| Disco Riscado | redondo, sulcos que giram | ondas de som |

**Épicos (5)**

| Shape | Visual vivo | Efeito no jogo |
|---|---|---|
| Aquário | água balançando, peixe-zumbi que olha para os lados | manobra média ou maior às vezes solta o peixe, que morde um zumbi |
| Lava | crosta que racha e brilha | corrimão queima quem está perto |
| TV de Tubo | chiado, e a tela mostra o rosto do skatista | combo de 6: chiado que deixa os próximos tontos |
| Amplificador | cone do alto-falante pulsando | aterrissagem empurra um pouco mais |
| Freezer | gelo e fumaça fria | derrapada deixa gelo que atrasa zumbis |

**Lendários (3)**

| Shape | Transformação | Efeito no jogo |
|---|---|---|
| Asfalto Vivo | placa de rua que se quebra e se remonta no ar | aterrissagem de manobra difícil abre uma fenda de fogo curta |
| Glub Pura | derrete, estica e volta | deixa gosma que faz zumbi escorregar |
| Caixão | a tampa abre nas manobras e sai fumaça | a cada 25 abates, um fantasma ataca uma vez |

**Malditos (2)**

| Shape | Reação ao combo | Efeito no jogo |
|---|---|---|
| Boca do Inferno | tem dentes: boceja parado, baba no combo 5, ruge no 10 | no combo 10 ou mais, morde o zumbi mais perto a cada manobra |
| O Prazo | relógio quebrado cujos ponteiros andam com o combo | combo que chega a 12 dá uma badalada: explosão pequena e +1 s de janela |

**Limite de poder:** efeito vale no máximo uns 8% do dano de uma montagem média e não mexe no teto de dano dos chefes. Confira com a tabela de
força. É tempero, não obrigação. Efeito fica em dados, com um sistema (`scripts/skate/efeitos_do_shape.gd`), sem `if` pelo código.

## 3. Como consegue

- **Comum e raro**: Garagem, com latinhas. Calcule os preços pela renda real por partida: comum em 1 a 2 partidas, raro em 3 a 5.
- **Épico**: três caem do **chefe da fase** (Aquário: Glubão; Lava: Pro Morto; TV: Rei do Trânsito), com 25% de chance por vitória e garantido na
  quarta. Dois são **segredos novos no mapa** (Amplificador no Glub Park, Freezer na Pizzaria), em lugar que exige corrimão ou pulo.
- **Lendário e maldito**: desafios, como conquistas novas, com ícone:

| Shape | Desafio |
|---|---|
| Asfalto Vivo | vencer as 6 fases numa corrida só |
| Glub Pura | aguentar até o amanhecer nas 6 fases (somando corridas) |
| Caixão | 5.000 abates |
| Boca do Inferno | combo de 30 |
| O Prazo | vencer o Marco Zero no Deadline |

Nunca repete peça já obtida. Ao ganhar: o shape cai girando na tela, com o efeito da raridade, por até 2 s, pulável.

## 4. Trucks, rodas e lixa

- Trucks, rodas e rolamentos atuais ganham raridade; crie mais 2 trucks e 2 rodas raros e 1 de cada épico, com visual próprio.
- **Lixa** é um tipo novo, **só visual**: 6 opções (preta padrão, vermelha, furada, tabuleiro, tapete de banheiro, brasa). Aparece em cima
  do shape, no jogo e na vitrine. Saves antigos recebem a padrão.
- **Conjunto**: shape, trucks, rodas e lixa do mesmo tema acendem um efeito visual extra e um bônus pequeno (até 3%). Quatro conjuntos: Fogo,
  Glub, Lata Velha e Barulho. A Garagem mostra quais peças faltam.

## 5. Garagem

- Filtro por raridade e por "tenho / não tenho". Cada item mostra a peça **em 3D**, na cor da raridade, com o nome dela escrito.
- Bloqueada: silhueta com a dica de como conseguir ("dizem que o Glubão engoliu um").
- **VER EM AÇÃO**: abre a filmadora com o skatista mandando uma manobra com aquele shape, para ver rastro e efeito antes de comprar.
- Equipou, aparece igual na loja, na seleção, no mapa, na fase, nas cutscenes e no golpe com shape.
- Navegação confortável com mais de 40 shapes.

## 6. Cuidados

- Forma diferente é **só visual**: pés no lugar certo, sem atravessar, em todas as poses, manobras e grinds; física e colisão iguais.
- Shape não pode esconder o skatista nem os avisos de chefe. "Reduzir efeitos" diminui partículas e rastro.
- Rastro da família da manobra continua visível: o da raridade vem por baixo, mais fraco.
- Partículas e materiais com pool e cache. Fase cheia não fica mais lenta com nenhum shape.

## Testes

- Todos os shapes montam em todo lugar; pés no shape nos 5 corpos (folha de manobras com os 5 formatos mais estranhos).
- Efeitos acontecem, respeitam o limite e somem ao trocar; comparação na tabela de força.
- Compra, queda do chefe (chance, garantia, sem repetir), segredos, desafios, conjuntos, save antigo.
- `Validacoes` cobre raridade, forma, efeito e forma de obter: nenhuma peça impossível de conseguir.

## Capturas

Folha com os 25 shapes por baixo e montados; cada épico, lendário e maldito em 4 quadros; Garagem cheia; conjunto completo.
