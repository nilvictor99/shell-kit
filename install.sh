#!/bin/sh
set -eu

# Instalador global del conjunto shell-kit (sh puro; Python3 solo edita JSONC).
# Uso:
#   sh install.sh                       # menú si ya está instalado
#   sh install.sh --force               # reinstalar/actualizar sin preguntar
#   sh install.sh --keep                # mantener instalación previa, sin cambios
#   sh install.sh --uninstall           # quitar el conjunto
#   sh install.sh --dry-run             # previsualizar
#   OPENCODE_CONFIG_DIR=/tmp/opencode/config sh install.sh --dry-run

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib/common.sh"

SKILL_PY="$SCRIPT_DIR/scripts/install_skill_library.py"
CONFIG_DIR="${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}"
DRY=0
UNINSTALL=0
FORCE=0
KEEP=0

usage() { sed -n '2,10p' "$0"; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --force) FORCE=1; shift ;;
    --keep) KEEP=1; shift ;;
    --config-dir) CONFIG_DIR="${2:?--config-dir requiere ruta}"; shift 2 ;;
    --config-dir=*) CONFIG_DIR="${1#--config-dir=}"; shift ;;
    -h|--help) usage 0 ;;
    *) sk_err "Opción desconocida: $1"; usage 1 ;;
  esac
done

run_python() {
  python3 "$SKILL_PY" --root "$SCRIPT_DIR" --config-dir "$CONFIG_DIR" "$@"
}

already_installed() {
  [ "$(run_python --check 2>/dev/null)" = "yes" ]
}

if already_installed && [ "$UNINSTALL" -eq 0 ] && [ "$FORCE" -eq 0 ] && [ "$KEEP" -eq 0 ]; then
  if [ -t 0 ]; then
    sk_log ""
    sk_log "Ya existe una instalación de shell-kit en: $CONFIG_DIR"
    sk_log "  1) Reinstalar/actualizar"
    sk_log "  2) Mantener como está"
    sk_log "  3) Desinstalar"
    printf 'Elige [1/2/3] (default 2): ' >&2
    IFS= read -r choice || choice=2
    case "$choice" in
      1) FORCE=1 ;;
      3) UNINSTALL=1 ;;
      *) KEEP=1 ;;
    esac
  else
    sk_log "Ya existe una instalación de shell-kit en: $CONFIG_DIR"
    sk_log "Sin TTY: no se reinstala. Usa --force, --keep o --uninstall."
    exit 0
  fi
fi

if [ "$KEEP" -eq 1 ] && [ "$UNINSTALL" -eq 0 ] && [ "$FORCE" -eq 0 ]; then
  sk_log "Instalación previa mantenida; sin cambios."
  exit 0
fi

set --
[ "$DRY" -eq 1 ] && set -- "$@" --dry-run
[ "$UNINSTALL" -eq 1 ] && set -- "$@" --uninstall

run_python "$@"
