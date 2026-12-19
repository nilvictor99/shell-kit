# Contract: librería compartida `lib/common.sh`

Todas las funciones exportadas llevan prefijo `sk_`. El módulo no ejecuta nada al ser sourceland.

| Función | Firma | Contrato |
| --- | --- | --- |
| `sk_log` | `sk_log msg...` | escribe a stdout con `printf '%s\n'` |
| `sk_err` | `sk_err msg...` | escribe a stderr |
| `sk_run` | `sk_run cmd...` | si `DRY=1` imprime `[dry-run]`; si no ejecuta |
| `sk_run_in` | `sk_run_in dir cmd...` | igual, con `(cd dir && cmd)` |
| `sk_is_js_project` | `sk_is_js_project dir` | 0 si tiene marcador, 1 si no |
| `sk_detect_pm` | `sk_detect_pm dir` | imprime `npm\|pnpm\|yarn\|bun\|none` |
| `sk_scan_roots` | `sk_scan_roots root...` | imprime rutas absolutas únicas, ordenadas |
| `sk_pick_target` | `sk_pick_target` | imprime ruta elegida; requiere TTY |
| `sk_abs_home` | `sk_abs_home path` | convierte `~` inicial a `$HOME` |

## Reglas

- Usar `CDPATH= cd --` para rutas.
- No usar variables globales además de `DRY`, `SHELL_KIT_PROJECT_ROOTS` y `VENDOR_DIR`.
- No usar `local` (no es POSIX); prefijar variables internas con `_sk_`.
