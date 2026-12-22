# Etapa 06 — Animações das manobras, menu de fitas e filmadora

Captura: `capturas/lista_de_golpes.png`. Arquivos: `scripts/interfaces/lista_de_movimentos.gd`,
`prateleira_de_fitas.gd`, `scripts/jogador/animacoes_do_jogador.gd`, `dados/manobras/`.

## Problema

- As manobras aéreas quase só diferem por `rotacao_prancha` e `rotacao_corpo`; o corpo faz a mesma pose. Shove-it e
  Frontside Shove-it têm **a mesma rotação** (0, −180, 0).
- O menu é uma lista preta. O item escolhido fica com **letra preta em fundo preto** quando o mouse está em cima:
  `_pintar_linha()` troca só o estilo `normal`, e o `hover` transparente aparece no lugar.
- "2.5 m" usa ponto e "0,1 s" usa vírgula (`_detalhar_golpe` formata o alcance sem trocar; `descrever()` das habilidades
  também). Crie uma função única de número com vírgula em `FuncoesAuxiliares` e use em todas.

## Referências (só o princípio)

- Vídeos de skate dos anos 90 e 2000 gravados com câmera de mão e lente olho de peixe.
- *Skate* (EA) e *Session*: pé, shape e ombro contam qual é a manobra antes de o shape terminar de girar.
- Lista de golpes dos jogos de luta atuais, com demonstração e tecla acendendo na hora certa.

## Parte A — Cada manobra reconhecível sem ler o nome

1. Em `DadosDaManobra`, acrescente o que faltar para descrever a animação por dado: pé que chuta e direção, altura do
   shape, torção dos ombros, posição dos braços, agachamento, curva de velocidade do giro. Nada de `if` por manobra.
2. Regras para diferenciar:
   - **Kickflip**: pé da frente chuta para trás-fora, braço oposto sobe. **Heelflip**: calcanhar empurra para a frente,
     tronco inclina para trás. Giram para lados opostos.
   - **Duplo e triplo**: joelhos mais altos e shape mais afastado dos pés a cada giro extra; pausa breve entre os giros.
   - **Hardflip**: shape sobe de pé entre as pernas. **Varial**: gira nos dois eixos, baixo e aberto.
   - **Shove-it**: shape gira baixo e o corpo não. **Pop Shove-it**: sobe alto. **Frontside Shove-it**: gira para o
     **outro lado**, com o peito aberto (corrija a rotação).
   - **180 / 360 Ollie**: o shape fica colado nos pés; quem gira é o corpo, puxado pelos ombros.
   - **Impossible**: o shape enrola no pé de trás na vertical. **360 Flip**: shape largo e lento embaixo, corpo parado.
   - **Bigspin**: corpo e shape giram, em velocidades diferentes. **Laser Flip**: espelho do 360 Flip, mais seco.
   - **50-50, Nosegrind, Boardslide, Smith, Darkslide**: silhuetas diferentes de longe (nivelado, nariz baixo,
     atravessado, traseira caída, shape de ponta-cabeça).
   - Exclusivas (Rata Flip, Entrega 540) e Lendárias com uma pose congelada marcante no ponto mais alto.
3. **Rastro por família** no shape: Ollie branco, Flip amarelo, Giro azul, Pegada laranja, Grind vermelho, Manual verde.
   Fino, de fita, sem esconder o shape. Som levemente diferente por família.
4. Folha de QA com **todas** as manobras, 6 quadros cada, sem nome. Olhe em duplas parecidas (Kickflip/Heelflip,
   Shove-it/Pop/Frontside, 360 Flip/Laser/Bigspin, 180/360). Se duas se confundem, exagere a diferença e refaça.

O shape continua nos pés nos quadros em que deve (sem pé flutuando, sem atravessar a perna), nos cinco corpos.

## Parte B — Menu de fitas

Tire os três painéis pretos. A tela vira **uma prateleira de madeira 3D** cheia de fitas VHS:

- categorias em prateleiras diferentes (golpes a pé, manobras, grind e manual, combos especiais, controles);
- **cada manobra é uma fita**, com nome e teclas na etiqueta da lombada, na cor da classe. Bloqueada: fita sem etiqueta,
  com "???" e cadeado;
- a escolhida desliza para fora, a etiqueta clareia e aparece uma ficha curta: o que faz, dano, pontos e papel da família,
  em no máximo três linhas;
- navegação livre por setas, mouse e controle, com rolagem quando não couber. Texto legível em 1280×720 (18 px ou mais);
- a tábua do botão mostra **VER MANOBRA** ou **VER GOLPE**.

## Parte C — Filmadora

Ao escolher VER MANOBRA, a fita entra numa **filmadora velha de ombro**, em 3D low-poly, com a telinha lateral aberta. A
câmera do menu chega perto e a manobra passa na telinha:

- **não é arquivo de vídeo**: é uma cena 3D ao vivo num `SubViewport` com mundo próprio (chão de concreto, rampinha,
  corrimão ou um zumbi de treino, conforme o caso), com o **skatista atual e o shape equipado**;
- usa as mesmas funções de animação do jogo, para nunca ficar diferente da manobra real;
- lente olho de peixe por shader, chiado, linhas de varredura, "REC" piscando, data de 2003 no canto;
- ciclo: velocidade normal → câmera lenta → repete. As teclas embaixo da telinha **acendem no momento certo**;
- golpe a pé acerta um zumbi de treino; combo especial mostra a sequência inteira e o efeito; Maldita mostra o efeito
  único;
- **bloqueada**: skatista em silhueta de xerox, com o que falta para liberar e o progresso ("37 / 50 abates");
- só um `SubViewport` ativo; libera tudo ao fechar. Funciona com o jogo pausado, aberta pelo TAB, pela pausa e pelo menu.

Esc volta para a prateleira na mesma fita; Esc de novo fecha.

## Testes

- Item escolhido com contraste mínimo de 4,5:1 em `normal`, `hover` e `focus`.
- Todas as manobras, golpes e combos abrem na filmadora sem erro e a cena é liberada ao fechar.
- Duas manobras nunca têm o mesmo conjunto de rotação, pose e parâmetros.
- Nenhum número com ponto decimal nos textos da interface (varra os textos gerados de todas as fichas e descrições).
