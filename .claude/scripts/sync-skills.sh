#!/usr/bin/env bash
# Mirror canonical skills from .agents/skills/ into .claude/skills/ so Claude Code
# can discover them. .claude/skills/ is a generated mirror — do NOT edit it by
# hand; edit the canonical sources in .agents/skills/ instead.
#
# This runs for the repo root AND every subrepo that has its own .agents/skills/
# (e.g. frontend/, backend/). Claude Code auto-discovers nested .claude/skills/
# on demand when you work with files inside that subrepo, so mirroring there makes
# subrepo-local skills available without manual loading.
#
# Run automatically via the SessionStart hook (see .claude/settings.json), or
# manually: bash .claude/scripts/sync-skills.sh
set -euo pipefail

# Resolve repo root from this script's location (.claude/scripts/ -> repo root).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# mirror_skills <base-dir>: mirror <base-dir>/.agents/skills -> <base-dir>/.claude/skills.
# No-op when the base dir has no canonical skills source.
mirror_skills() {
  local base="$1"
  local src="$base/.agents/skills/"
  local dest="$base/.claude/skills/"

  [ -d "$src" ] || return 0
  # Skip when the source has no skill directories — avoids creating an empty mirror.
  [ -n "$(find "$src" -mindepth 1 -maxdepth 1 -type d -print -quit)" ] || return 0
  mkdir -p "$dest"

  if command -v rsync >/dev/null 2>&1; then
    # --delete keeps dest an exact mirror (removes skills deleted upstream).
    rsync -a --delete "$src" "$dest"
  else
    # Fallback without rsync: wipe and recopy.
    rm -rf "${dest:?}/"* 2>/dev/null || true
    # "$src" ends in "/", so "${src}." is ".../skills/." — copy the dir CONTENTS
    # into $dest (not the dir itself). The "." is intentional; don't remove it.
    cp -R "${src}." "$dest"
  fi

  local count
  count="$(find "$dest" -maxdepth 1 -mindepth 1 -type d | wc -l | tr -d ' ')"
  echo "sync-skills: mirrored $count skills into ${dest#"$REPO_ROOT/"}"
}

# Root skills.
mirror_skills "$REPO_ROOT"

# Subrepo skills: any direct child dir of the repo root with its own .agents/skills/.
for sub in "$REPO_ROOT"/*/; do
  sub="${sub%/}"
  [ -d "$sub/.agents/skills" ] || continue
  mirror_skills "$sub"
done
