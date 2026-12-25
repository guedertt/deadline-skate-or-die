#!/bin/bash
# Quantas vezes cada robô vence a fase (morrendo de verdade), quando saem as três primeiras cartas e quanto duram os chefes.
# Uso: GODOT=... PARTIDAS=20 DIFICULDADES="quebrada" FASES="0 1 2 3 4 5" PERFIS="medio" SKATISTA=bode SAIDA=vitorias.jsonl ferramentas/qa/medir_vitorias.sh [simultâneas]
# Com CONTINUAR=1 só joga o que falta.
export PROJETO="${PROJETO:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export GODOT SAIDA="${SAIDA:-/tmp/vitorias.jsonl}"
[ -n "$CONTINUAR" ] || : > "$SAIDA"
touch "$SAIDA"
partida() {
	read -r PERFIL FASE DIFICULDADE SEMENTE <<< "$1"
	export PERFIL FASE DIFICULDADE SEMENTE
	grep "\"dificuldade\":\"$DIFICULDADE\"" "$SAIDA" | grep "\"fase\":$FASE," | grep "\"perfil\":\"$PERFIL\"" | grep -q "\"semente\":$SEMENTE," && return
	linha=$(timeout "${LIMITE:-1500}" "$GODOT" --headless --path "$PROJETO" -s ferramentas/qa/medir_vitorias.gd 2>&1 | grep -m1 "^VITORIA" | cut -c9-)
	[ -n "$linha" ] && echo "$linha" >> "$SAIDA" || echo "SEM RESULTADO: $1"
}
export -f partida
for s in $(seq 1 "${PARTIDAS:-20}"); do for d in ${DIFICULDADES:-quebrada}; do for f in ${FASES:-5 4 3 2 1 0}; do for p in ${PERFIS:-medio}; do
	echo "$p $f $d $s"
done; done; done; done | xargs -P "${1:-8}" -I{} bash -c 'partida "{}"'
python -I - "$SAIDA" <<'P'
import json, sys
from collections import defaultdict
g = defaultdict(list)
for l in open(sys.argv[1], encoding="utf-8"):
    m = json.loads(l)
    g[m["perfil"], m["dificuldade"], m["fase"]].append(m)
def meio(r, k):
    v = sorted(m[k] for m in r if m[k])
    return v[len(v) // 2] if v else 0
print("perfil     dificuldade fase  venceu        3 cartas  nivel no chefe  mini   chefe  morre em  golpes")
for (p, d, f), r in sorted(g.items(), key=lambda x: (x[0][0], x[0][1], x[0][2])):
    print("%-10s %-11s %d     %3.0f%% de %-3d   %4d s    %3d             %3d s  %3d s  %4d s    %d" % (p, d, f + 1, 100 * sum(m["venceu"] for m in r) / len(r), len(r), meio(r, "tres_cartas"),
          meio(r, "nivel_no_chefe"), meio(r, "mini"), meio(r, "chefe"), meio([m for m in r if not m["venceu"]], "tempo"), meio(r, "golpes_levados")))
P
