#!/bin/bash
# Exporta o jogo para Android (APK assinado). Uso: GODOT=... ferramentas/exportar_celular.sh [saida.apk]
# Precisa do Java 17, do SDK do Android e dos modelos android_*.apk do Godot (documentacao/celular.md).
# A chave fica FORA do projeto e nunca vai para o git: sem ela, uma versão nova não atualiza a instalada.
set -e
: "${GODOT:?defina GODOT com o caminho do Godot 4.8 (_console.exe)}"
cd "$(dirname "$0")/.."
CHAVES="$(cygpath -m "${CHAVES:-$APPDATA/Godot/keystores}")"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$CHAVES/deadline_celular.keystore"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="deadline"
GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(cat "$CHAVES/deadline_celular.senha.txt")"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
SAIDA="${1:-executavel/DEADLINE - SKATE OR DIE 6.3 celular.apk}"
rm -rf .godot/exported
"$GODOT" --headless --path . --export-release "${PREDEFINICAO:-Android}" "$SAIDA" 2>&1 | grep -iE -A3 "error|warn|cannot|fail|missing" || true
ls -la "$SAIDA"
