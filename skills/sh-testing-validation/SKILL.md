---
name: sh-testing-validation
description: "Valida scripts sh con sh -n, fixtures temporales, dry-run, instalación real y uninstall sin tocar config real. Spanish: tests, validar sh, sintaxis, fixture."
---

# Validación de scripts

Todo script generado debe poder verificarse sin depender del entorno del usuario.

## Niveles

1. **Sintaxis**: `find . -name '*.sh' -exec sh -n {} \;`
2. **Contrato CLI**: `--help`, opción desconocida, `--dry-run`.
3. **Detección**: `SHELL_KIT_PROJECT_ROOTS=<fixture> sh script --list`.
4. **Efecto**: `--copy` crea `vendor/<name>/index.js`.
5. **Reversión**: `--copy --uninstall` elimina ese directorio.
6. **Idempotencia**: instalar dos veces deja una sola entrada en JSONC.

## Reglas

1. Fixtures bajo `/tmp/opencode/`, nunca en el home real.
2. Instalador global se prueba con `OPENCODE_CONFIG_DIR` apuntando a un temp.
3. `--dry-run` se comprueba antes de cualquier ejecución real.
4. Los tests no instalan dependencias ni llaman a PM reales.
5. Cualquier fallo imprime el comando exacto que falló.

## Comando único

```sh
sh tests/run-tests.sh
```

## Referencias

- `tests/run-tests.sh`
- `specs/001-shell-kit/quickstart.md`
- `contracts/cli-contract.md`
