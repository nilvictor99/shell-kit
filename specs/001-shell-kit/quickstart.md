# Quickstart: validar shell-kit

## Precondiciones

- Linux/Ubuntu con `sh`, `find`, `sed`, `python3`.
- OpenCode config en `~/.config/opencode/opencode.jsonc`.
- No se necesita Node para instalar ni para los tests.

## 0. Verificación única (recomendado)

```sh
sh /home/victor/skiss/shell-kit/tests/run-tests.sh
```

Usa fixtures en `/tmp/opencode/skiss-shell-kit-tests` y un `OPENCODE_CONFIG_DIR` temporal. No toca tu configuración real. Esperado: termina con `OK: todos los contratos de shell-kit pasan`.

## 1. Instalar el conjunto

```sh
sh /home/victor/skiss/shell-kit/install.sh --dry-run
sh /home/victor/skiss/shell-kit/install.sh
sh /home/victor/skiss/shell-kit/install.sh   # segunda vez: idempotente
```

Esperado: vault con skills, puntero `shell-kit-suite`, una sola entrada del vault en config, manifest `.skiss-installed-shell-kit.json`.

Si ya existía una instalación, la segunda ejecución muestra el menú `1) Reinstalar/actualizar`, `2) Mantener como está`, `3) Desinstalar` (default `2`). Sin TTY no reinstala y sugiere `--force`, `--keep` u `--uninstall`:

```sh
sh /home/victor/skiss/shell-kit/install.sh --force
sh /home/victor/skiss/shell-kit/install.sh --keep
```

Para probar sin tocar tu config real:

```sh
OPENCODE_CONFIG_DIR=/tmp/opencode/skiss-shell-kit-config sh /home/victor/skiss/shell-kit/install.sh --dry-run
```

## 2. Ver skills disponibles

```sh
opencode debug config | grep shell-kit
```

Esperado: ruta del vault en `skills`.

## 3. Probar menú y comando corto

```sh
sh /home/victor/skiss/shell-kit/templates/launcher.sh --list
SHELL_KIT_PROJECT_ROOTS=/tmp/opencode/skiss-shell-kit-tests/projects \
  sh /home/victor/skiss/shell-kit/templates/launcher.sh --list
```

También puedes ejecutar sin argumentos en una terminal interactiva:

```sh
sh /home/victor/skiss/decor-kit/install.sh
```

Esperado: menú numerado de proyectos; sin TTY, error accionable con `--to`.

## 4. Probar instalación real y reversión con fixture

```sh
APP=/tmp/opencode/skiss-shell-kit-tests/projects/app-demo
mkdir -p "$APP"
cp /home/victor/skiss/shell-kit/examples/fixture-package/package.json "$APP/package.json"

sh /home/victor/skiss/shell-kit/examples/decor-kit-style-install.sh --dry-run --to "$APP"
[ ! -d "$APP/vendor" ]

sh /home/victor/skiss/shell-kit/examples/decor-kit-style-install.sh --copy --to "$APP"
ls "$APP/vendor/decor-kit"

sh /home/victor/skiss/shell-kit/examples/decor-kit-style-install.sh --copy --uninstall --to "$APP"
```

Esperado: `--dry-run` no crea `vendor/`; la copia aparece y luego desaparece.

## 5. Iniciar una app con menú

```sh
sh /home/victor/skiss/shell-kit/examples/start-app.sh --to "$APP" --script dev --dry-run
```

Esperado: imprime el destino, script `dev` y el PM detectado, sin ejecutar nada.

## 6. Sintaxis

```sh
find /home/victor/skiss/shell-kit/lib \
     /home/victor/skiss/shell-kit/templates \
     /home/victor/skiss/shell-kit/examples -name '*.sh' -exec sh -n {} \;
sh -n /home/victor/skiss/shell-kit/install.sh
```

Esperado: sin salida y código 0.

## 7. Actualizar un paquete local (modo copy)

```sh
APP=/tmp/opencode/skiss-shell-kit-tests/projects/app-demo
SRC=/tmp/opencode/skiss-shell-kit-tests/origen-decor-kit
cp -R /home/victor/skiss/shell-kit/examples/fixture-package "$SRC"

sh /home/victor/skiss/shell-kit/examples/decor-kit-style-update.sh \
  --source "$SRC" --copy --to "$APP"

# simula un cambio en el paquete local
echo 'export const CAMBIO = 1;' >> "$SRC/index.js"

sh /home/victor/skiss/shell-kit/examples/decor-kit-style-update.sh \
  --source "$SRC" --check --to "$APP"
sh /home/victor/skiss/shell-kit/examples/decor-kit-style-update.sh \
  --source "$SRC" --update --dry-run --to "$APP"
sh /home/victor/skiss/shell-kit/examples/decor-kit-style-update.sh \
  --source "$SRC" --update --to "$APP"
```

Esperado: `--check` detecta `index.js` cambiado; `--update` lo aplica.

## 8. Desinstalar el conjunto

```sh
sh /home/victor/skiss/shell-kit/install.sh --uninstall
```

Esperado: se eliminan vault, puntero, manifest y entrada de config.
