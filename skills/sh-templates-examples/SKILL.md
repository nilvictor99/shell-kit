---
name: sh-templates-examples
description: "Mapa de plantillas y ejemplos listos para copiar: launcher, installer, start-app e instalador estilo decor-kit. Spanish: plantilla sh, ejemplo, copiar, launcher, installer."
---

# Plantillas y ejemplos

## Catálogo

| Archivo | Cuándo copiarlo |
| --- | --- |
| `lib/common.sh` | siempre; aporta `sk_*` helpers |
| `templates/launcher.sh` | cuando el usuario quiere `sh run.sh` con menú |
| `templates/installer.sh` | cuando hay un paquete local que instalar |
| `examples/decor-kit-style-install.sh` | caso real: app TS + paquete local, sin comando largo |
| `examples/start-app.sh` | menú `dev/build/preview` con PM detectado |
| `examples/fixture-package/` | fixture mínima para probar sin el repo real |
| `install.sh` | instalar el conjunto de skills en OpenCode |

## Reglas de adaptación

1. Copia la plantilla; cambia solo `--source`, `--name` y mensajes.
2. Mantén `lib/common.sh` como única fuente de detección y menú.
3. No dupliques lógica de parseo en cada script.
4. Si el paquete real existe, apunta `--source` a él; si no, usa el fixture.
5. Documenta en el README el comando corto resultante.

## Ejemplo mínimo

```sh
# from any JS/TS project
sh /ruta/a/decor-kit/install.sh        # menú: elige proyecto y modo
```

## Referencias

- `templates/`
- `examples/`
- `specs/001-shell-kit/contracts/`
