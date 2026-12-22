# Modelos — cenários

| Pasta | Pacote | Licença |
|---|---|---|
| `retro_urbano/` | *Retro Urban Kit* 2.0 — Kenney | CC0 (`Licenca_Kenney_CC0.txt`) |
| `mini_skate/` | *Mini Skate* 1.1 — Kenney | CC0 (`Licenca_Kenney_CC0.txt`) |

As peças dos kits (árvores, postes, barreiras, cercas, andaimes, toldos, obstáculos de skate...) são
usadas como decoração e obstáculos por `scripts/visual/pecas_kenney.gd`, que troca os materiais pela
versão PS1 e junta as cópias de cada peça num `MultiMeshInstance3D`.

O resto do bairro (ruas, calçadas, prédios, bowls, rampas, quarter pipes, escadas, corrimãos, telhados,
pontes...) é construído por código:

- `scripts/fases/construtor_de_cenario.gd` — peças reutilizáveis (rampas, trilhos, colisões, luzes)
- `scripts/fases/construtor_de_bairro.gd` — quarteirões, ruas, avenida proibida e as 13 zonas
- `scripts/fases/cenarios/*.gd` — tema e zonas de cada fase
