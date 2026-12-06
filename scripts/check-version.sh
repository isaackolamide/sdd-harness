#!/usr/bin/env bash
# Checks the plugin version contract:
#   1. plugin.json carries the same version as .claude-plugin/plugin.json
#      (in this repo plugin.json is a symlink to it, so the check confirms the link target instead)
#   2. CHANGELOG.md's newest section is "## [<that version>] - YYYY-MM-DD"
#
# Usage: scripts/check-version.sh            # check the working tree
#        scripts/check-version.sh --staged   # check the git index (pre-commit hook)
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

MODE="${1:-}"
MANIFEST=".claude-plugin/plugin.json"
fail=0

read_file() {
  if [[ "$MODE" == "--staged" ]]; then
    git show ":$1" 2>/dev/null
  else
    cat "$1" 2>/dev/null
  fi
}

version_of() {
  read_file "$1" | sed -nE 's/^[[:space:]]*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p' | head -n1
}

is_symlink() {
  if [[ "$MODE" == "--staged" ]]; then
    [[ "$(git ls-files -s -- "$1" | cut -d' ' -f1)" == "120000" ]]
  else
    [[ -L "$1" ]]
  fi
}

# A staged symlink's blob is its target path, not the JSON, so it cannot be read for a version.
symlink_target() {
  if [[ "$MODE" == "--staged" ]]; then
    git show ":$1" 2>/dev/null
  else
    readlink "$1"
  fi
}

claude_v="$(version_of "$MANIFEST")"
if [[ -z "$claude_v" ]]; then
  echo "check-version: could not read \"version\" from $MANIFEST" >&2
  exit 1
fi

if is_symlink plugin.json; then
  target="$(symlink_target plugin.json)"
  if [[ "$target" != "$MANIFEST" ]]; then
    echo "check-version: plugin.json is a symlink to '$target', expected '$MANIFEST'" >&2
    fail=1
  fi
else
  root_v="$(version_of plugin.json)"
  if [[ -z "$root_v" ]]; then
    echo "check-version: could not read \"version\" from plugin.json" >&2
    exit 1
  fi
  if [[ "$root_v" != "$claude_v" ]]; then
    echo "check-version: manifest versions differ: plugin.json=$root_v, $MANIFEST=$claude_v" >&2
    fail=1
  fi
fi

top_heading="$(read_file CHANGELOG.md | grep -m1 -E '^## \[' || true)"
expected_re="^## \[${claude_v//./\\.}\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$"

if [[ -z "$top_heading" ]]; then
  echo "check-version: CHANGELOG.md is missing or has no '## [x.y.z] - YYYY-MM-DD' sections" >&2
  fail=1
elif ! [[ "$top_heading" =~ $expected_re ]]; then
  echo "check-version: newest CHANGELOG.md section is '$top_heading'" >&2
  echo "               expected '## [$claude_v] - YYYY-MM-DD' at the top. Add an entry for this version." >&2
  fail=1
fi

if [[ $fail -eq 0 && "$MODE" != "--staged" ]]; then
  echo "check-version: OK ($claude_v)"
fi
exit $fail
