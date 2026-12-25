#!/bin/bash
# QA visual: abre o jogo COM gráficos, roda um roteiro do capturar.gd (entradas simuladas) e salva
# capturas PNG. Não grava o salvamento do jogador.
#
# Uso (na raiz do projeto ou de qualquer lugar):
#   GODOT=/caminho/Godot_v4.8-stable_win64_console.exe ROTEIRO=loja ferramentas/qa/foto_jogo.sh
#   Variáveis opcionais: FASE=0..4  BONUS=corrimao_sem_fim|show_de_manobras|revanche_do_rei
#                        RES=1280x720  PASTA_FOTOS=<pasta> (padrão: fotos_qa/ na raiz, ignorada pelo git)
# Depois: python -I ferramentas/qa/folha.py fotos_qa/folha.png 3 2 fotos_qa/a.png fotos_qa/b.png ...
AQUI="$(cd "$(dirname "$0")" && pwd)"
PROJETO="$(cd "$AQUI/../.." && pwd)"
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (de preferência o _console.exe)}"
export PASTA_FOTOS="${PASTA_FOTOS:-$PROJETO/fotos_qa}"
mkdir -p "$PASTA_FOTOS" && touch "$PASTA_FOTOS/.gdignore"  # o Godot não importa as capturas (nem as põe no .pck)
cd "$PROJETO" || exit 1
timeout "${LIMITE:-180}" "$GODOT" --path . --resolution "${RES:-1280x720}" -s "$AQUI/capturar.gd" 2>&1 \
	| grep -iE "error|warn|foto:|folha:|medida|contagem" | grep -v "Unreferenced" | head -"${LINHAS:-40}"
