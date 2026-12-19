#!/bin/sh
set -eu

# Launcher corto: sin argumentos abre menú de proyectos y acciones.
# Uso:
#   sh launcher.sh                     # menú interactivo
#   sh launcher.sh --list              # solo listar proyectos detectados
#   sh launcher.sh /ruta/a/mi-app      # atajo de --to
#   sh launcher.sh --to /ruta/a/mi-app

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/../lib/common.sh"

TARGET=""
LIST=0

usage() { sed -n '2,9p' "$0"; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --to) TARGET="${2:?--to requiere ruta}"; shift 2 ;;
    --to=*) TARGET="${1#--to=}"; shift ;;
    --list) LIST=1; shift ;;
    -h|--help) usage 0 ;;
    -*)
      sk_err "Opción desconocida: $1"
      usage 1
      ;;
    *)
      if [ -z "$TARGET" ]; then TARGET="$1"; shift
      else sk_err "Argumento extra: $1"; usage 1; fi
      ;;
  esac
done

if [ "$LIST" -eq 1 ]; then
  _sk_roots="${SHELL_KIT_PROJECT_ROOTS:-$HOME/app $HOME/projects $HOME/dev $HOME/src}"
  # shellcheck disable=SC2086
  sk_scan_roots $_sk_roots | while IFS= read -r _sk_path; do
    sk_display_path "$_sk_path"
  done
  exit 0
fi

if [ -z "$TARGET" ]; then
  if [ -t 0 ]; then
    TARGET=$(sk_pick_target) || exit 1
    [ -n "$TARGET" ] || { sk_err "Sin selección."; exit 1; }
  else
    sk_err "Falta destino. Usa: sh launcher.sh --to /ruta/a/mi-app"
    exit 1
  fi
fi

TARGET=$(CDPATH= cd -- "$TARGET" 2>/dev/null && pwd) || {
  sk_err "No existe el directorio destino: $TARGET"
  exit 1
}

if ! sk_is_js_project "$TARGET"; then
  sk_err "No se detectó proyecto JS/TS en: $TARGET"
  sk_err "Esperaba package.json, tsconfig.json, jsconfig.json o deno.json."
  exit 1
fi

sk_log "==> launcher"
sk_log "   destino: $TARGET"

if [ -t 0 ]; then
  sk_log ""
  sk_log "Acciones:"
  sk_log "  1) instalar paquete (installer.sh)"
  sk_log "  2) iniciar app (start-app.sh)"
  sk_log "  3) solo mostrar destino"
  printf 'Elige [1/2/3] (default 3): ' >&2
  IFS= read -r _sk_action || _sk_action=3
  case "$_sk_action" in
    1) exec sh "$SCRIPT_DIR/installer.sh" --to "$TARGET" ;;
    2) exec sh "$SCRIPT_DIR/../examples/start-app.sh" --to "$TARGET" ;;
    *) sk_log "Seleccionado: $TARGET" ;;
  esac
else
  sk_log "   modo: no interactivo (usa --list/--to desde un agente)"
fi
