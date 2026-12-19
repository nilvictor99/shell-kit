#!/bin/sh
set -eu

# Instalador global del conjunto shell-kit (sh puro; Python3 solo edita JSONC).
# Uso:
#   sh install.sh --dry-run
#   sh install.sh
#   sh install.sh --uninstall
#   OPENCODE_CONFIG_DIR=/tmp/opencode/config sh install.sh --dry-run

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

CONFIG_DIR="${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}"
DRY=0
UNINSTALL=0

usage() { sed -n '2,8p' "$0"; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --config-dir) CONFIG_DIR="${2:?--config-dir requiere ruta}"; shift 2 ;;
    --config-dir=*) CONFIG_DIR="${1#--config-dir=}"; shift ;;
    -h|--help) usage 0 ;;
    *) printf 'Opción desconocida: %s\n' "$1" >&2; usage 1 ;;
  esac
done

set -- --root "$SCRIPT_DIR" --config-dir "$CONFIG_DIR"
[ "$DRY" -eq 1 ] && set -- "$@" --dry-run
[ "$UNINSTALL" -eq 1 ] && set -- "$@" --uninstall

exec python3 "$SCRIPT_DIR/scripts/install_skill_library.py" "$@"
