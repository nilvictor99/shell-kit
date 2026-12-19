---
name: sh-script-foundations
description: "Bases para scripts POSIX sh: shebang, set -eu, módulos con prefijo sk_, errores accionables y cero bashismos. Spanish: bases sh, script posix, modular, shell."
---

# Fundamentos de scripts `sh`

Carga esta skill antes de escribir cualquier script nuevo del conjunto.

## Definiciones

- **Script**: archivo ejecutable con `#!/bin/sh` que acepta flags y termina con código 0 o 1.
- **Módulo**: archivo bajo `lib/` que solo define funciones `sk_*`; no ejecuta acciones al ser sourced.
- **Contrato**: comportamiento observable documentado en `specs/001-shell-kit/contracts/`.

## Reglas

1. `#!/bin/sh` siempre; prohibido `[[ ]]`, `local`, arrays o `source`.
2. `set -eu` después del shebang.
3. Toda función compartida empieza con `sk_`; variables internas con `_sk_`.
4. Un script se compone: `usage` → parseo → validación → ejecución → salida.
5. `stderr` para menús/errores; `stdout` para resultados.
6. Error = mensaje + cómo corregir + `exit 1`; nunca `exit 1` silencioso.
7. La ayuda se imprime con `sed -n '2,9p' "$0"` desde el comentario superior.
8. No se escribe en archivos de configuración sin validar la ruta.

## Estructura mínima

```sh
#!/bin/sh
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/../lib/common.sh"
# parseo, validación, acción
```

## Parámetros globales

| Variable | Default | Uso |
| --- | --- | --- |
| `DRY` | `0` | `1` imprime acciones sin ejecutar |
| `SHELL_KIT_PROJECT_ROOTS` | `~/app ~/projects ~/dev ~/src` | raíces de detección |
| `OPENCODE_CONFIG_DIR` | `~/.config/opencode` | override para tests del instalador global |

## Ejemplo

Ver `lib/common.sh` (`sk_log`, `sk_err`, `sk_run`) y `templates/launcher.sh`.
