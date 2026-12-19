#!/bin/sh
set -eu

# Launcher de inicio: elige dev/build/preview y usa el PM detectado.
# Uso:
#   sh start-app.sh --to /ruta/a/mi-app --script dev
#   sh start-app.sh --dry-run /ruta/a/mi-app
#   sh start-app.sh --list

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/../lib/common.sh"

TARGET=""
SCRIPT_NAME=""
PM=""
DRY=0
LIST=0

usage() { sed -n '2,9p' "$0"; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --to) TARGET="${2:?--to requiere ruta}"; shift 2 ;;
    --to=*) TARGET="${1#--to=}"; shift ;;
    --script) SCRIPT_NAME="${2:?--script requiere nombre}"; shift 2 ;;
    --script=*) SCRIPT_NAME="${1#--script=}"; shift ;;
    --pm) PM="${2:?--pm requiere npm|pnpm|yarn|bun}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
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
    sk_err "Falta destino. Usa: sh start-app.sh --to /ruta/a/mi-app"
    exit 1
  fi
fi

TARGET=$(CDPATH= cd -- "$TARGET" 2>/dev/null && pwd) || {
  sk_err "No existe el directorio destino: $TARGET"
  exit 1
}

if ! sk_is_js_project "$TARGET"; then
  sk_err "No se detectó proyecto JS/TS en: $TARGET"
  exit 1
fi

PM_BIN=$(sk_detect_pm "$TARGET" "$PM")
if [ "$PM_BIN" = "none" ]; then
  sk_err "No se detectó gestor de paquetes. Usa --pm npm|pnpm|yarn|bun."
  exit 1
fi

if [ -z "$SCRIPT_NAME" ]; then
  if [ -t 0 ]; then
    sk_log "Scripts sugeridos:"
    sk_log "  1) dev"
    sk_log "  2) build"
    sk_log "  3) preview"
    printf 'Elige [1/2/3] (default 1): ' >&2
    IFS= read -r _sk_choice || _sk_choice=1
    case "$_sk_choice" in
      2) SCRIPT_NAME="build" ;;
      3) SCRIPT_NAME="preview" ;;
      *) SCRIPT_NAME="dev" ;;
    esac
  else
    SCRIPT_NAME="dev"
  fi
fi

case "$SCRIPT_NAME" in
  *[!A-Za-z0-9_-]*) sk_err "Nombre de script inválido: $SCRIPT_NAME"; exit 1 ;;
  '') sk_err "Nombre de script vacío"; exit 1 ;;
esac

sk_log "==> start-app"
sk_log "   destino: $TARGET"
sk_log "   script:  $SCRIPT_NAME ($PM_BIN)"
sk_run_in "$TARGET" "$PM_BIN" run "$SCRIPT_NAME"
