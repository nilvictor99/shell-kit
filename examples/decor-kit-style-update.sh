#!/bin/sh
set -eu

# Ejemplo real del caso decor-kit: wrapper corto sobre templates/updater.sh.
# Uso:
#   sh decor-kit-style-update.sh --list
#   sh decor-kit-style-update.sh --check --to /ruta/a/mi-app
#   sh decor-kit-style-update.sh --update --to /ruta/a/mi-app
#   sh decor-kit-style-update.sh --update --dry-run --to /ruta/a/mi-app
#   SHELL_KIT_EXAMPLE_SOURCE=/ruta/a/decor-kit sh decor-kit-style-update.sh --to ./mi-app

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

SOURCE_DIR="${SHELL_KIT_EXAMPLE_SOURCE:-}"
if [ -z "$SOURCE_DIR" ]; then
  if [ -f "$SCRIPT_DIR/../../decor-kit/package.json" ]; then
    SOURCE_DIR="$SCRIPT_DIR/../../decor-kit"
  else
    SOURCE_DIR="$SCRIPT_DIR/fixture-package"
  fi
fi

exec sh "$SCRIPT_DIR/../templates/updater.sh" \
  --source "$SOURCE_DIR" \
  --name decor-kit \
  --vendor-dir vendor/decor-kit \
  "$@"
