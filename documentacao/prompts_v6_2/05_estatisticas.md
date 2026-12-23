# Etapa 05 — Estatísticas = fliperama 3D

O dono: "nessa parte de estatísticas também tá ruim e sem personalidade a interface" (captura `capturas/estatisticas.png`).

Hoje: `scripts/interfaces/tela_de_estatisticas.gd` — 16 cartões beges com ícone pixel e número, painel de estrelas por fase e
ranking. Tem que ser diferente da cortiça (Conquistas) e da bancada (Oficina).

1. A tela inteira é um **gabinete de fliperama 3D original** (não copie nenhuma máquina real): madeira gasta, adesivos de skate e
   da Glub, queimadura de cigarro, botões e alavanca 3D que se mexem quando o jogador navega.
2. A tela do fliperama é de **tubo**: curvatura, brilho, linhas de varredura, leve tremor (respeitando "Reduzir efeitos"). O texto
   é `Label` nítido por cima (regra do mestre), com cara de placar.
3. **Páginas**, como no modo "atração" de fliperama: combate (abates, na mão, elites, minichefes, chefes, maior sequência a pé),
   skate (manobras, grinds, maior combo, combos especiais), corrida (corridas, mortes, fases, ciclos, latinhas, tempo jogado),
   **estrelas por fase** (as tampinhas de Glub da fase, nas três dificuldades) e **recordes** (ranking como lista de recordes do
   fliperama: posição, pontos, ícone do skatista, fase e ícone da dificuldade).
4. Sozinha, a tela troca de página a cada alguns segundos; o jogador também troca com setas/alavanca, controle e mouse, e pode
   parar numa página.
5. Números com vírgula (`FuncoesAuxiliares.numero_com_virgula`); números grandes contam de 0 até o valor ao abrir a página.
6. Sem ícone pixel genérico: cada número tem um sprite de placar desenhado no estilo da tela, que combine com ele.

## Testes

Todos os números batem com `Salvamento`; páginas trocam sozinhas e pelo jogador; ranking ordenado com skatista e dificuldade;
estado vazio (save novo) mostra zeros e "SEM RECORDE" sem quebrar; teclado, controle e mouse.

## Capturas

Cada página, o save vazio e o save do dono (cópia), em 1280×720 e 1920×1080; folha com Conquistas, Oficina e Estatísticas lado a lado.
