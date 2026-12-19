# Contract: actualizador de paquetes locales

## Entradas

- `source`: paquete local origen (`--source`, default: directorio del script).
- `name`: nombre del paquete (`--name`, default: `basename(source)`).
- `target`: proyecto JS/TS (`--to` o menú).
- `mode`: `copy` (vendor) o `package` (file:).
- `vendor-dir`: relativo al target; default `vendor/<name>`.

## Modos

| Modo | Detección de cambios | Aplicación |
| --- | --- | --- |
| `copy` | compara `index.js`, `index.d.ts`, `tokens.css`, `package.json`, `LICENSE`, `README.md` y directorios `svg/`, `react/` con `cmp -s` | sobrescribe solo los archivos cambiados |
| `package` | sugiere refrescar la dependencia `file:` con el PM detectado | vuelve a ejecutar `add`/`install --save` |

## Flags

| Flag | Efecto |
| --- | --- |
| `--check` | imprime si hay actualización disponible y sale 0 |
| `--update` | aplica la actualización (con confirmación si TTY y hay cambios) |
| `--list` | lista instalaciones `vendor/<name>/` detectadas bajo raíces |
| `--dry-run` | imprime acciones sin escribir |
| `--uninstall` | elimina `vendor/<name>` o desinstala la dependencia |

## Reglas

1. `--check` never modifica archivos.
2. `--update` con TTY y cambios detectados pide confirmación (`[s/N]`, default `N`).
3. Sin TTY y sin `--update`: no aplica nada, solo informa.
4. `--dry-run` combina con `--update` y nunca copia ni llama al PM.
5. Borrado solo con `--uninstall` y dentro del destino.
