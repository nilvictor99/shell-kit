#!/usr/bin/env python3
"""Instala/desinstala la biblioteca de skills shell-kit en OpenCode.

Solo usa la librería estándar. No depende de Node ni de jq.
"""

import argparse
import json
import re
import shutil
import sys
from pathlib import Path

LIBRARY = "shell-kit"
POINTER_NAME = "shell-kit-suite"
SUPPORT_DIRS = ("lib", "templates", "examples", "scripts", "tests", "specs")


def skill_dirs(root: Path):
    skills_root = root / "skills"
    if not skills_root.is_dir():
        raise SystemExit(f"No existe {skills_root}")
    found = sorted(
        p for p in skills_root.iterdir() if p.is_dir() and (p / "SKILL.md").is_file()
    )
    if not found:
        raise SystemExit(f"No hay skills en {skills_root}")
    return found


def skill_description(skill_dir: Path) -> str:
    text = (skill_dir / "SKILL.md").read_text(encoding="utf-8")
    for line in text.splitlines():
        if line.startswith("description:"):
            return line.split(":", 1)[1].strip().strip('"')
    return ""


def pointer_text(entries, vault: Path) -> str:
    lines = [
        "---",
        f"name: {POINTER_NAME}",
        f'description: "Colección completa de {len(entries)} skills de shell-kit. Mapa global y enrutado a skills específicas."',
        "---",
        "",
        "# shell-kit (colección completa)",
        "",
        f"{len(entries)} skills disponibles. Carga una específica con `@id`.",
        "",
        "## Skills",
        "",
    ]
    for skill_id, description in entries:
        lines.append(f"- **{skill_id}** — {description}")
    lines += [
        "",
        "## Uso",
        "",
        f"- Conjunto completo: `@{POINTER_NAME}`",
        "- Específica: `@sh-installer-patterns`, `@sh-interactive-menu`, etc.",
        "",
        f"**Vault:** `{vault}`",
        "",
        "> No invocar skills de forma recursiva: carga una sola vez por petición.",
        "",
    ]
    return "\n".join(lines)


def add_config_entry(config: Path, vault: Path, dry: bool) -> bool:
    if not config.exists():
        print(f"  aviso: no existe {config}; se omite registro")
        return False
    text = config.read_text(encoding="utf-8")
    needle = str(vault)
    if needle in text:
        print("  config: ya registrado")
        return False

    lines = text.splitlines(keepends=True)
    for index, line in enumerate(lines):
        if '"skills"' not in line or "[" not in line:
            continue
        indent = re.match(r"\s*", line).group(0)
        if "]" in line:
            match = re.match(r'^(\s*)"skills"\s*:\s*\[(.*)\](\s*,?\s*)$', line.rstrip("\n"))
            if match and match.group(2).strip():
                lines[index] = (
                    f'{match.group(1)}"skills": [{match.group(2)}, "{needle}"]'
                    f'{match.group(3)}\n'
                )
            elif match:
                comma = match.group(3).strip()
                lines[index] = (
                    f'{match.group(1)}"skills": [\n'
                    f'{match.group(1)}  "{needle}"\n'
                    f"{match.group(1)}]{comma}\n"
                )
        else:
            lines.insert(index + 1, f'{indent}  "{needle}",\n')
        if not dry:
            config.write_text("".join(lines), encoding="utf-8")
        print(f"  config: registrado {needle}")
        return True

    print(f"  aviso: no se encontró la clave skills en {config}")
    return False


def remove_config_entry(config: Path, vault: Path, dry: bool) -> bool:
    if not config.exists():
        return False
    text = config.read_text(encoding="utf-8")
    needle = str(vault)
    if needle not in text:
        return False
    cleaned = []
    for line in text.splitlines(keepends=True):
        new = line.replace(needle, "")
        if new.strip() in ("", ","):
            continue
        new = re.sub(r",\s*,", ",", new)
        new = re.sub(r"\[\s*,", "[", new)
        new = re.sub(r",\s*\]", "]", new)
        cleaned.append(new)
    if not dry:
        config.write_text("".join(cleaned), encoding="utf-8")
    print(f"  config: eliminado {needle}")
    return True


