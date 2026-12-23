#!/bin/bash
# Abre o jogo com cópias de salvamentos antigos, cada uma numa pasta temporária, e confere que nada se perde.
# Uso: GODOT=... ferramentas/qa/jogador_antigo.sh a.json b.json ...   (exemplos em ferramentas/qa/salvamentos_antigos/)
export GRAVAR_NA_PASTA_TEMPORARIA=1  # o APPDATA aqui é temporário: pode gravar
AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJETO="$(cd "$AQUI/../.." && pwd)"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export PASTA_FOTOS="${PASTA_FOTOS:-$PROJETO/fotos_qa/jornada}"
mkdir -p "$PASTA_FOTOS" && touch "$PROJETO/fotos_qa/.gdignore"
[ $# -eq 0 ] && set -- "$AQUI"/salvamentos_antigos/*.json
for ARQUIVO in "$@"; do
	T="$(mktemp -d)/jornada_bode"
	PASTA="$T/Godot/app_userdata/DEADLINE- SKATE OR DIE"
	mkdir -p "$PASTA" && cp "$ARQUIVO" "$PASTA/salvamento.json"
	(cd "$PROJETO" && NOME="$(basename "$ARQUIVO" .json)" SALVAMENTO="$(cygpath -m "$(realpath "$ARQUIVO")")" APPDATA="$(cygpath -w "$T")" \
		timeout 120 "$GODOT" --path . --resolution 1280x720 -s "$AQUI/jogador_antigo.gd" 2>&1 | grep -E "RUIM|NADA|PROBL|continuou|vencidas|fitas|ERROR") &
done
wait
