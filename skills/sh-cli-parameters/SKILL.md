---
name: sh-cli-parameters
description: "Diseña la interfaz de línea de comandos de scripts sh: flags, help, atajo posicional, --dry-run y códigos de salida. Spanish: parametros, flags, cli, ayuda sh."
---

# Parámetros de CLI

Toda herramienta generada respeta `contracts/cli-contract.md`.

## Tabla obligatoria

| Flag | Efecto |
| --- | --- |
| `--to RUTA` / `RUTA` | fija destino |
| `--source RUTA` | origen del paquete (default: directorio del script) |
| `--name ID` | nombre del paquete (default: `basename(source)`) |
| `--pm ID` | fuerza `npm\|pnpm\|yarn\|bun` |
| `--copy` | modo vendor, sin PM |
| `--vendor-dir RUTA` | sobrescribe `vendor/<name>` |
| `--dry-run` | no escribe |
| `--uninstall` | revierte |
| `--list` | lista proyectos y sale 0 |
| `-h`/`--help` | ayuda y sale 0 |

## Reglas

1. Aceptar `--flag=valor` además de `--flag valor`.
2. Un único arg posicional equivale a `--to`.
3. Opción desconocida: `sk_err "Opción desconocida: $1"` + ayuda + `exit 1`.
4. `--dry-run` se combina con cualquier modo y nunca invoca `cp`, `rm` ni PM.
5. `--list` no pide TTY y termina con 0 aunque no haya proyectos (imprime aviso).
6. `--help` se lee del propio script; no depende de archivos externos.

## Patrón de parseo

```sh
while [ $# -gt 0 ]; do
  case "$1" in
    --to) TARGET="${2:?--to requiere ruta}"; shift 2 ;;
    --to=*) TARGET="${1#--to=}"; shift ;;
    --dry-run) DRY=1; shift ;;
    -h|--help) usage 0 ;;
    *) sk_err "Opción desconocida: $1"; usage 1 ;;
  esac
done
```

## Ejemplo

Ver `templates/installer.sh` y `examples/decor-kit-style-install.sh`.