def installed_markers(config_dir: Path):
    vault = config_dir / "skill-libraries" / LIBRARY
    pointer = config_dir / "skills" / POINTER_NAME
    manifest = config_dir / "skill-libraries" / f".skiss-installed-{LIBRARY}.json"
    config = config_dir / "opencode.jsonc"
    marks = []
    if vault.exists():
        marks.append("vault")
    if pointer.exists():
        marks.append("puntero")
    if manifest.exists():
        marks.append("manifest")
    if config.exists() and str(vault) in config.read_text(encoding="utf-8"):
        marks.append("config")
    return marks


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--config-dir", type=Path)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--uninstall", action="store_true")
    parser.add_argument("--force", action="store_true", help="aceptado; el script sh ya resolvió la decisión")
    parser.add_argument("--keep", action="store_true", help="aceptado; el script sh ya resolvió la decisión")
    parser.add_argument("--check", action="store_true", help="imprime yes/no si hay instalación previa")
    args = parser.parse_args()

    root = args.root.expanduser().resolve()
    config_dir = (args.config_dir or Path.home() / ".config" / "opencode").expanduser().resolve()
    vault = config_dir / "skill-libraries" / LIBRARY
    pointer = config_dir / "skills" / POINTER_NAME
    config = config_dir / "opencode.jsonc"
    manifest = config_dir / "skill-libraries" / f".skiss-installed-{LIBRARY}.json"

    if args.check:
        marks = installed_markers(config_dir)
        print("yes" if marks else "no")
        if marks:
            print(f"  marcadores: {', '.join(marks)}", file=sys.stderr)
        return

    skills = skill_dirs(root)
    entries = [(p.name, skill_description(p)) for p in skills]
    dry = " (dry-run)" if args.dry_run else ""

    print(f"==> {LIBRARY}{dry}")
    print(f"   root:    {root}")
    print(f"   config:  {config_dir}")

    if args.uninstall:
        for path, label in ((vault, "vault"), (pointer, "puntero"), (manifest, "manifest")):
            if not path.exists():
                print(f"   {label}: no existe")
                continue
            if args.dry_run:
                print(f"   [dry-run] eliminar {label}: {path}")
            else:
                if path.is_dir():
                    shutil.rmtree(path)
                else:
                    path.unlink()
                print(f"   eliminado {label}: {path}")
        remove_config_entry(config, vault, args.dry_run)
        return

    if args.dry_run:
        print(f"   [dry-run] copiar {len(entries)} skills a {vault}")
        for name, _ in entries:
            print(f"     - {name}")
        for support in SUPPORT_DIRS:
            if (root / support).exists():
                print(f"   [dry-run] copiar soporte: {support}/")
        print(f"   [dry-run] escribir puntero: {pointer / 'SKILL.md'}")
    else:
        vault.mkdir(parents=True, exist_ok=True)
        for skill in skills:
            shutil.copytree(skill, vault / skill.name, dirs_exist_ok=True)
        for support in SUPPORT_DIRS:
            source = root / support
            if source.exists():
                shutil.copytree(source, vault / support, dirs_exist_ok=True)
        pointer.mkdir(parents=True, exist_ok=True)
        (pointer / "SKILL.md").write_text(pointer_text(entries, vault), encoding="utf-8")
        print(f"   skills copiadas: {len(entries)}")
        print(f"   puntero: {pointer / 'SKILL.md'}")

    add_config_entry(config, vault, args.dry_run)

    if not args.dry_run:
        payload = {
            "library": LIBRARY,
            "skills": [name for name, _ in entries],
            "pointer": str(pointer / "SKILL.md"),
            "vault": str(vault),
            "config": str(config),
            "agents": [],
        }
        manifest.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"   manifest: {manifest}")

    print(f"Listo. Usa @{POINTER_NAME} o @id específico.")


if __name__ == "__main__":
    try:
        main()
    except SystemExit as exc:
        raise
    except Exception as exc:  # pragma: no cover - mensaje accionable
        print(f"Error: {exc}", file=sys.stderr)
        sys.exit(1)
