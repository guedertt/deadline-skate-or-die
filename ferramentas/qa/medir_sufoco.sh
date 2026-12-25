#!/bin/bash
# Quantas vezes o robô bom e o médio chegam ao amanhecer, por fase e dificuldade (alvos no fim da tabela).
# Uso: GODOT=... PARTIDAS=20 DIFICULDADES="role quebrada deadline" FASES="0 1 2 3 4 5" PERFIS="bom medio" SAIDA=sufoco.jsonl ferramentas/qa/medir_sufoco.sh [simultâneas]
# Com CONTINUAR=1 só joga o que falta. PESOS="a,b,c,d" e CURA="a,b,c" trocam a curva só na medição (uma dificuldade por vez).
export PROJETO="${PROJETO:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export GODOT SAIDA="${SAIDA:-/tmp/sufoco.jsonl}"
[ -n "$CONTINUAR" ] || : > "$SAIDA"
touch "$SAIDA"
partida() {
	read -r PERFIL FASE DIFICULDADE SEMENTE <<< "$1"
	export PERFIL FASE DIFICULDADE SEMENTE
	grep "\"dificuldade\":\"$DIFICULDADE\"" "$SAIDA" | grep "\"fase\":$FASE," | grep "\"perfil\":\"$PERFIL\"" | grep -q "\"semente\":$SEMENTE," && return
	linha=$(timeout "${LIMITE:-1500}" "$GODOT" --headless --path "$PROJETO" -s ferramentas/qa/medir_sufoco.gd 2>&1 | grep -m1 "^SUFOCO" | cut -c8-)
	[ -n "$linha" ] && echo "$linha" >> "$SAIDA" || echo "SEM RESULTADO: $1"
}
export -f partida
for s in $(seq 1 "${PARTIDAS:-20}"); do for d in ${DIFICULDADES:-role quebrada deadline}; do for f in ${FASES:-5 4 3 2 1 0}; do for p in ${PERFIS:-bom medio}; do
	echo "$p $f $d $s"
done; done; done; done | xargs -P "${1:-8}" -I{} bash -c 'partida "{}"'
python -I - "$SAIDA" <<'P'
import json, sys
from collections import defaultdict
g = defaultdict(list)
for l in open(sys.argv[1], encoding="utf-8"):
    m = json.loads(l)
    g[m["perfil"], m["dificuldade"], m["fase"]].append(m)
ALVO = {("bom", "role"): "30-40%", ("bom", "quebrada"): "10-15%", ("bom", "deadline"): "3-8%", ("medio", "role"): "ate 10%", ("medio", "quebrada"): "2%", ("medio", "deadline"): "0%"}
for p in ("bom", "medio"):
    for d in ("role", "quebrada", "deadline"):
        linha, todos = [], []
        for f in range(6):
            r = g.get((p, d, f), [])
            todos += r
            linha.append("%3d%% %3ds" % (100 * sum(m["amanheceu"] for m in r) / len(r), sorted(m["aguentou"] for m in r)[len(r) // 2]) if r else "   -     ")
        if todos:
            print("%-6s %-9s %s | %.0f%% de %d (alvo %s)" % (p, d, "  ".join(linha), 100 * sum(m["amanheceu"] for m in todos) / len(todos), len(todos), ALVO[p, d]))
P
