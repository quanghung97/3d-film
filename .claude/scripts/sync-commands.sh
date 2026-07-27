#!/usr/bin/env bash
# Mirror canonical slash commands from .agents/commands/ into .claude/commands/ so
# Claude Code can discover them. Claude Code auto-discovers .claude/commands/*.md
# natively as /<name>. .claude/commands/ is a generated mirror — do NOT edit it by
# hand; edit the canonical sources in .agents/commands/ instead.
#
# This runs for the repo root AND every subrepo that has its own .agents/commands/
# (e.g. frontend/, backend/). Claude Code discovers nested .claude/commands/ for the
# directory it is working in, so mirroring there makes subrepo-local commands apply.
#
# Run automatically via the SessionStart hook (see .claude/settings.json), or
# manually: bash .claude/scripts/sync-commands.sh
set -euo pipefail

# Resolve repo root from this script's location (.claude/scripts/ -> repo root).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# mirror_commands <base-dir>: mirror <base-dir>/.agents/commands -> <base-dir>/.claude/commands.
# No-op when the base dir has no canonical commands source.
mirror_commands() {
  local base="$1"
  local src="$base/.agents/commands/"
  local dest="$base/.claude/commands/"

  [ -d "$src" ] || return 0
  # Skip when the source has no command files — avoids creating an empty mirror.
  [ -n "$(find "$src" -mindepth 1 -name '*.md' -print -quit)" ] || return 0
  mkdir -p "$dest"

  if command -v rsync >/dev/null 2>&1; then
    # --delete keeps dest an exact mirror (removes commands deleted upstream).
    # Exclude README.md: it documents the canonical dir, not a command to load.
    rsync -a --delete --exclude 'README.md' "$src" "$dest"
  else
    # Fallback without rsync: wipe and recopy.
    rm -rf "${dest:?}/"* 2>/dev/null || true
    # "$src" ends in "/", so "${src}." is ".../commands/." — copy the dir CONTENTS
    # into $dest (not the dir itself). The "." is intentional; don't remove it.
    cp -R "${src}." "$dest"
    rm -f "$dest/README.md"
  fi

  local count
  count="$(find "$dest" -type f -name '*.md' | wc -l | tr -d ' ')"
  echo "sync-commands: mirrored $count commands into ${dest#"$REPO_ROOT/"}"
}

# Root commands.
mirror_commands "$REPO_ROOT"

# Subrepo commands: any direct child dir of the repo root with its own .agents/commands/.
for sub in "$REPO_ROOT"/*/; do
  sub="${sub%/}"
  [ -d "$sub/.agents/commands" ] || continue
  mirror_commands "$sub"
done
