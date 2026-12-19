# Research: shell-kit

## Decisión 1: POSIX `sh` como lenguaje base

- **Decisión**: todos los scripts usan `#!/bin/sh` y sintaxis POSIX.
- **Rationale**: los instaladores deben funcionar en Ubuntu sin instalar nada; evita dependencias de `bash` en entornos minimalistas.
- **Alternativas**: `bash` (más cómodo, pero no garantizado); Python (rompe la idea de "sh puro").

## Decisión 2: detección de proyecto por archivos marcadores

- **Decisión**: un directorio es proyecto JS/TS si tiene `package.json`, `tsconfig.json`, `jsconfig.json` o `deno.json*`. Se excluyen `node_modules`, `vendor`, `.next`, `dist`, `build`, `.git`.
- **Rationale**: cubre el caso real (app TS clonada) y evita falsos positivos de builds.
- **Alternativas**: preguntar siempre la ruta (comando largo); parsear lockfiles ( frágil ).

## Decisión 3: raíces de búsqueda configurables

- **Decisión**: `DECOR_KIT_PROJECT_ROOTS`-style variable genérica `SHELL_KIT_PROJECT_ROOTS`, con default `$HOME/app $HOME/projects $HOME/dev $HOME/src`.
- **Rationale**: el usuario tiene apps en `~/app`; permite ampliar sin tocar código.
- **Alternativas**: escanear todo `$HOME` (ruido y lentitud).

## Decisión 4: dos modos de instalación de paquete

- **Decisión**: `package` agrega dependencia `file:` con el PM detectado; `copy` copia runtime a `vendor/<pkg>/`.
- **Rationale**: `package` es cómodo; `copy` es estable y no requiere Node, además permite borrar el repo clonado.
- **Alternativas**: publicar en npm (fuera de alcance); symlinks (se rompen al mover).

## Decisión 5: vault + puntero para skills

- **Decisión**: skills reales en `~/.config/opencode/skill-libraries/shell-kit/`, puntero de colección en `~/.config/opencode/skills/shell-kit-suite/`, registro del vault en `opencode.jsonc`.
- **Rationale**: reproduce el patrón ya verificado con `dev-craft-skills` y `ui-design-craft`; permite `@shell-kit-suite` y `@id` específicos.
- **Alternativas**: copiar cada skill directamente en `skills/` (pierde vault); symlinks (ya descartados).

## Decisión 6: edición de JSONC con Python estándar

- **Decisión**: `install.sh` delega la inserción del vault a un heredoc de `python3` que respeta comentarios y evita duplicados.
- **Rationale**: `sed` rompería JSONC con comentarios; Python3 ya está disponible y no es dependencia del runtime de los scripts generados.
- **Alternativas**: `jq` (no siempre instalado), `sed` (frágil).

## Decisión 7: menú con fallback no interactivo

- **Decisión**: si hay TTY (`-t 0`) muestra menú; si no, exige `--to` y explica el error.
- **Rationale**: hace el script usable por humanos y por CI/agentes.
- **Alternativas**: fallar siempre sin args (rompe US1).

## Decisión 8: seguridad por diseño

- **Decisión**: `--dry-run` imprime acciones; borrado solo con `--uninstall` y rutas validadas; sin `eval`.
- **Rationale**: los scripts se ejecutan en proyectos reales del usuario.
- **Alternativas**: ejecutar y pedir perdón (inaceptable).
