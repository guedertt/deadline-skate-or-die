#!/bin/bash
# Vitrine dos bonecos (skatistas, zumbis e chefes lado a lado) para conferir os modelos.
# Uso: GODOT=/caminho/Godot_v4.8-stable_win64_console.exe VITRINE=humanos|zumbis|chefes|perto ferramentas/qa/vitrine.sh
AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJETO="$(cd "$AQUI/../.." && pwd)"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (de preferência o _console.exe)}"
export PASTA_FOTOS="${PASTA_FOTOS:-$PROJETO/fotos_qa}"
mkdir -p "$PASTA_FOTOS" && touch "$PASTA_FOTOS/.gdignore"  # o Godot não importa as capturas (nem as põe no .pck)
cd "$PROJETO" || exit 1
timeout 120 "$GODOT" --path . --resolution "${RES:-1600x900}" -s "$AQUI/vitrine.gd" 2>&1 \
	| grep -iE "error|warn|foto:" | grep -v "Unreferenced" | head -30
