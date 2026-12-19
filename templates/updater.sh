#!/bin/sh
set -eu

# Actualizador de paquetes locales instalados con shell-kit.
# Detecta cambios entre el origen (paquete local) y el destino (proyecto JS/TS)
# y los aplica. Sirve para paquetes mantenidos manualmente, sin publicar en npm.
#
# Uso:
#   sh updater.sh --list                         # instalaciones detectadas (modo copy)
#   sh updater.sh --check --to /ruta/proyecto    # ¿hay cambios pendientes?
#   sh updater.sh --update --to /ruta/proyecto   # aplica cambios si los hay
#   sh updater.sh --update --dry-run --to /ruta/proyecto
#   sh updater.sh --uninstall --to /ruta/proyecto

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/../lib/common.sh"

TARGET=""
SOURCE_DIR=""
MODE=""
MODE_SET=0
DRY=0
UNINSTALL=0
LIST=0
CHECK=0
UPDATE=0
PKG_NAME=""
VENDOR_DIR=""

usage() { sed -n '2,11p' "$0"; exit "${1:-0}"; }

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
    --package) MODE="package"; MODE_SET=1; shift ;;
    --vendor-dir) VENDOR_DIR="${2:?--vendor-dir requiere ruta relativa}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --list) LIST=1; shift ;;
    --check) CHECK=1; shift ;;
    --update) UPDATE=1; shift ;;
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
    _sk_found=0
    for _sk_d in "$_sk_path/vendor"/*; do
      [ -d "$_sk_d" ] || continue
      [ -f "$_sk_d/package.json" ] || continue
      _sk_n=$(basename "$_sk_d")
      sk_display_path "$_sk_path/vendor/$_sk_n"
      _sk_found=1
    done
    [ "$_sk_found" -eq 1 ] || :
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
      sk_log "Modo de instalación detectado:"
      sk_log "  1) copy (vendor)   - estable, sin Node/PM"
      sk_log "  2) package (file:) - usa gestor detectado"
      printf 'Elige [1/2] (default 1): ' >&2
      IFS= read -r _sk_mode || _sk_mode=1
      case "$_sk_mode" in 2) MODE="package" ;; *) MODE="copy" ;; esac
    fi
  else
    sk_err "Falta destino. Usa: sh updater.sh --to /ruta/a/mi-app"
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

if [ -z "$MODE" ]; then MODE="copy"; fi

DEST="$TARGET/$VENDOR_DIR"
case "$DEST" in
  "$TARGET"/*) : ;;
  *) sk_err "vendor-dir debe ser relativo al destino: $VENDOR_DIR"; exit 1 ;;
esac

sk_log "==> update $PKG_NAME"
sk_log "   origen:  $SOURCE_DIR"
sk_log "   destino: $TARGET"
sk_log "   modo:    $MODE"

sk_file_changed() {
  _sk_src=$1
  _sk_dst=$2
  [ -f "$_sk_dst" ] || return 0
  cmp -s "$_sk_src" "$_sk_dst" && return 1 || return 0
}

sk_dir_changed() {
  _sk_src=$1
  _sk_dst=$2
  _sk_name=$3
  [ -d "$_sk_dst/$_sk_name" ] || return 0
  # compara cantidad de archivos y checksums simples
  _sk_n_src=$(find "$_sk_src/$_sk_name" -type f 2>/dev/null | wc -l)
  _sk_n_dst=$(find "$_sk_dst/$_sk_name" -type f 2>/dev/null | wc -l)
  [ "$_sk_n_src" != "$_sk_n_dst" ] && return 0
  return 1
}

sk_check_changed=0
sk_check_details=""

case "$MODE" in
  copy)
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

    _sk_core="index.js index.d.ts tokens.css package.json LICENSE README.md"
    for _sk_f in $_sk_core; do
      [ -f "$SOURCE_DIR/$_sk_f" ] || continue
      if sk_file_changed "$SOURCE_DIR/$_sk_f" "$DEST/$_sk_f"; then
        sk_check_changed=1
        sk_check_details="$sk_check_details
  - $_sk_f"
      fi
    done
    for _sk_d in svg react; do
      [ -d "$SOURCE_DIR/$_sk_d" ] || continue
      if sk_dir_changed "$SOURCE_DIR" "$DEST" "$_sk_d"; then
        sk_check_changed=1
        sk_check_details="$sk_check_details
  - $_sk_d/ (archivos)"
      fi
    done

    if [ "$CHECK" -eq 1 ]; then
      if [ "$sk_check_changed" -eq 1 ]; then
        sk_log "Actualización disponible para $PKG_NAME:$sk_check_details"
        exit 0
      else
        sk_log "$PKG_NAME está actualizado en $TARGET"
        exit 0
      fi
    fi

    if [ "$UPDATE" -eq 0 ] && [ "$sk_check_changed" -eq 1 ] && [ -t 0 ]; then
      sk_log ""
      sk_log "Se detectaron cambios:$sk_check_details"
      printf '¿Actualizar ahora? [s/N] (default N): ' >&2
      IFS= read -r _sk_confirm || _sk_confirm=N
      case "$_sk_confirm" in
        s|S|y|Y) UPDATE=1 ;;
        *) UPDATE=0 ;;
      esac
    fi

    if [ "$UPDATE" -eq 1 ]; then
      if [ "$DRY" -eq 1 ]; then
        sk_log "   [dry-run] copiar archivos cambiados a $DEST"
        for _sk_f in $_sk_core; do
          [ -f "$SOURCE_DIR/$_sk_f" ] || continue
          if sk_file_changed "$SOURCE_DIR/$_sk_f" "$DEST/$_sk_f"; then
            sk_log "     actualizar $_sk_f"
          fi
        done
        for _sk_d in svg react; do
          [ -d "$SOURCE_DIR/$_sk_d" ] || continue
          if sk_dir_changed "$SOURCE_DIR" "$DEST" "$_sk_d"; then
            sk_log "     actualizar $_sk_d/"
          fi
        done
      else
        mkdir -p "$DEST"
        for _sk_f in $_sk_core; do
          if [ -f "$SOURCE_DIR/$_sk_f" ]; then
            cp "$SOURCE_DIR/$_sk_f" "$DEST/"
          fi
        done
        for _sk_d in svg react; do
          if [ -d "$SOURCE_DIR/$_sk_d" ]; then
            cp -R "$SOURCE_DIR/$_sk_d" "$DEST/"
          fi
        done
        sk_log "Actualización aplicada: $DEST"
      fi
    else
      sk_log "Sin cambios que aplicar."
    fi
    ;;

  package)
    PM_BIN=$(sk_detect_pm "$TARGET" "$PM")
    if [ "$PM_BIN" = "none" ]; then
      sk_err "No se encontró npm/pnpm/yarn/bun. Usa --copy o instala un gestor."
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

    if [ "$CHECK" -eq 1 ]; then
      sk_log "Modo package: vuelve a ejecutar la instalación para refrescar file:."
      sk_log "  sh installer.sh --to $TARGET --source $SOURCE_DIR --pm $PM_BIN"
      exit 0
    fi

    if [ "$UPDATE" -eq 0 ] && [ -t 0 ]; then
      sk_log ""
      sk_log "¿Refrescar dependencia file: $PKG_NAME en $TARGET? [s/N] (default N): "
      IFS= read -r _sk_confirm || _sk_confirm=N
      case "$_sk_confirm" in
        s|S|y|Y) UPDATE=1 ;;
        *) UPDATE=0 ;;
      esac
    fi

    if [ "$UPDATE" -eq 1 ]; then
      case "$PM_BIN" in
        pnpm) sk_run_in "$TARGET" pnpm add "file:$SOURCE_DIR" ;;
        yarn) sk_run_in "$TARGET" yarn add "file:$SOURCE_DIR" ;;
        bun) sk_run_in "$TARGET" bun add "file:$SOURCE_DIR" ;;
        npm) sk_run_in "$TARGET" npm install --save "file:$SOURCE_DIR" ;;
        *) sk_err "PM no soportado: $PM_BIN"; exit 1 ;;
      esac
      sk_log "Dependencia refrescada."
    else
      sk_log "Sin cambios que aplicar."
    fi
    ;;

  *)
    sk_err "Modo no soportado: $MODE"
    exit 1
    ;;
esac
