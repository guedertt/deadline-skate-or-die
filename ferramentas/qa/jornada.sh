#!/bin/bash
# A jornada do jogador novo inteira, com gráficos, teclas de verdade e um salvamento novo numa pasta
# temporária (APPDATA redirecionado): o salvamento do jogador não é tocado. Uns 3 minutos.
# COMPLETA=1 LIMITE=2700 joga a corrida inteira (seis fases, cinco bônus, virada de ciclo).
# Uso: GODOT=... ferramentas/qa/jornada.sh      (fotos em fotos_qa/jornada/)
export GRAVAR_NA_PASTA_TEMPORARIA=1  # o APPDATA aqui é temporário: pode gravar
AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJETO="$(cd "$AQUI/../.." && pwd)"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export PASTA_FOTOS="${PASTA_FOTOS:-$PROJETO/fotos_qa/jornada}"
mkdir -p "$PASTA_FOTOS" && touch "$PROJETO/fotos_qa/.gdignore"
TEMPORARIA="$(mktemp -d)/jornada_bode"
mkdir -p "$TEMPORARIA"
cd "$PROJETO" || exit 1
APPDATA="$(cygpath -w "$TEMPORARIA")" timeout "${LIMITE:-540}" "$GODOT" --path . --resolution "${RES:-1280x720}" -s "$AQUI/jornada.gd" 2>&1 \
	| grep --line-buffered -vE "^Godot|Vulkan|^$|Unreferenced|resources still in use"
