#!/usr/bin/env bash
# Writes ~/.codex/AGENTS.md. Codex does not load @file lines, so each shared rule goes in as text.
# Run it again after changing one of the rules below.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KITS="$HOME/Documents/Projects/Personal"
PLUGINS="$HOME/.gemini/config/plugins"
OUT="$HOME/.codex/AGENTS.md"

mkdir -p "$(dirname "$OUT")"
TMP="$(mktemp "$OUT.XXXXXX")"
trap 'rm -f "$TMP"' EXIT

add() {
  if [[ ! -f "$1" ]]; then
    echo "WARN: $1 not found; Codex will not get this rule." >&2
    return
  fi
  echo
  sed -e '/^<!--.*-->$/d' -e "s|(\.\./skills/craft-kit/|($KITS/craft-kit/skills/craft-kit/|g" "$1" | sed '/./,$!d'
}

{
  sed "s|\$HOME|$HOME|g" "$REPO_ROOT/agents/codex-AGENTS.md"
  add "$REPO_ROOT/agents/rtk/codex-RTK.md"
  add "$KITS/memory-kit/rules/AGENTS.md"
  add "$KITS/craft-kit/rules/AGENTS.md"
  add "$REPO_ROOT/agents/local-env-AGENTS.md"
  # Private notes stay on this Mac and are never part of this repo.
  if [[ -f "$PLUGINS/personal-notes/rules/AGENTS.md" ]]; then
    add "$PLUGINS/personal-notes/rules/AGENTS.md"
  fi
} > "$TMP"

chmod 644 "$TMP"
mv "$TMP" "$OUT"
echo "Wrote $OUT"
