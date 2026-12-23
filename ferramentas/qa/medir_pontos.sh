#!/bin/bash
# Mede os pontos por fase com os três robôs (iniciante, médio e bom), várias partidas ao mesmo tempo, em
# prioridade baixa. Cada linha de SAIDA é uma partida em JSON; junta tudo com ferramentas/qa/tabela_de_pontos.py.
# Uso: GODOT=... PARTIDAS=20 DIFICULDADES="quebrada" FASES="0 1 2 3 4 5" SAIDA=pontos.jsonl ferramentas/qa/medir_pontos.sh [simultâneas]
export PROJETO="${PROJETO:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export GODOT SAIDA="${SAIDA:-/tmp/pontos.jsonl}"
: > "$SAIDA"
partida() {
	read -r PERFIL FASE DIFICULDADE SEMENTE <<< "$1"
	export PERFIL FASE DIFICULDADE SEMENTE
	linha=$(timeout 400 "$GODOT" --headless --path "$PROJETO" -s ferramentas/qa/medir_pontos.gd 2>&1 | grep -m1 "^PONTOS" | cut -c8-)
	[ -n "$linha" ] && echo "$linha" >> "$SAIDA" || echo "SEM RESULTADO: $1"
}
export -f partida
for s in $(seq 1 "${PARTIDAS:-20}"); do for d in ${DIFICULDADES:-quebrada}; do for f in ${FASES:-0 1 2 3 4 5}; do for p in iniciante medio bom; do
	echo "$p $f $d $((s + ${PRIMEIRA:-0}))"
done; done; done; done | xargs -P "${1:-8}" -I{} bash -c 'partida "{}"'
echo "$(wc -l < "$SAIDA") partidas em $SAIDA"
