#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=/tmp/opencode/skiss-shell-kit-tests
APP="$TMP/projects/app-demo"
CONFIG="$TMP/config/opencode.jsonc"
VAULT="$TMP/config/skill-libraries/shell-kit"

rm -rf "$TMP"
mkdir -p "$APP" "$TMP/config"
cp "$ROOT/examples/fixture-package/package.json" "$APP/package.json"
cat > "$CONFIG" <<'EOF'
{
  // comentario que debe conservarse
  "skills": ["/tmp/opencode/existing-library"],
  "model": "opencode/big-pickle"
}
EOF

echo "==> 1. sintaxis"
find "$ROOT/lib" "$ROOT/templates" "$ROOT/examples" -name '*.sh' -exec sh -n {} \;
sh -n "$ROOT/install.sh"
python3 - "$ROOT/scripts/install_skill_library.py" <<'PY'
import sys
compile(open(sys.argv[1], encoding="utf-8").read(), sys.argv[1], "exec")
PY

echo "==> 2. listado con fixture"
LIST=$(SHELL_KIT_PROJECT_ROOTS="$TMP/projects" sh "$ROOT/templates/launcher.sh" --list)
printf '%s\n' "$LIST" | grep -q "app-demo"
printf '%s\n' "$LIST" | grep -q "existing-library" && {
  echo "No debe listar librerías ajenas" >&2
  exit 1
} || true

echo "==> 3. dry-run no escribe"
sh "$ROOT/examples/decor-kit-style-install.sh" --dry-run --to "$APP" >/dev/null
[ ! -d "$APP/vendor" ]

echo "==> 4. copia real y reversión"
sh "$ROOT/examples/decor-kit-style-install.sh" --copy --to "$APP" >/dev/null
[ -f "$APP/vendor/decor-kit/index.js" ]
sh "$ROOT/examples/decor-kit-style-install.sh" --copy --uninstall --to "$APP" >/dev/null
[ ! -d "$APP/vendor/decor-kit" ]

echo "==> 5. start-app dry-run"
sh "$ROOT/examples/start-app.sh" --to "$APP" --script dev --dry-run | grep -q "dev"

echo "==> 6. instalación global y detección de instalación previa"
OPENCODE_CONFIG_DIR="$TMP/config" sh "$ROOT/install.sh" --dry-run >/dev/null
[ ! -d "$VAULT" ]
OPENCODE_CONFIG_DIR="$TMP/config" sh "$ROOT/install.sh" >/dev/null
[ -f "$TMP/config/skills/shell-kit-suite/SKILL.md" ]
[ -f "$TMP/config/skill-libraries/.skiss-installed-shell-kit.json" ]

OUT=$(OPENCODE_CONFIG_DIR="$TMP/config" sh "$ROOT/install.sh")
printf '%s\n' "$OUT" | grep -q "Sin TTY: no se reinstala"

OUT=$(OPENCODE_CONFIG_DIR="$TMP/config" sh "$ROOT/install.sh" --keep)
printf '%s\n' "$OUT" | grep -q "mantenida; sin cambios"

OUT=$(OPENCODE_CONFIG_DIR="$TMP/config" sh "$ROOT/install.sh" --force)
printf '%s\n' "$OUT" | grep -q "Listo"

COUNT=$(grep -c "$VAULT" "$CONFIG" || true)
[ "$COUNT" = "1" ]
grep -q "comentario que debe conservarse" "$CONFIG"

if command -v script >/dev/null 2>&1; then
  echo "==> 6b. menú interactivo de reinstalación"
  OUT=$(printf '2\n' | script -qec "OPENCODE_CONFIG_DIR=$TMP/config sh $ROOT/install.sh" /dev/null 2>&1 || true)
  printf '%s\n' "$OUT" | grep -q "Ya existe una instalación de shell-kit"
  printf '%s\n' "$OUT" | grep -q "Reinstalar/actualizar"
  printf '%s\n' "$OUT" | grep -q "Mantener como está"
  printf '%s\n' "$OUT" | grep -q "Desinstalar"
fi

echo "==> 6c. actualizador de paquetes locales"
APP2="$TMP/projects/app-demo2"
SRC2="$TMP/origen-decor-kit"
mkdir -p "$APP2"
cp "$ROOT/examples/fixture-package/package.json" "$APP2/package.json"
rm -rf "$SRC2"
cp -R "$ROOT/examples/fixture-package" "$SRC2"

sh "$ROOT/examples/decor-kit-style-update.sh" --source "$SRC2" --copy --update --to "$APP2" >/dev/null
[ -f "$APP2/vendor/decor-kit/index.js" ]

OUT=$(sh "$ROOT/examples/decor-kit-style-update.sh" --source "$SRC2" --check --to "$APP2")
printf '%s\n' "$OUT" | grep -q "está actualizado"

echo 'export const CAMBIO = 1;' >> "$SRC2/index.js"

OUT=$(sh "$ROOT/examples/decor-kit-style-update.sh" --source "$SRC2" --check --to "$APP2")
printf '%s\n' "$OUT" | grep -q "Actualización disponible"

sh "$ROOT/examples/decor-kit-style-update.sh" --source "$SRC2" --update --dry-run --to "$APP2" >/dev/null
grep -q "CAMBIO" "$APP2/vendor/decor-kit/index.js" && { echo "dry-run escribió"; exit 1; } || true

sh "$ROOT/examples/decor-kit-style-update.sh" --source "$SRC2" --update --to "$APP2" >/dev/null
grep -q "CAMBIO" "$APP2/vendor/decor-kit/index.js"

echo "==> 7. desinstalación global"
OPENCODE_CONFIG_DIR="$TMP/config" sh "$ROOT/install.sh" --uninstall >/dev/null
[ ! -d "$VAULT" ]
[ ! -d "$TMP/config/skills/shell-kit-suite" ]
COUNT=$(grep -c "$VAULT" "$CONFIG" || true)
[ "$COUNT" = "0" ]
grep -q "/tmp/opencode/existing-library" "$CONFIG"

echo "OK: todos los contratos de shell-kit pasan"
