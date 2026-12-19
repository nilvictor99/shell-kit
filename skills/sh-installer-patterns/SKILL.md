---
name: sh-installer-patterns
description: "Instala paquetes locales en proyectos JS/TS desde sh con modo file: o copia vendor estable sin Node, dry-run y uninstall. Spanish: instalador, paquete local, vendor, npm, sin node."
---

# Patrones de instalador

Implementado en `templates/installer.sh` y demostrado en `examples/decor-kit-style-install.sh`.

## Modos

| Modo | Comando | Requiere PM | Estable si borras repo |
| --- | --- | --- | --- |
| `package` | `pnpm add file:<source>` / equivalente | sí | no |
| `copy` | `cp -R` a `vendor/<name>/` | no | sí |

## Reglas

1. El script es `sh`; Node/npm/pnpm/yarn/bun solo se invocan en modo `package`.
2. `--source` por defecto es el directorio del script; `--name` por defecto `basename(source)`.
3. `vendor-dir` debe quedar dentro del target (`"$TARGET"/*`); si no, error.
4. Modo `copy` copia `index.js`, `index.d.ts`, `tokens.css`, `package.json`, `LICENSE`, `README.md`, `svg/`, `react/`.
5. `--dry-run` imprime la acción y no copia ni borra ni llama al PM.
6. `--uninstall` en `copy` borra solo `vendor/<name>`; en `package` usa `remove`/`uninstall`.
7. Al terminar, imprime los imports relativos al destino.

## Ejemplo del caso real

```sh
sh examples/decor-kit-style-install.sh --copy --to /home/victor/app/omnistock
sh examples/decor-kit-style-install.sh --copy --uninstall --to /home/victor/app/omnistock
```

Con repo real distinto:

```sh
SHELL_KIT_EXAMPLE_SOURCE=/ruta/a/decor-kit sh examples/decor-kit-style-install.sh --to ./mi-app
```

## Referencias

- `contracts/installer-contract.md`
- `templates/installer.sh`
