#!/bin/bash
# Roda a jornada do jogador novo, ou a conferência de um salvamento, DENTRO do executável exportado (numa cópia dele, com
# APPDATA temporário). O robô é o mesmo do projeto: aqui ele só vira um Node, ligado por override.cfg.
# Uso: JOGO="executavel/X.exe" ferramentas/qa/no_executavel.sh jornada
#      JOGO="executavel/X.exe" ferramentas/qa/no_executavel.sh jogador_antigo salvamento.json
export GRAVAR_NA_PASTA_TEMPORARIA=1  # o APPDATA aqui é temporário: pode gravar
AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJETO="$(cd "$AQUI/../.." && pwd)"
: "${JOGO:?defina JOGO com o executável exportado}"
ROBO="${1:?jornada ou jogador_antigo}"
export PASTA_FOTOS="${PASTA_FOTOS:-$PROJETO/fotos_qa/no_executavel}"
mkdir -p "$PASTA_FOTOS"
COPIA="$(mktemp -d)"
cp "$JOGO" "${JOGO%.exe}.pck" "$COPIA/"
{
	echo 'extends Node'
	sed -e '/^extends SceneTree/d' -e 's/^func _initialize() -> void:/func _ready() -> void:\n\tprocess_mode = Node.PROCESS_MODE_ALWAYS/' \
		-e "s#res://testes/partida_simulada.gd#$(cygpath -m "$COPIA")/partida_simulada.gd#" "$AQUI/$ROBO.gd"
	cat <<'G'


var root: Window:
	get: return get_tree().root
var current_scene: Node:
	get: return get_tree().current_scene
var paused: bool:
	get: return get_tree().paused
var process_frame: Signal:
	get: return get_tree().process_frame


func create_timer(t: float, sempre := true, fisica := false, real := false) -> SceneTreeTimer:
	return get_tree().create_timer(t, sempre, fisica, real)


func change_scene_to_file(caminho: String) -> void:
	get_tree().change_scene_to_file(caminho)


func quit(codigo := 0) -> void:
	get_tree().quit(codigo)
G
} > "$COPIA/robo.gd"
printf '[autoload]\n\nRobo="*%s"\n' "$(cygpath -m "$COPIA/robo.gd")" > "$COPIA/override.cfg"
# As classes dos testes não vão no executável: o robô que joga leva as dele.
{
	cat "$PROJETO/testes/partida_simulada.gd"
	printf '\nconst ReguaDeForca := preload("%s")\n' "$(cygpath -m "$COPIA")/regua_de_forca.gd"
} > "$COPIA/partida_simulada.gd"
{
	sed -e '/^class_name /d' -e 's/PartidaSimulada\.//g' "$PROJETO/testes/regua_de_forca.gd"
	sed -nE '/^const (COMBO|INTERVALO|RESPIRO)/p' "$PROJETO/testes/partida_simulada.gd"
} > "$COPIA/regua_de_forca.gd"
T="$(mktemp -d)/jornada_bode"
PASTA="$T/Godot/app_userdata/DEADLINE- SKATE OR DIE"
mkdir -p "$PASTA"
if [ -n "$2" ]; then
	cp "$2" "$PASTA/salvamento.json"
	export NOME="$(basename "$2" .json)" SALVAMENTO="$(cygpath -m "$(realpath "$2")")"
fi
cd "$COPIA" || exit 1
APPDATA="$(cygpath -w "$T")" timeout "${LIMITE:-540}" "./$(basename "$JOGO")" --resolution "${RES:-1280x720}" 2>&1 | tr -d '\r' \
	| grep -vE "^Godot|Vulkan|^$|Unreferenced|resources still in use"
