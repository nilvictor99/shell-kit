# Plan de implementación: shell-kit

**Fecha**: 2026-12-19  
**Especificación**: `specs/001-shell-kit/spec.md`  
**Rama**: `no-git`

## Technical Context

- **Lenguaje**: `sh` POSIX para todos los scripts; `python3` estándar solo para editar `opencode.jsonc`.
- **Dependencias**: herramientas base de Ubuntu (`find`, `sed`, `awk`, `dirname`, `basename`, `cp`, `mkdir`); sin Node/npm para instalar el conjunto ni para modo `copy`.
- **Integración**: vault de skills en `~/.config/opencode/skill-libraries/shell-kit/`, puntero en `~/.config/opencode/skills/shell-kit-suite/`, registro en `~/.config/opencode/opencode.jsonc`.
- **Plataforma**: Linux/Ubuntu, OpenCode global.
- **Convenciones**: `~/.config/opencode/AGENTS.md` y `.specify/memory/constitution.md`.
- **NEEDS CLARIFICATION**: ninguno; el usuario fijó alcance, estilo y caso de ejemplo.

## Constitution Check

| Principio | Estado | Justificación |
| --- | --- | --- |
| Shell primero, sin Node para instalar | OK | `install.sh` es `sh`; modo `copy` no invoca PM |
| Comandos cortos | OK | Menú por defecto; `--to` es opción avanzada |
| Modularidad | OK | `lib/common.sh` + skills por responsabilidad |
| Seguridad | OK | `--dry-run`, validación de rutas, sin `eval` |
| Idempotencia | OK | Reinstalar sobrescribe y no duplica config |
| Observabilidad | OK | `log()` imprime origen/destino/modo |
| Portabilidad POSIX | OK | `#!/bin/sh` y sin bashisms |
| Contratos explícitos | OK | `contracts/*.md` |
| Ejemplos reales | OK | Caso `decor-kit` como patrón |
| Alcance mínimo | OK | Solo lo pedido en spec |

## Phase 0: Research

Ver `research.md`. Decisiones: POSIX puro, detección por `package.json`/`tsconfig.*`, vault + puntero, JSONC editado con Python, modo `package` vs `copy`.

## Phase 1: Design

- `data-model.md`: entidades Skill, ShellModule, Launcher, Installer, TargetProject, Menu, Manifest.
- `contracts/`: CLI, menú, instalador de proyecto, librería compartida.
- `quickstart.md`: validación de instalación, menú, dry-run, uninstall.

## Post-design Constitution Check

Sin violaciones. La instalación global usa Python3 solo para modificar JSONC; no es una dependencia de ejecución de los scripts generados.
