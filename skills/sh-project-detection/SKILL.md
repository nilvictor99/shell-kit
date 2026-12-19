---
name: sh-project-detection
description: "Detecta proyectos JS/TS para scripts sh usando marcadores, rutas excluidas y SHELL_KIT_PROJECT_ROOTS. Spanish: detectar proyecto, js, ts, package.json, find."
---

# Detección de proyectos

Implementada en `lib/common.sh` (`sk_is_js_project`, `sk_scan_roots`, `sk_detect_pm`).

## Definiciones

- **Marcador**: archivo que prueba que un directorio es proyecto: `package.json`, `tsconfig.json`, `jsconfig.json`, `deno.json`, `deno.jsonc`.
- **Excluido**: cualquier ruta bajo `node_modules`, `vendor`, `.next`, `dist`, `build`, `.git`.
- **Raíz**: directorio donde se buscan marcadores con `find -maxdepth 3`.

## Reglas

1. `sk_is_js_project dir` devuelve 0 si existe al menos un marcador.
2. `sk_scan_roots` usa `find` con `-maxdepth 3`, aplica exclusiones y `sort -u`.
3. Mostrar `~` en lugar de `$HOME` solo en pantalla; resolver a absoluto antes de usar.
4. `SHELL_KIT_PROJECT_ROOTS` sobrescribe las raíces por defecto.
5. PM: lockfile primero (`pnpm-lock.yaml`, `yarn.lock`, `bun.lock*`, `package-lock.json`), luego binarios disponibles.
6. Sin PM: imprimir `none` y sugerir `--copy`.

## Ejemplo

```sh
SHELL_KIT_PROJECT_ROOTS="$HOME/app" sh templates/launcher.sh --list
```

## Referencias

- `lib/common.sh`
- `contracts/menu-contract.md`
