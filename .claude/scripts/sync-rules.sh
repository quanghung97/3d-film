#!/usr/bin/env bash
# Mirror canonical rules from .agents/rules/ into .claude/rules/ so Claude Code
# can discover them. Claude Code auto-discovers .claude/rules/*.md natively (loaded
# every session, or only when matching files are opened if the rule has a `paths:`
# frontmatter). .claude/rules/ is a generated mirror — do NOT edit it by hand; edit
# the canonical sources in .agents/rules/ instead.
#
# This runs for the repo root AND every subrepo that has its own .agents/rules/
# (e.g. frontend/, backend/). Claude Code discovers nested .claude/rules/ for the
# directory it is working in, so mirroring there makes subrepo-local rules apply.
#
# Run automatically via the SessionStart hook (see .claude/settings.json), or
# manually: bash .claude/scripts/sync-rules.sh
set -euo pipefail

# Resolve repo root from this script's location (.claude/scripts/ -> repo root).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# mirror_rules <base-dir>: mirror <base-dir>/.agents/rules -> <base-dir>/.claude/rules.
# No-op when the base dir has no canonical rules source.
mirror_rules() {
  local base="$1"
  local src="$base/.agents/rules/"
  local dest="$base/.claude/rules/"

  [ -d "$src" ] || return 0
  # Skip when the source has no rule files — avoids creating an empty mirror.
  [ -n "$(find "$src" -mindepth 1 -name '*.md' -print -quit)" ] || return 0
  mkdir -p "$dest"

  if command -v rsync >/dev/null 2>&1; then
    # --delete keeps dest an exact mirror (removes rules deleted upstream).
    # Exclude README.md: it documents the canonical dir, not a rule to load.
    rsync -a --delete --exclude 'README.md' "$src" "$dest"
  else
    # Fallback without rsync: wipe and recopy.
    rm -rf "${dest:?}/"* 2>/dev/null || true
    # "$src" ends in "/", so "${src}." is ".../rules/." — copy the dir CONTENTS
    # into $dest (not the dir itself). The "." is intentional; don't remove it.
    cp -R "${src}." "$dest"
    rm -f "$dest/README.md"
  fi

  local count
  count="$(find "$dest" -type f -name '*.md' | wc -l | tr -d ' ')"
  echo "sync-rules: mirrored $count rules into ${dest#"$REPO_ROOT/"}"
}

# Root rules.
mirror_rules "$REPO_ROOT"

# Subrepo rules: any direct child dir of the repo root with its own .agents/rules/.
for sub in "$REPO_ROOT"/*/; do
  sub="${sub%/}"
  [ -d "$sub/.agents/rules" ] || continue
  mirror_rules "$sub"
done
