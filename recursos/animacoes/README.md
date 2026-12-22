# Animações

Bibliotecas de clipes usadas por todos os humanoides (skatistas, zumbis e chefes):

| Arquivo | Conteúdo |
|---|---|
| `humanoide.res` | `AnimationLibrary` com os clipes da *Universal Animation Library* 1 e 2 (Quaternius, **CC0**) com nomes em português (`parado`, `andar`, `correr`, `rolamento`, `levantar`, `soco_*`, `golpe_*`, `zumbi_*`, `comemorar`...) |
| `humanoide_leve.res` | Mesma biblioteca sem as trilhas dos dedos, usada pelos zumbis (mais barata com hordas grandes) |

- Os arquivos originais (`UAL1_Standard.fbx`, `UAL2_Standard.glb`) e suas licenças ficam em
  `recursos/modelos_3d/originais/` (pasta ignorada pelo Godot com `.gdignore`).
- As bibliotecas são geradas por `ferramentas/importar_animacoes.gd` (corrige a escala ×100 do .fbx,
  remove o movimento da raiz e renomeia os clipes).
- Por cima dos clipes, `scripts/visual/pose_procedural.gd` (um `SkeletonModifier3D`) aplica poses
  procedurais: postura no skate, grind, manobras, quedas e golpes (`scripts/jogador/animacoes_do_jogador.gd`).
- Os zumbis usam `scripts/visual/animador_de_zumbi.gd` (clipes com LOD por distância).
- `scripts/visual/rig_procedural.gd` ainda monta a Mãe do Metrô (chefe que não é humanoide).
