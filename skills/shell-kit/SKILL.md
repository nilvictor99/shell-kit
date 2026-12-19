---
name: shell-kit
description: "Colección completa de 9 skills para crear scripts sh estables, modulares y con menú: instaladores, launchers de inicio, detección de proyectos y validación. Spanish: crear sh, instalador sh, menú, comandos cortos, launcher."
---

# shell-kit (colección completa)

Úsala como mapa global cuando la tarea sea crear o mejorar un script `sh` de instalación, inicio o utilidad. Para una necesidad concreta, carga solo la skill específica con `@id`.

## Skills (9 específicas)

- **sh-script-foundations** — reglas POSIX, estructura de módulos y prefijo `sk_`.
- **sh-cli-parameters** — flags, help, atajo posicional y contrato de CLI.
- **sh-project-detection** — marcadores JS/TS, rutas excluidas y `SHELL_KIT_PROJECT_ROOTS`.
- **sh-interactive-menu** — menú numerado, fallback sin TTY y segunda pregunta de modo.
- **sh-installer-patterns** — modos `package` (file:) y `copy` (vendor), dry-run y uninstall.
- **sh-updater-local** — detecta y aplica actualizaciones de paquetes locales.
- **sh-safety-idempotency** — no `eval`, rutas validadas, borrado seguro y ejecución repetible.
- **sh-testing-validation** — `sh -n`, fixtures, dry-run y contratos.
- **sh-templates-examples** — plantillas y ejemplos listos para copiar.

## Reglas de enrutado

1. ¿Necesitas crear un script desde cero? Empieza por `sh-script-foundations` + `sh-cli-parameters`.
2. ¿El usuario no quiere escribir rutas largas? Carga `sh-interactive-menu` y `sh-project-detection`.
3. ¿Es un instalador de paquete local? Carga `sh-installer-patterns` y `sh-safety-idempotency`.
4. ¿Hay que verificarlo? Carga `sh-testing-validation`.
5. ¿Quieres copiar y adaptar? Carga `sh-templates-examples`.

## Uso en OpenCode

```text
@shell-kit-suite              # colección completa
@sh-installer-patterns        # skill específica
```

No invoques skills de forma recursiva: carga una sola vez por petición.

## Referencias

- Contratos: `specs/001-shell-kit/contracts/`
- Librería: `lib/common.sh`
- Plantillas: `templates/launcher.sh`, `templates/installer.sh`
- Ejemplos: `examples/decor-kit-style-install.sh`, `examples/start-app.sh`
- Instalador global: `install.sh`
