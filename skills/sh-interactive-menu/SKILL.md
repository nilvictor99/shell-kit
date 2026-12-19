---
name: sh-interactive-menu
description: "Crea menús numerados en sh para elegir proyecto y acción sin comandos largos, con fallback no interactivo y sin TTY. Spanish: menu, elegir proyecto, launcher, comando corto."
---

# Menú interactivo

Objetivo: el usuario ejecuta `sh algo.sh` y elige; no escribe rutas largas.

## Flujo

1. Sin args y con TTY → `sk_pick_target`.
2. Sin args y sin TTY → error accionable con `--to`.
3. `--list` → imprime rutas (con `~`) y sale 0.
4. Tras elegir proyecto, `templates/launcher.sh` ofrece acciones: instalar, iniciar, solo mostrar.
5. Si el instalador no recibió modo, pregunta `package` o `copy` (default `package`).

## Reglas

1. El menú y los prompts van a `stderr`; la selección a `stdout`.
2. Aceptar número válido o ruta manual (`~` se expande).
3. Número fuera de rango o entrada vacía → error, no segue.
4. `read -r`, nunca `read` sin `-r`.
5. Prohibido `eval`, `dialog`, `whiptail` y dependencias TUI.
6. La lista se ordena y deduplica antes de numerar.

## Formato

```text
Proyectos JS/TS detectados:
  1) ~/app/omnistock
  2) ~/app/ropa-landing
Elige número (o ruta):
```

## Ejemplo

```sh
sh templates/launcher.sh
sh templates/launcher.sh --list
SHELL_KIT_PROJECT_ROOTS=~/app sh templates/launcher.sh
```

## Referencias

- `lib/common.sh` (`sk_pick_target`, `sk_display_path`, `sk_expand_home`)
- `contracts/menu-contract.md`
