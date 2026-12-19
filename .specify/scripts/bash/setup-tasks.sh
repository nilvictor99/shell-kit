#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
SPEC_DIR="$ROOT/specs/001-shell-kit"
mkdir -p "$SPEC_DIR"

python3 - "$ROOT" "$SPEC_DIR" <<'PY'
import json, pathlib, sys
root = pathlib.Path(sys.argv[1])
feature = pathlib.Path(sys.argv[2])
template = root / ".specify/templates/tasks-template.md"
available = []
for p in sorted(feature.rglob("*")):
    if p.is_file() and p.name != "tasks.md":
        available.append(str(p.relative_to(feature)))
print(json.dumps({
    "FEATURE_DIR": str(feature),
    "TASKS_TEMPLATE": str(template),
    "TASKS_TEMPLATE_CONTENT": template.read_text(encoding="utf-8"),
    "AVAILABLE_DOCS": available,
}))
PY
