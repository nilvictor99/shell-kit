# Contract: instalador de paquete local

## Entradas

- `source`: directorio que contiene el runtime (por ejemplo `decor-kit/`); se pasa con `--source` y por defecto es el directorio del script.
- `name`: nombre del paquete; `--name` o `basename(source)`. Define `vendor/<name>`.
- `target`: proyecto JS/TS detectado o `--to`.
- `mode`: `package` o `copy`.
- `vendor-dir`: relativo al target; `--vendor-dir` sobrescribe `vendor/<name>`.

## Modo `package`

1. Detectar PM: lockfile (`pnpm-lock.yaml`, `yarn.lock`, `bun.lock*`, `package-lock.json`) y luego binarios disponibles.
2. Ejecutar en `target`:
   - pnpm: `pnpm add file:<source>`
   - yarn: `yarn add file:<source>`
   - bun: `bun add file:<source>`
   - npm: `npm install --save file:<source>`
3. `--uninstall`: `remove`/`uninstall` equivalente.

## Modo `copy`

1. Destino: `<target>/vendor/<nombre-del-paquete>/` (configurable con `--vendor-dir`).
2. Copiar archivos declarados por el paquete (runtime, tipos, CSS, SVG, LICENSE, package.json).
3. `--uninstall`: borrar solo ese directorio, tras Validar que no está vacío ni es `/`.
4. No invoca PM en ningún caso.

## Garantías

- `--dry-run` imprime los comandos/copias pero no ejecuta.
- Reinstalar no duplica entradas en `package.json`.
- Imprime imports de ejemplo relativos al destino.
