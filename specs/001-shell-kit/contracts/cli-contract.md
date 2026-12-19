# Contract: CLI de scripts generados

Todo launcher o instalador generado por estas skills respeta esta interfaz.

## Flags

| Flag | Valor | Obligatorio | Efecto |
| --- | --- | --- | --- |
| `--to RUTA` | ruta absoluta/relativa | no | fija destino; equivalente al arg posicional |
| `RUTA` | posicional | no | atajo de `--to` |
| `--pm ID` | `npm\|pnpm\|yarn\|bun` | no | fuerza gestor |
| `--copy` / `--vendor` | — | no | modo estable sin PM |
| `--source RUTA` | ruta al paquete origen | no | default: directorio del propio script |
| `--name ID` | nombre del paquete | no | default: `basename(source)` |
| `--vendor-dir RUTA` | ruta relativa | no | default: `vendor/<name>` |
| `--dry-run` | — | no | imprime acciones, no escribe |
| `--uninstall` | — | no | revierte instalación |
| `--list` | — | no | lista proyectos detectados y sale 0 |
| `-h` / `--help` | — | no | imprime uso y sale 0 |

## Salida

- `stdout`: resultados y rutas (legible por humanos).
- `stderr`: menú, prompts y errores.
- Códigos: `0` éxito / `--list`; `1` error de uso o destino inválido.

## Reglas

1. Sin args + TTY: menú. Sin args + sin TTY: error con ejemplo de `--to`.
2. Desconocerse una opción: mensaje + ayuda + `exit 1`.
3. `--dry-run` combina con cualquier modo y nunca invoca `cp`, `rm`, `npm`, etc.
4. La ayuda se lee del propio script (comentario superior), no de archivo externo.
