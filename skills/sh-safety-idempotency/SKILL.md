---
name: sh-safety-idempotency
description: "Reglas de seguridad y idempotencia para scripts sh: dry-run, rutas validadas, borrado controlado, sin eval y ejecución repetible. Spanish: seguro, idempotente, dry run, no borrar."
---

# Seguridad e idempotencia

Carga esta skill antes de cualquier acción que escriba o borre archivos.

## Definiciones

- **Idempotente**: ejecutar el script dos veces deja el mismo estado que una vez.
- **Acción destructiva**: `rm`, reemplazo de configuración o borrado de directorio calculado.
- **Ruta validada**: absoluta, existente cuando corresponde y contenida dentro del destino esperado.

## Reglas

1. `DRY=1` imprime `[dry-run] ACTION` y omite la llamada real.
2. Nunca `eval` sobre entrada del usuario; usa `"$@"`.
3. `rm -rf` solo con `--uninstall`, sobre ruta que empieza por `"$TARGET/"` y no vacía.
4. `CDPATH= cd --` para resolver rutas; verificar que la ruta existe.
5. Config JSONC: insertar solo si el valor no existe; repetir no duplica.
6. Reinstalar skills sobrescribe archivos, no acumula copias.
7. Si una validación falla: mensaje de error + pista + `exit 1`.

## Checklist antes de ejecutar

- [ ] ¿La ruta viene de `--to` o del menú y está resuelta?
- [ ] ¿`--dry-run` fue respetado?
- [ ] ¿El borrado está limitado al directorio generado?
- [ ] ¿Una segunda ejecución no duplica nada?

## Ejemplo

```sh
sh templates/installer.sh --dry-run --copy --to ./mi-app
sh install.sh --dry-run
sh install.sh   # segunda vez: sin duplicados
```

## Referencias

- `lib/common.sh` (`sk_run`, `sk_run_in`)
- `contracts/installer-contract.md`
