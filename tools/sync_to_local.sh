#!/bin/bash
# sync_to_local.sh - maintainer tool: makes the skill that Claude Code uses on THIS PC (~/.claude/skills/ishmael-style-A)
# an exact copy of this repository's skills/ishmael-style-A. The old copy is MOVED to ~/.claude/skills-backup/ first (nothing is deleted).
# Rule: edit the skill HERE (the repository), then run this script. Your paths live in ~/.ishmael-style-A.env, not in the skill.
R="$(cd "$(dirname "$0")/.." && pwd)"; DST="$HOME/.claude/skills/ishmael-style-A"; BK="$HOME/.claude/skills-backup/ishmael-style-A-$(date +%Y%m%d-%H%M%S)"
[ -d "$R/skills/ishmael-style-A" ] || { echo "repository skill folder not found"; exit 1; }
mkdir -p "$HOME/.claude/skills-backup"
if [ -d "$DST" ]; then mv "$DST" "$BK" || exit 1; echo "old copy moved to $BK"; fi
cp -r "$R/skills/ishmael-style-A" "$DST" && echo "synced -> $DST"
