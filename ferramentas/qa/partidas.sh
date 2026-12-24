#!/bin/bash
# Partida inteira com o robô (hordas, minichefe, chefe, Sufoco, amanhecer) nas 6 fases com os 6 skatistas,
# passando pelas 3 dificuldades e pelo ciclo 2: 36 partidas, várias ao mesmo tempo (uns 3 minutos).
# Uso: GODOT=... ferramentas/qa/partidas.sh [processos simultâneos, padrão 8]
export PROJETO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export GODOT SAIDA="${TMPDIR:-/tmp}/partidas_bode"
mkdir -p "$SAIDA" && rm -f "$SAIDA"/*.txt
partida() {
	IFS=, read -r FASE PERSONAGEM DIFICULDADE CICLO <<< "$1"
	export PERSONAGEM DIFICULDADE CICLO
	timeout 200 "$GODOT" --headless --path "$PROJETO" res://testes/executar_testes.tscn -- "--cenario=_partida_robo_$FASE" > "$SAIDA/$1.txt" 2>&1
	RESUMO=$(grep "^Testes:" "$SAIDA/$1.txt")
	grep -qE "SCRIPT ERROR|falhas: [1-9]" "$SAIDA/$1.txt" || [ -z "$RESUMO" ] && echo "RUIM $1 $RESUMO" && grep -hE "SCRIPT ERROR|FALHOU  " "$SAIDA/$1.txt" | sort | uniq -c | head -5 && return
	echo "ok $1"
}
export -f partida
SKATISTAS=(bode rata tijolo corre marrom fominha)
MODOS=("role,0" "quebrada,0" "deadline,0" "quebrada,1")
for f in 1 2 3 4 5 6; do
	for s in 0 1 2 3 4 5; do
		echo "$f,${SKATISTAS[$s]},${MODOS[$(((f + s) % 4))]}"
	done
done | xargs -P "${1:-8}" -I{} bash -c 'partida "{}"' | sort
