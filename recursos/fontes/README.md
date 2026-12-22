# Fontes

| Arquivo | Fonte | Licença | Uso |
|---|---|---|---|
| `pixo_bode.ttf` | **Pixo Bode** (original do projeto) | — | Títulos em estilo pixação (`TituloPixo`) |
| `bangers.ttf` | Bangers | SIL OFL 1.1 (`bangers_OFL.txt`) | Letreiro de quadrinho: botões, números grandes, cabeçalhos |
| `sedgwick_ave_display.ttf` | Sedgwick Ave Display | SIL OFL 1.1 (`sedgwick_ave_display_OFL.txt`) | Tag de grafite: nomes de personagens, assinaturas |
| `rubik_spray_paint.ttf` | Rubik Spray Paint | SIL OFL 1.1 (`rubik_spray_paint_OFL.txt`) | Spray gordo: avisos grandes (SUBIU DE NÍVEL, GAME OVER) |
| `permanent_marker.ttf` | Permanent Marker | Apache 2.0 (`permanent_marker_LICENCA_Apache2.txt`) | Marcador à mão: anotações, dicas, descrições curtas |
| `lilita_one.ttf` | Lilita One | SIL OFL 1.1 (`lilita_one_OFL.txt`) | Texto corrido (legível em tamanhos pequenos) |

- A **Pixo Bode** é gerada por `ferramentas/gerar_fonte_pixo.py` (Python puro): letras altas,
  estreitas e angulosas, com ganchos nas pontas, no estilo da pixação paulistana.
- As fontes são carregadas em `scripts/interfaces/tema_da_interface.gd`, com alternativas do sistema caso
  algum arquivo falte.
