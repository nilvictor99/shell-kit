# shell-kit

Conjunto de 10 skills para que los agentes de OpenCode creen scripts `sh` estables, modulares y fáciles de usar: instaladores, launchers de inicio, utilidades y actualizadores. El usuario ejecuta un comando corto y elige en un menú; no memoriza rutas largas.

## Instalación global

```sh
sh /home/victor/skiss/shell-kit/install.sh --dry-run
sh /home/victor/skiss/shell-kit/install.sh
```

Instala:

- Vault: `~/.config/opencode/skill-libraries/shell-kit/`
- Puntero: `~/.config/opencode/skills/shell-kit-suite/SKILL.md`
- Registro: entrada en `~/.config/opencode/opencode.jsonc`
- Manifest: `~/.config/opencode/skill-libraries/.skiss-installed-shell-kit.json`

Si ya estaba instalado (o hay una instalación parcial), el instalador lo detecta:

- **Con terminal interactiva**: muestra un menú — `1) Reinstalar/actualizar`, `2) Mantener como está` (default), `3) Desinstalar`.
- **Sin TTY** (agente/CI): no reinstala; indica cómo forzar la decisión.

```sh
sh install.sh --force       # reinstalar/actualizar sin preguntar
sh install.sh --keep        # mantener la instalación previa, sin cambios
sh install.sh --uninstall   # quitar el conjunto
sh install.sh --dry-run     # previsualizar sin escribir
```

Reinstalar con `--force` es idempotente: no duplica la entrada en la config. Para quitarlo:

```sh
sh /home/victor/skiss/shell-kit/install.sh --uninstall
```

¿Node? No hace falta. El instalador es `sh` y usa solo `python3` estándar para editar JSONC. El modo `--copy` tampoco usa npm/pnpm/yarn/bun.

## Uso en OpenCode

```text
@shell-kit-suite              # colección completa (mapa)
@sh-installer-patterns        # skill específica
@sh-interactive-menu          # otra skill específica
```

Skills específicas: `sh-script-foundations`, `sh-cli-parameters`, `sh-project-detection`, `sh-interactive-menu`, `sh-installer-patterns`, `sh-updater-local`, `sh-safety-idempotency`, `sh-testing-validation`, `sh-templates-examples`.

## Flujo corto (sin comando largo)

```sh
sh /home/victor/skiss/decor-kit/install.sh
```

Sin argumentos: detecta proyectos JS/TS y abre un menú:

```text
Proyectos JS/TS detectados:
  1) ~/app/omnistock
  2) ~/app/ropa-landing
Elige número (o ruta):
Modo de instalación:
  1) package (file:) - usa gestor detectado
  2) copy (vendor)   - estable, sin Node/PM
```

Opciones avanzadas:

```sh
sh install.sh --list
sh install.sh /ruta/a/mi-app          # atajo de --to
sh install.sh --to /ruta/a/mi-app --pm pnpm
sh install.sh --copy --to /ruta/a/mi-app
sh install.sh --dry-run --to /ruta/a/mi-app
sh install.sh --uninstall --to /ruta/a/mi-app
```

Detección: `package.json`, `tsconfig.json`, `jsconfig.json`, `deno.json*`; excluye `node_modules`, `vendor`, `.next`, `dist`, `build`, `.git`. Raíces por defecto: `~/app`, `~/projects`, `~/dev`, `~/src`. Se pueden cambiar con:

```sh
SHELL_KIT_PROJECT_ROOTS="$HOME/otros-proyectos" sh install.sh --list
```

## Ejemplo decor-kit

```sh
sh /home/victor/skiss/shell-kit/examples/decor-kit-style-install.sh --copy --to /home/victor/app/omnistock
```

Copia el runtime a `vendor/decor-kit/` y deja la app independiente del repo clonado. Para usar el repo real en otra ruta:

```sh
SHELL_KIT_EXAMPLE_SOURCE=/ruta/a/decor-kit sh /home/victor/skiss/shell-kit/examples/decor-kit-style-install.sh --to ./mi-app
```

Imports (`--copy`):

```js
import { CATALOG, svgMarkup } from './vendor/decor-kit/index.js';
import { Decor } from './vendor/decor-kit/react/Decor.js';
import './vendor/decor-kit/tokens.css';
```

## Iniciar apps con menú

```sh
sh /home/victor/skiss/shell-kit/examples/start-app.sh --to /home/victor/app/omnistock
# o no interactivo:
sh /home/victor/skiss/shell-kit/examples/start-app.sh --to /home/victor/app/omnistock --script dev --dry-run
```

Ofrece `dev`, `build` y `preview` usando el gestor detectado.

## Actualizar paquetes locales (`update.sh`)

Para paquetes mantenidos manualmente y no publicados en npm (como `decor-kit`):

```sh
sh /home/victor/skiss/shell-kit/templates/updater.sh --check --to /ruta/a/mi-app
sh /home/victor/skiss/shell-kit/templates/updater.sh --update --to /ruta/a/mi-app
sh /home/victor/skiss/shell-kit/templates/updater.sh --update --dry-run --to /ruta/a/mi-app
sh /home/victor/skiss/shell-kit/examples/decor-kit-style-update.sh --check --to /ruta/a/mi-app
```

- `--check`: compara archivos del origen con `vendor/<name>/` (modo `copy`) y avisa si hay cambios.
- `--update`: aplica solo los archivos cambiados; con terminal pide confirmación.
- `--dry-run`: previsualiza sin escribir.
- `--list`: lista instalaciones `vendor/<name>/` detectadas bajo `~/app`, `~/projects`, etc.

## Parámetros comunes

| Flag | Efecto |
| --- | --- |
| `--to RUTA` / `RUTA` | destino |
| `--source RUTA` | paquete origen |
| `--name ID` | nombre del paquete |
| `--pm ID` | fuerza `npm\|pnpm\|yarn\|bun` |
| `--copy` | modo vendor, sin PM |
| `--vendor-dir RUTA` | ruta vendor personalizada |
| `--dry-run` | imprime sin escribir |
| `--uninstall` | revierte |
| `--list` | lista proyectos |
| `-h`/`--help` | ayuda |

## Reglas

1. `#!/bin/sh`, `set -eu`, sin bashismos.
2. Helpers compartidos con prefijo `sk_` en `lib/common.sh`.
3. Menú y errores en `stderr`; resultados en `stdout`.
4. Sin `eval`; `read -r`; rutas resueltas con `CDPATH= cd --`.
5. `--dry-run` respetado antes de cualquier escritura.
6. Borrado solo con `--uninstall` y dentro del destino.
7. Contratos en `specs/001-shell-kit/contracts/`.

## Estructura

```text
shell-kit/
├── install.sh                      # instala el conjunto en OpenCode
├── lib/common.sh                   # helpers POSIX
├── templates/launcher.sh           # menú de proyectos/acciones
├── templates/installer.sh          # package/copy/dry-run/uninstall
├── examples/decor-kit-style-install.sh
├── examples/start-app.sh
├── examples/fixture-package/       # fixture sin repo externo
├── scripts/install_skill_library.py
├── tests/run-tests.sh
├── skills/                         # 9 SKILL.md
└── specs/001-shell-kit/            # spec, plan, contratos, tareas
```

## Validación

```sh
sh /home/victor/skiss/shell-kit/tests/run-tests.sh
```

Usa fixtures en `/tmp/opencode/` y un `OPENCODE_CONFIG_DIR` temporal; no toca tu configuración real.
