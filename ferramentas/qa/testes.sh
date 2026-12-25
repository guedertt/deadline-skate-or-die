#!/bin/bash
# Roda TODOS os testes: as suítes unitárias e cada cenário de integração num processo próprio
# (eles são independentes), vários ao mesmo tempo, e soma o resultado. A medição de desempenho
# roda sozinha, no fim, para os outros processos não a distorcerem.
#
# Uso:  GODOT=/caminho/Godot_console.exe ferramentas/qa/testes.sh [processos simultâneos]
#       (padrão: 12, ou o número de núcleos menos 2 se a máquina tiver menos)
#       CONTINUAR=1 retoma uma bateria interrompida: só repete o que não terminou bem (não use se o código mudou).
#       TEMPO=600 dá mais segundos a cada processo (padrão 300; máquina lenta precisa).
# Sai com 0 só se todos os processos terminaram bem. As saídas ficam em $TMPDIR/testes_bode/.
export PROJETO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
export GODOT
NUCLEOS=$(nproc 2>/dev/null || echo 4)
LIMITE=$((NUCLEOS - 2 < 12 ? NUCLEOS - 2 : 12))
SIMULTANEOS="${1:-$((LIMITE < 1 ? 1 : LIMITE))}"
export SAIDA="${TMPDIR:-/tmp}/testes_bode"
mkdir -p "$SAIDA"
[ -n "$CONTINUAR" ] || rm -f "$SAIDA"/*.txt
export TEMPO="${TEMPO:-300}"
INICIO=$(date +%s)
rodar() {
	nome="${1#--}"; nome="${nome#cenario=_}"
	[ -n "$CONTINUAR" ] && grep -qsx 'codigo 0' "$SAIDA/$nome.txt" && return
	timeout "$TEMPO" "$GODOT" --headless --path "$PROJETO" res://testes/executar_testes.tscn -- "$1" > "$SAIDA/$nome.txt" 2>&1
	echo "codigo $?" >> "$SAIDA/$nome.txt"
}
export -f rodar
# Os cenários saem da lista CENARIOS do próprio teste; os mais demorados entram primeiro.
CENARIOS=$(sed -n '/^const CENARIOS/,/\]/p' "$PROJETO/testes/jogador/teste_integracao.gd" | grep -o '"_[a-z_0-9]*"' | tr -d '"')
LISTA=$({ echo "--rapido"; for c in $CENARIOS; do echo "--cenario=$c"; done; } \
	| awk '/cutscenes|fuga|parque|chefes|partida|mapa_achados|mapa_entradas|pular_cutscenes|todas_as_fases|distribuicao|sufoco|marcos/ {print "0 " $0; next} {print "1 " $0}' | sort -s -k1,1 | cut -d' ' -f2)
echo "$LISTA" | xargs -P "$SIMULTANEOS" -I{} bash -c 'rodar "{}"'
rodar --desempenho
echo "tempo total: $(($(date +%s) - INICIO)) s"
grep -h "desempenho com" "$SAIDA/desempenho.txt"
grep -hE "SCRIPT ERROR|^ERROR|FALHOU  |Parse Error" "$SAIDA"/*.txt | grep -v "resources still in use" | sort | uniq -c | sort -rn | head -40
awk -F'[:|]' '/^Testes:/ {t += $2; v += $4; f += $6; n++} END {printf "Testes: %d | verificações: %d | falhas: %d | processos: %d\n", t, v, f, n}' "$SAIDA"/*.txt
ESPERADOS=$(($(echo "$LISTA" | wc -l) + 1))
# Erro de script aborta o teste no meio sem contar falha: também reprova.
RUINS=$({ grep -L -x 'codigo 0' "$SAIDA"/*.txt; grep -l 'SCRIPT ERROR' "$SAIDA"/*.txt; } | sort -u)
# O documento de contexto sai dos dados: se eles mudaram, ele precisa ser gerado de novo.
if command -v python >/dev/null; then (cd "$PROJETO" && python -I ferramentas/gerar_contexto.py --conferir | sed 's/^/contexto: /'; exit "${PIPESTATUS[0]}") || RUINS="$RUINS contexto"; fi
# Os números de sistemas.md também saem dos dados.
if command -v python >/dev/null; then (cd "$PROJETO" && python -I ferramentas/numeros_da_documentacao.py --conferir) || RUINS="$RUINS numeros_da_documentacao"; fi
[ -z "$RUINS" ] && [ "$(ls "$SAIDA"/*.txt | wc -l)" -eq "$ESPERADOS" ] && echo "TODOS OS TESTES PASSARAM." && exit 0
echo "HOUVE FALHA: $RUINS"
exit 1
