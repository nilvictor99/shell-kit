---
name: sh-updater-local
description: "Detecta y aplica actualizaciones de paquetes locales mantenidos manualmente (modo copy/vendor o package file:) sin publicar en npm. Spanish: actualizar paquete local, update sh, cambios, vendor."
---

# Actualizador de paquetes locales

Implementado en `templates/updater.sh` y demostrado en `examples/decor-kit-style-update.sh`.

## Definiciones

- **Paquete local**: directorio con runtime (ej. `decor-kit/`) mantenido a mano, no publicado en npm.
- **Actualización**: diferencias entre origen y destino detectadas por comparación de archivos (`cmp -s`).
- **Modo copy**: compara archivos clave y directorios; sobrescribe solo lo que cambió.
- **Modo package**: refresca la dependencia `file:` con el gestor detectado.

## Reglas

1. El script es `sh` puro; Node solo se invoca en modo `package`.
2. `--check` imprime pendientes y nunca escribe.
3. `--update` aplica cambios; con TTY pide confirmación si hay diferencias.
4. `--dry-run` imprime acciones sin copiar ni llamar al PM.
5. `--uninstall` elimina `vendor/<name>` o la dependencia instalada.
6. `--list` muestra instalaciones `vendor/<name>/` bajo las raíces configuradas.

## Ejemplo

```sh
sh examples/decor-kit-style-update.sh --check --to /home/victor/app/omnistock
sh examples/decor-kit-style-update.sh --update --to /home/victor/app/omnistock
```

Con repo real:

```sh
SHELL_KIT_EXAMPLE_SOURCE=/ruta/a/decor-kit sh examples/decor-kit-style-update.sh --update --to ./mi-app
```

## Referencias

- `contracts/updater-contract.md`
- `templates/updater.sh`
