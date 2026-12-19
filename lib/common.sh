#!/bin/sh
# Librería POSIX compartida. Solo define funciones; no produce efectos al ser sourced.

sk_log() { printf '%s\n' "$*"; }

sk_err() { printf '%s\n' "$*" >&2; }

sk_run() {
  if [ "${DRY:-0}" = "1" ]; then
    sk_log "   [dry-run] $*"
  else
    sk_log "   $ $*"
    "$@"
  fi
}

sk_run_in() {
  _sk_dir=$1
  shift
  if [ "${DRY:-0}" = "1" ]; then
    sk_log "   [dry-run] (cd $_sk_dir && $*)"
  else
    sk_log "   $ (cd $_sk_dir && $*)"
    (CDPATH= cd -- "$_sk_dir" && "$@")
  fi
}

sk_is_js_project() {
  _sk_dir=$1
  [ -f "$_sk_dir/package.json" ] && return 0
  [ -f "$_sk_dir/tsconfig.json" ] && return 0
  [ -f "$_sk_dir/jsconfig.json" ] && return 0
  [ -f "$_sk_dir/deno.json" ] && return 0
  [ -f "$_sk_dir/deno.jsonc" ] && return 0
  return 1
}

sk_detect_pm() {
  _sk_dir=$1
  _sk_forced=${2:-}
  if [ -n "$_sk_forced" ]; then
    printf '%s' "$_sk_forced"
    return 0
  fi
  [ -f "$_sk_dir/pnpm-lock.yaml" ] && { printf 'pnpm'; return 0; }
  [ -f "$_sk_dir/yarn.lock" ] && { printf 'yarn'; return 0; }
  [ -f "$_sk_dir/bun.lockb" ] && { printf 'bun'; return 0; }
  [ -f "$_sk_dir/bun.lock" ] && { printf 'bun'; return 0; }
  [ -f "$_sk_dir/package-lock.json" ] && { printf 'npm'; return 0; }
  for _sk_pm in pnpm bun yarn npm; do
    if command -v "$_sk_pm" >/dev/null 2>&1; then
      printf '%s' "$_sk_pm"
      return 0
    fi
  done
  printf 'none'
}

sk_scan_roots() {
  for _sk_root in "$@"; do
    [ -d "$_sk_root" ] || continue
    find "$_sk_root" -maxdepth 3 \
      \( -name package.json -o -name tsconfig.json -o -name jsconfig.json \
         -o -name deno.json -o -name deno.jsonc \) \
      -not -path '*/node_modules/*' -not -path '*/vendor/*' \
      -not -path '*/.next/*' -not -path '*/dist/*' -not -path '*/build/*' \
      -not -path '*/.git/*' 2>/dev/null | while IFS= read -r _sk_file; do
        dirname "$_sk_file"
      done
  done | sort -u
}

sk_display_path() { printf '%s' "$1" | sed "s#^$HOME#~#"; }

sk_expand_home() {
  case "$1" in
    '~'*) printf '%s%s' "$HOME" "${1#~}" ;;
    *) printf '%s' "$1" ;;
  esac
}

sk_pick_target() {
  _sk_roots="${SHELL_KIT_PROJECT_ROOTS:-$HOME/app $HOME/projects $HOME/dev $HOME/src}"
  # shellcheck disable=SC2086
  _sk_list=$(sk_scan_roots $_sk_roots)
  if [ -z "$_sk_list" ]; then
    sk_err "No se encontraron proyectos JS/TS en: $_sk_roots"
    sk_err "Usa --to /ruta/a/tu-proyecto o define SHELL_KIT_PROJECT_ROOTS."
    return 1
  fi

  sk_err "Proyectos JS/TS detectados:"
  _sk_i=1
  printf '%s\n' "$_sk_list" | while IFS= read -r _sk_path; do
    sk_err "  $_sk_i) $(sk_display_path "$_sk_path")"
    _sk_i=$((_sk_i + 1))
  done

  printf 'Elige número (o ruta): ' >&2
  IFS= read -r _sk_choice || return 1

  case "$_sk_choice" in
    '') return 1 ;;
    *[!0-9]*) sk_expand_home "$_sk_choice" ;;
    *) printf '%s\n' "$_sk_list" | sed -n "${_sk_choice}p" ;;
  esac
}
