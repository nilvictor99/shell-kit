# Contract: menú de selección

## Flujo

1. Calcular raíces: `SHELL_KIT_PROJECT_ROOTS` o `~/app ~/projects ~/dev ~/src`.
2. Buscar marcadores con `find -maxdepth 3`, excluyendo `node_modules`, `vendor`, `.next`, `dist`, `build`, `.git`.
3. Convertir `$HOME` a `~` solo para mostrar; resolver a ruta absoluta al seleccionar.
4. Ordenar y deduplicar.
5. Si la lista está vacía: error con sugerencia de `--to`.
6. Mostrar numeración en `stderr`; pedir `Elige número (o ruta): `.
7. Aceptar número válido o ruta manual. Número fuera de rango: repetir o error accionable.

## Segunda pregunta (opcional)

Si no se pasó `--copy`, el menú pregunta modo:

```text
1) package (file:) - usa gestor detectado
2) copy (vendor)   - estable, sin Node/PM
```

Default `1`.

## Restricciones

- Sin `eval`.
- Sin `read` sin `-r`.
- Sin depender de `dialog`/`whiptail`.
- Funciona con `sh` POSIX.
