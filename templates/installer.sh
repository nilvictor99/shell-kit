#!/bin/sh
set -eu

# Instalador modular de paquete local.
# Uso:
#   sh installer.sh --source /ruta/al/paquete --to /ruta/a/mi-app
#   sh installer.sh --copy --to /ruta/a/mi-app      # sin Node/PM
#   sh installer.sh --dry-run --to /ruta/a/mi-app
#   sh installer.sh --uninstall --to /ruta/a/mi-app
#   sh installer.sh --list

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/../lib/common.sh"

TARGET=""
SOURCE_DIR="$SCRIPT_DIR"
PM=""
MODE=""
MODE_SET=0
DRY=0
UNINSTALL=0
LIST=0
PKG_NAME=""
VENDOR_DIR=""

usage() { sed -n '2,10p' "$0"; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --to) TARGET="${2:?--to requiere ruta}"; shift 2 ;;
    --to=*) TARGET="${1#--to=}"; shift ;;
    --source) SOURCE_DIR="${2:?--source requiere ruta}"; shift 2 ;;
    --source=*) SOURCE_DIR="${1#--source=}"; shift ;;
    --name) PKG_NAME="${2:?--name requiere nombre}"; shift 2 ;;
    --name=*) PKG_NAME="${1#--name=}"; shift ;;
    --pm) PM="${2:?--pm requiere npm|pnpm|yarn|bun}"; shift 2 ;;
    --pm=*) PM="${1#--pm=}"; shift ;;
    --copy|--vendor) MODE="copy"; MODE_SET=1; shift ;;
    --vendor-dir) VENDOR_DIR="${2:?--vendor-dir requiere ruta relativa}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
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

SOURCE_DIR=$(CDPATH= cd -- "$SOURCE_DIR" 2>/dev/null && pwd) || {
  sk_err "No existe el directorio origen: $SOURCE_DIR"
  exit 1
}

if [ -z "$PKG_NAME" ]; then PKG_NAME=$(basename "$SOURCE_DIR"); fi
if [ -z "$VENDOR_DIR" ]; then VENDOR_DIR="vendor/$PKG_NAME"; fi

if [ -z "$TARGET" ]; then
  if [ -t 0 ]; then
    TARGET=$(sk_pick_target) || exit 1
    [ -n "$TARGET" ] || { sk_err "Sin selección."; exit 1; }
    if [ "$MODE_SET" -eq 0 ]; then
      sk_log ""
      sk_log "Modo de instalación:"
      sk_log "  1) package (file:) - usa gestor detectado"
      sk_log "  2) copy (vendor)   - estable, sin Node/PM"
      printf 'Elige [1/2] (default 1): ' >&2
      IFS= read -r _sk_mode || _sk_mode=1
      case "$_sk_mode" in 2) MODE="copy" ;; *) MODE="package" ;; esac
    fi
  else
    sk_err "Falta destino. Usa: sh installer.sh --to /ruta/a/mi-app"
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

if [ -z "$MODE" ]; then MODE="package"; fi

sk_log "==> $PKG_NAME"
sk_log "   origen:  $SOURCE_DIR"
sk_log "   destino: $TARGET"
sk_log "   modo:    $MODE"

DEST="$TARGET/$VENDOR_DIR"
case "$DEST" in
  "$TARGET"/*) : ;;
  *) sk_err "vendor-dir debe ser relativo al destino: $VENDOR_DIR"; exit 1 ;;
esac

if [ "$MODE" = "copy" ]; then
  if [ "$UNINSTALL" -eq 1 ]; then
    if [ -d "$DEST" ]; then
      if [ "$DRY" -eq 1 ]; then
        sk_log "   [dry-run] rm -rf $DEST"
      else
        rm -rf "$DEST"
        sk_log "   eliminado: $DEST"
      fi
    else
      sk_log "   no existe: $DEST"
    fi
    exit 0
  fi

  [ -f "$SOURCE_DIR/index.js" ] || {
    sk_err "Falta $SOURCE_DIR/index.js; revisa --source."
    exit 1
  }

  if [ "$DRY" -eq 1 ]; then
    sk_log "   [dry-run] copiar runtime a $DEST"
  else
    mkdir -p "$DEST"
    for _sk_file in index.js index.d.ts tokens.css package.json LICENSE README.md; do
      [ -f "$SOURCE_DIR/$_sk_file" ] && cp "$SOURCE_DIR/$_sk_file" "$DEST/"
    done
    for _sk_dir in svg react; do
      [ -d "$SOURCE_DIR/$_sk_dir" ] && cp -R "$SOURCE_DIR/$_sk_dir" "$DEST/"
    done
    sk_log "   copiado a: $DEST"
  fi

  sk_log ""
  sk_log "Importa desde la ruta vendor (sin package manager):"
  sk_log "  import { CATALOG, svgMarkup } from './$VENDOR_DIR/index.js';"
  sk_log "  import { Decor } from './$VENDOR_DIR/react/Decor.js';"
  sk_log "  import './$VENDOR_DIR/tokens.css';"
  exit 0
fi

case "$PM" in
  ''|npm|pnpm|yarn|bun) : ;;
  *) sk_err "PM no soportado: $PM"; exit 1 ;;
esac

PM_BIN=$(sk_detect_pm "$TARGET" "$PM")
if [ "$PM_BIN" = "none" ]; then
  sk_err "No se encontró npm/pnpm/yarn/bun en el destino."
  sk_err "Opciones: instala un gestor o usa: sh installer.sh --copy --to $TARGET"
  exit 1
fi

if [ "$UNINSTALL" -eq 1 ]; then
  case "$PM_BIN" in
    pnpm) sk_run_in "$TARGET" pnpm remove "$PKG_NAME" ;;
    yarn) sk_run_in "$TARGET" yarn remove "$PKG_NAME" ;;
    bun) sk_run_in "$TARGET" bun remove "$PKG_NAME" ;;
    npm) sk_run_in "$TARGET" npm uninstall "$PKG_NAME" ;;
    *) sk_err "PM no soportado: $PM_BIN"; exit 1 ;;
  esac
  sk_log "Listo."
  exit 0
fi

case "$PM_BIN" in
  pnpm) sk_run_in "$TARGET" pnpm add "file:$SOURCE_DIR" ;;
  yarn) sk_run_in "$TARGET" yarn add "file:$SOURCE_DIR" ;;
  bun) sk_run_in "$TARGET" bun add "file:$SOURCE_DIR" ;;
  npm) sk_run_in "$TARGET" npm install --save "file:$SOURCE_DIR" ;;
  *) sk_err "PM no soportado: $PM_BIN"; exit 1 ;;
esac

sk_log ""
sk_log "Listo. $PKG_NAME quedó instalado en $TARGET"
sk_log "  import { CATALOG, svgMarkup } from '$PKG_NAME';"
sk_log "  import { Decor } from '$PKG_NAME/react';"
sk_log "  import '$PKG_NAME/tokens.css';"
sk_log "Nota: modo file: apunta a $SOURCE_DIR. Para independencia total usa --copy."
