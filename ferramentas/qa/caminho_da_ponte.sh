#!/bin/bash
# Percorre o caminho real que abre cada ponte (fase, chefe, Sufoco, resultado, cutscene, mapa, travessia), em
# processos simultâneos, cada um com um salvamento novo numa pasta temporária.
# Uso: GODOT=... ferramentas/qa/caminho_da_ponte.sh                    (todas as combinações, no projeto)
#      JOGO="executavel/X.exe" ferramentas/qa/caminho_da_ponte.sh      (no executável exportado)
#      ferramentas/qa/caminho_da_ponte.sh "0 amanheceu sair enter pular"   (só esta)
#      SALVAMENTO=copia.json ferramentas/qa/caminho_da_ponte.sh "1 salvo mapa continuar pular"   (um salvamento que já existe)
export GRAVAR_NA_PASTA_TEMPORARIA=1  # o APPDATA aqui é temporário: pode gravar
export AQUI="$(cd "$(dirname "$0")" && pwd)"
export PROJETO="$(cd "$AQUI/../.." && pwd)"
export JOGO="${JOGO:-}"
export SAIDA="${TMPDIR:-/tmp}/ponte_bode"
mkdir -p "$SAIDA" && rm -f "$SAIDA"/*.txt
export ROBO="$(cygpath -m "$AQUI/caminho_da_ponte.gd")"
if [ -n "$JOGO" ]; then
	# Cópia do exportado com o robô ligado por fora: o executável de verdade não muda.
	export COPIA="$(mktemp -d)"
	cp "$JOGO" "${JOGO%.exe}.pck" "$COPIA/"
	printf '[autoload]\n\nRobo="*%s"\n' "$ROBO" > "$COPIA/override.cfg"
fi
um() {
	read -r FASE FIM BOTAO VOLTA CUTSCENE <<< "$1"
	export FASE FIM BOTAO VOLTA CUTSCENE
	pasta="$(mktemp -d)/jornada_bode"; mkdir -p "$pasta"
	if [ -n "$SALVAMENTO" ]; then
		mkdir -p "$pasta/Godot/app_userdata/DEADLINE- SKATE OR DIE"
		cp "$SALVAMENTO" "$pasta/Godot/app_userdata/DEADLINE- SKATE OR DIE/salvamento.json"
	fi
	export APPDATA="$(cygpath -w "$pasta")"
	saida="$SAIDA/${1// /_}.txt"
	if [ -n "$JOGO" ]; then
		timeout "${LIMITE:-110}" "$COPIA/$(basename "$JOGO")" --headless > "$saida" 2>&1
	else
		timeout "${LIMITE:-110}" "$GODOT" --headless --path "$PROJETO" -s "$(cygpath -m "$AQUI/rodar_robo.gd")" > "$saida" 2>&1
	fi
	grep -hE "^CAMINHO|SCRIPT ERROR|foco em" "$saida" || echo "SEM RESULTADO: $1"
}
export -f um
if [ $# -gt 0 ]; then
	printf '%s\n' "$@"
else
	for f in 0 1 2 3 4 5; do for fim in amanheceu saiu caiu; do echo "$f $fim mapa continuar pular"; done; echo "$f fechou sair continuar pular"; done
	echo "0 amanheceu sair continuar pular"; echo "0 amanheceu sair enter pular"; echo "0 caiu sair continuar assistir"; echo "0 saiu mapa continuar assistir"
	echo "2 amanheceu sair enter pular"; echo "5 amanheceu sair enter pular"
fi | xargs -P "${SIMULTANEOS:-6}" -I{} bash -c 'um "{}"'
