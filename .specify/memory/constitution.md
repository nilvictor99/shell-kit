# Constitución de shell-kit

Estas reglas gobran toda skill, plantilla y script de este proyecto.

## Principios

1. **Shell primero, sin Node para instalar.** Los instaladores y launchers son `sh` puro; Node/npm/pnpm/yarn/bun solo aparecen como dependencia detectada del proyecto destino, nunca como requisito del script.
2. **Comandos cortos por diseño.** Ningún flujo habitual exige al usuario escribir rutas largas. El script por defecto abre un menú o detecta el contexto; las rutas largas son opciones avanzadas (`--to`).
3. **Modularidad.** Lógica compartida en `lib/*.sh`; cada skill cubre una responsabilidad y referencia archivos concretos. Un script se compone de módulos, no de copias.
4. **Seguridad antes que conveniencia.** `--dry-run` antes de escribir, confirmación antes de borrar, nunca `rm -rf` sobre rutas calculadas sin validar, sin `eval` de entrada del usuario.
5. **Idempotencia.** Ejecutar dos veces el mismo script produce el mismo estado; reinstalar no duplica dependencias ni punteros.
6. **Observabilidad.** Todo script imprime origen, destino, modo y acción; errores explican cómo corregir (no solo `exit 1`).
7. **Portabilidad POSIX.** `#!/bin/sh`, sin bashisms; uso de `find`, `sed`, `awk`, `dirname`, `basename` disponibles en Ubuntu. Opcional `bash` solo cuando se declare explícitamente.
8. **Contratos explícitos.** Flags, mensajes y archivos generados están documentados en `contracts/`. Los tests validan el contrato, no la implementación.
9. **Ejemplos reales.** Cada patrón se demuestra con un caso concreto (instalar un paquete local en una app TS, iniciar un proyecto, desinstalar).
10. **Alcance mínimo.** No se agrega una skill sin una tarea del spec que la justifique.

## Puertas de calidad

- `sh -n` pasa para todo `.sh`.
- `--dry-run` no modifica archivos.
- `--list` funciona sin TTY.
- Una instalación se puede deshacer con `--uninstall`.
- El README y los contratos coinciden con el comportamiento real.
