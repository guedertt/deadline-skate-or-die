#!/bin/bash
# Mede os pontos por fase com os três robôs (iniciante, médio e bom), várias partidas ao mesmo tempo, em
# prioridade baixa. Cada linha de SAIDA é uma partida em JSON; junta tudo com ferramentas/qa/tabela_de_pontos.py.
# Com CONTINUAR=1, as partidas que já estão em SAIDA não se repetem (dá para parar e retomar).
# Uso: GODOT=... PARTIDAS=20 DIFICULDADES="quebrada" FASES="0 1 2 3 4 5" PERFIS="bom medio iniciante" SAIDA=pontos.jsonl [SHAPE=id] [SKATISTA=id] ferramentas/qa/medir_pontos.sh [simultâneas]
export PROJETO="${PROJETO:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export GODOT SAIDA="${SAIDA:-/tmp/pontos.jsonl}"
[ -n "$CONTINUAR" ] || : > "$SAIDA"
touch "$SAIDA"
partida() {
	read -r PERFIL FASE DIFICULDADE SEMENTE <<< "$1"
	export PERFIL FASE DIFICULDADE SEMENTE
	grep "\"dificuldade\":\"$DIFICULDADE\"" "$SAIDA" | grep "\"fase\":$FASE," | grep "\"perfil\":\"$PERFIL\"" | grep -q "\"semente\":$SEMENTE," && return
	linha=$(timeout "${LIMITE:-1500}" "$GODOT" --headless --path "$PROJETO" -s ferramentas/qa/medir_pontos.gd 2>&1 | grep -m1 "^PONTOS" | cut -c8-)
	[ -n "$linha" ] && echo "$linha" >> "$SAIDA" || echo "SEM RESULTADO: $1"
}
export -f partida
for s in $(seq 1 "${PARTIDAS:-20}"); do for d in ${DIFICULDADES:-quebrada}; do for f in ${FASES:-5 4 3 2 1 0}; do for p in ${PERFIS:-bom medio iniciante}; do
	echo "$p $f $d $((s + ${PRIMEIRA:-0}))"
done; done; done; done | xargs -P "${1:-8}" -I{} bash -c 'partida "{}"'
echo "$(wc -l < "$SAIDA") partidas em $SAIDA"
