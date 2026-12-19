# Tareas: shell-kit

**Entrada**: `specs/001-shell-kit/spec.md`, `plan.md`, `data-model.md`, `contracts/`, `research.md`, `quickstart.md`

## Phase 1: Setup

- [x] T001 Create directory structure `skills/`, `lib/`, `templates/`, `examples/`, `scripts/`, `tests/` in `shell-kit/` per `specs/001-shell-kit/plan.md`.
- [x] T002 [P] Create root `shell-kit/README.md` with installation, menu usage and `@shell-kit-suite` instructions.

## Phase 2: Foundational

- [x] T003 Implement shared POSIX helpers in `shell-kit/lib/common.sh` following `specs/001-shell-kit/contracts/library-contract.md`.
- [x] T004 [P] Add fixture package under `shell-kit/examples/fixture-package/` (`package.json`, `index.js`, `index.d.ts`, `tokens.css`, `react/Decor.js`, `svg/dot.svg`, `LICENSE`) for reproducible demos.

## Phase 3: User Story 1 — Menú en lugar de comando largo (P1)

**Goal**: ejecutar un script corto y elegir proyecto desde un menú.  
**Independent test**: `sh templates/launcher.sh --list` detecta la fixture; con TTY muestra menú; sin TTY falla con `--to`.

- [x] T005 [P] [US1] Create `shell-kit/skills/sh-interactive-menu/SKILL.md` with menu rules from `specs/001-shell-kit/contracts/menu-contract.md`.
- [x] T006 [US1] Implement menu-first launcher in `shell-kit/templates/launcher.sh` supporting `--list`, positional path, TTY menu and non-TTY error.
- [x] T007 [US1] Verify `shell-kit/templates/launcher.sh` against `contracts/cli-contract.md` and `contracts/menu-contract.md` in `shell-kit/tests/run-tests.sh`.

## Phase 4: User Story 2 — Instalador modular y estable (P1)

**Goal**: instalar paquete local con modos `package` y `copy`, y desinstalar.  
**Independent test**: `--dry-run` no escribe; `--copy --uninstall` elimina `vendor/decor-kit` de la fixture.

- [x] T008 [P] [US2] Create `shell-kit/skills/sh-installer-patterns/SKILL.md` with `package`/`copy`/`uninstall` modes from `contracts/installer-contract.md`.
- [x] T009 [US2] Implement `shell-kit/templates/installer.sh` with PM detection, file dependency, vendor copy, `--dry-run` and `--uninstall` per `contracts/installer-contract.md`.
- [x] T010 [US2] Create `shell-kit/examples/decor-kit-style-install.sh` adapting `templates/installer.sh` to the decor-kit case.

## Phase 5: User Story 3 — Reglas y vocabulario para agentes (P1)

**Goal**: dar a los agentes reglas, parámetros y ejemplos consistentes.  
**Independent test**: todas las skills tienen frontmatter, al menos una referencia a archivo concreto y la skill de entrada lista los 8 IDs.

- [x] T011 [P] [US3] Create entry router `shell-kit/skills/shell-kit/SKILL.md` listing all skill IDs and usage `@shell-kit-suite`.
- [x] T012 [P] [US3] Create `shell-kit/skills/sh-script-foundations/SKILL.md` with POSIX rules and module layout.
- [x] T013 [P] [US3] Create `shell-kit/skills/sh-cli-parameters/SKILL.md` with flag table and help rules from `contracts/cli-contract.md`.
- [x] T014 [P] [US3] Create `shell-kit/skills/sh-project-detection/SKILL.md` with markers, excluded paths and `SHELL_KIT_PROJECT_ROOTS` override.
- [x] T015 [P] [US3] Create `shell-kit/skills/sh-safety-idempotency/SKILL.md` with dry-run, confirmation and no-eval rules.
- [x] T016 [P] [US3] Create `shell-kit/skills/sh-testing-validation/SKILL.md` with `sh -n`, fixture and dry-run checks.

## Phase 6: User Story 4 — Plantillas y ejemplos reales (P2)

**Goal**: plantillas y ejemplos copiables con cambios mínimos.  
**Independent test**: `sh -n` pasa en `templates/*.sh` y `examples/*.sh`; el ejemplo de inicio ofrece `dev/build/preview`.

- [x] T017 [P] [US4] Create `shell-kit/skills/sh-templates-examples/SKILL.md` mapping each template/example to its use case.
- [x] T018 [US4] Create `shell-kit/examples/start-app.sh` launcher that offers start options (`dev`, `build`, `preview`) using detected PM.
- [x] T019 [US4] Ensure `shell-kit/templates/*.sh` and `shell-kit/examples/*.sh` pass `sh -n` in `shell-kit/tests/run-tests.sh`.

