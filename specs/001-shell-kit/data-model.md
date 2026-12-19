# Data Model: shell-kit

## Skill

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | string | kebab-case; coincide con nombre de carpeta |
| `description` | string | una línea, estilo OpenCode `name/description` frontmatter |
| `triggers` | string[] | español + inglés; incluye "sh", "instalador", "menú" |
| `body` | markdown | reglas, parámetros, ejemplo, referencias |
| `path` | path | `skills/<id>/SKILL.md` |

Relación: `Skill` referencia 1..n `ShellModule` o `Example`.

## ShellModule

| Campo | Tipo | Regla |
| --- | --- | --- |
| `name` | string | `lib/<name>.sh` |
| `exports` | string[] | funciones `sk_*` (prefijo de dominio) |
| `side_effects` | enum | `none` por defecto; solo `log` permite stdout |
| `posix` | bool | siempre `true` |

## Launcher

| Campo | Tipo | Regla |
| --- | --- | --- |
| `script` | path | `templates/launcher.sh` |
| `default_action` | enum | `menu` |
| `menu` | Menu | embebido o sourcing `lib/menu.sh` |
| `args` | CLIArgs | ver `contracts/cli-contract.md` |

## Installer

| Campo | Tipo | Regla |
| --- | --- | --- |
| `source` | path | directorio del paquete origen |
| `target` | path | proyecto detectado o `--to` |
| `mode` | enum | `package` \| `copy` |
| `dry_run` | bool | default `false` |
| `uninstall` | bool | default `false` |

Transiciones: `package -> copy` requiere `--copy`; `install -> uninstall` requiere `--uninstall`; `dry-run` no cambia estado.

## TargetProject

| Campo | Tipo | Regla |
| --- | --- | --- |
| `path` | path | absoluto |
| `markers` | string[] | al menos uno de `package.json`, `tsconfig.json`, `jsconfig.json`, `deno.json` |
| `package_manager` | enum | `npm` \| `pnpm` \| `yarn` \| `bun` \| `none` |
| `excluded` | bool | `true` si está bajo `node_modules/vendor/.next/dist/build/.git` |

## Menu

| Campo | Tipo | Regla |
| --- | --- | --- |
| `items` | TargetProject[] | ordenado y sin duplicados |
| `prompt` | string | `Elige número (o ruta): ` |
| `selection` | path \| índice | índice válido 1..n o ruta manual |
| `tty_required` | bool | `true` para mostrar; si no, error accionable |

## Manifest

| Campo | Tipo | Regla |
| --- | --- | --- |
| `library` | string | `shell-kit` |
| `skills` | string[] | IDs instalados |
| `pointer` | path | `~/.config/opencode/skills/shell-kit-suite/SKILL.md` |
| `vault` | path | `~/.config/opencode/skill-libraries/shell-kit` |
| `config` | path | `~/.config/opencode/opencode.jsonc` |

Validación: `skills` no contiene duplicados; `pointer` y `vault` existen tras instalar.
