# Texturas

| Arquivo | Conteúdo |
|---|---|
| `atlas_cenario.png` | Atlas 256×256 com 16 ladrilhos de 64 px em tons de cinza (reboco, concreto, asfalto, tijolo, madeira, azulejo, chapa, grama, terra, ondulado, bloquete, listras de perigo, calçada portuguesa, concreto pichado, pedra, ferrugem), **original**, gerado por `ferramentas/gerar_texturas.py` |
| `bonito_cor.png`, `bonito_relevo.png` | Os mesmos 16 materiais para o estilo Bonito, 256 px cada: cor, relevo e rugosidade, **originais**, gerados por `ferramentas/gerar_texturas_bonitas.py`. Folhas 4×4 importadas como camadas |

- O shader PS1 (`recursos/shaders/ps1.gdshader`) escolhe o ladrilho pelo canal alfa da cor do vértice,
  projeta em triplanar (a geometria do bairro não precisa de UV) e multiplica pela cor do vértice, então
  o mesmo ladrilho serve para várias cores.
- As estampas dos shapes são geradas em pixel art em tempo de execução por `scripts/visual/estampas_de_skate.gd`.
- As texturas dos corpos dos personagens ficam em `recursos/modelos_3d/personagens/`;
  as dos kits Kenney, dentro da pasta de cada kit.