## Phase 7: User Story 5 — Instalación global del conjunto (P2)

**Goal**: `install.sh` global con vault, puntero y config idempotente.  
**Independent test**: dos ejecuciones consecutivas dejan una sola entrada en config; `--uninstall` limpia todo.

- [x] T020 [P] [US5] Create `shell-kit/scripts/install_skill_library.py` to copy skills, write pointer and register vault idempotently in JSONC.
- [x] T021 [US5] Implement `shell-kit/install.sh` with `--dry-run`, `--uninstall`, `OPENCODE_CONFIG_DIR` override and manifest `~/.config/opencode/skill-libraries/.skiss-installed-shell-kit.json`.
- [x] T022 [US5] Test install/uninstall against a temp config in `shell-kit/tests/run-tests.sh` without touching the real OpenCode config.

## Phase 8: User Story 6 — Validación reproducible (P3)

**Goal**: comandos de validación documentados y ejecutables.  
**Independent test**: `sh tests/run-tests.sh` termina con 0 y cubre todos los contratos.

- [x] T023 [US6] Implement `shell-kit/tests/run-tests.sh` covering syntax, `--list`, dry-run, real copy install, uninstall and idempotent config.
- [x] T024 [US6] Update `shell-kit/specs/001-shell-kit/quickstart.md` to match the final script names and fixture paths.

## Phase 9: User Story 7 — Reinstalación consciente (P2)

**Goal**: detectar instalación previa y preguntar antes de reinstalar.  
**Independent test**: segunda ejecución sin TTY no reinstala; menú con TTY ofrece 1/2/3; `--force` y `--uninstall` funcionan sin preguntar.

- [x] T026 [US7] Add `--check` detection to `shell-kit/scripts/install_skill_library.py` for vault, pointer, manifest and config entry.
- [x] T027 [US7] Add previous-install menu and `--force`/`--keep` handling to `shell-kit/install.sh`.
- [x] T028 [US7] Extend `shell-kit/tests/run-tests.sh`, `README.md`, `quickstart.md` and `contracts/skill-library-installer-contract.md` with the decision flow.

## Phase 10: User Story 8 — Actualizar paquetes locales (P2)

**Goal**: detectar y aplicar cambios en paquetes locales mantenidos manualmente.  
**Independent test**: `--check` detecta archivo modificado en origen; `--update` lo aplica; `--dry-run` no escribe.

- [x] T029 [P] [US8] Create `shell-kit/skills/sh-updater-local/SKILL.md` with update rules from `specs/001-shell-kit/contracts/updater-contract.md`.
- [x] T030 [US8] Implement `shell-kit/templates/updater.sh` with `--check`, `--update`, `--list`, `--dry-run`, `--uninstall` for `copy` and `package` modes.
- [x] T031 [US8] Create `shell-kit/examples/decor-kit-style-update.sh` adapting `templates/updater.sh` to the decor-kit case.
- [x] T032 [US8] Extend `shell-kit/tests/run-tests.sh`, `README.md`, `quickstart.md` with the update flow.

## Final Phase: Polish & Cross-Cutting Concerns

- [x] T033 Validate docs/contracts consistency and mark tasks complete in `shell-kit/specs/001-shell-kit/tasks.md`.

## Dependencies

```text
T001
 ├─ T003 ──┬─ T006 ── T007
 │         ├─ T009 ── T010
 │         └─ T018
 ├─ T004 ──┴─ T010 ── T023
 ├─ T002
 ├─ T005 ── T007
 ├─ T008 ── T010
 ├─ T011..T016 (paralelas tras T001)
 ├─ T017 ── T019
 ├─ T020 ── T021 ── T022 ── T023
 ├─ T023 ── T024 ── T025
 ├─ T026 ── T027 ── T028 ── T025
 └─ T029 ── T030 ── T031 ── T032 ── T033
```

US1 y US2 son independientes entre sí salvo por `lib/common.sh`. US3 y US4 pueden avanzar en paralelo tras el setup. US5 depende solo del listado final de skills. US6 depende de todas las piezas ejecutables.

## Parallel Execution Examples

```text
# Ola 1 (tras T001)
T002, T003, T004, T005, T008, T011, T012, T013, T014, T015, T016, T017, T020

# Ola 2
T006, T009, T018, T021

# Ola 3
T007, T010, T019, T022

# Ola 4
T023, T024

# Ola 5
T029, T030

# Ola 6
T031, T032

# Cierre
T033
```

## Implementation Strategy

**MVP**: US1 + US2 + US5. Entrega un menú corto, un instalador estable y la instalación global del conjunto. Después se agregan US3 (skills de reglas), US4 (plantillas), US6 (tests), US7 (reinstalación consciente) y US8 (actualización de paquetes locales). Cada fase deja el proyecto usable y verificable.
