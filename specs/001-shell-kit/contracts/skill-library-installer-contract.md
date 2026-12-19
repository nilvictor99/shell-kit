# Contract: instalador global de la biblioteca de skills

## Archivos

- Entrada: `install.sh` (`sh` puro).
- Helper: `scripts/install_skill_library.py` (`python3` estándar).
- Config: `$OPENCODE_CONFIG_DIR/opencode.jsonc` o `~/.config/opencode/opencode.jsonc`.

## Detección

`python3 scripts/install_skill_library.py --check` imprime `yes` si existe **al menos uno**:

- `<config-dir>/skill-libraries/shell-kit/`
- `<config-dir>/skills/shell-kit-suite/`
- `<config-dir>/skill-libraries/.skiss-installed-shell-kit.json`
- ruta del vault dentro de `opencode.jsonc`

Imprime `no` si no existe ninguno. La detección cubre instalaciones parciales.

## Decisión

| Situación | Acción |
| --- | --- |
| No instalado | instalar |
| Instalado + TTY | menú: `1` reinstalar, `2` mantener (default), `3` desinstalar |
| Instalado + sin TTY | no reinstalar; sugerir `--force`, `--keep`, `--uninstall` |
| `--force` | reinstalar sin preguntar |
| `--keep` | no modificar nada |
| `--uninstall` | desinstalar sin preguntar |
| `--dry-run` | imprimir acciones; nunca escribir |

## Flags añadidos

| Flag | Efecto |
| --- | --- |
| `--force` | fuerza reinstalación/actualización |
| `--keep` | fuerza mantener instalación previa |

## Garantías

- El menú y las preguntas van a `stderr`; la decisión no usa `eval`.
- `read -r` con default seguro `2`.
- Reinstalar sobrescribe skills y no duplica la entrada de config.
- `--uninstall` elimina vault, puntero, manifest y entrada de config.
