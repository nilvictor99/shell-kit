#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
SPEC_DIR="$ROOT/specs/001-shell-kit"
mkdir -p "$SPEC_DIR"

if [ ! -f "$SPEC_DIR/spec.md" ]; then
  echo "Falta $SPEC_DIR/spec.md" >&2
  exit 1
fi
if [ ! -f "$SPEC_DIR/plan.md" ]; then
  cp "$ROOT/.specify/templates/plan-template.md" "$SPEC_DIR/plan.md"
fi

BRANCH="$(git -C "$ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || printf 'no-git')"

printf '{"FEATURE_SPEC":"%s/spec.md","IMPL_PLAN":"%s/plan.md","FEATURE_DIR":"%s","BRANCH":"%s"}\n' \
  "$SPEC_DIR" "$SPEC_DIR" "$SPEC_DIR" "$BRANCH"
