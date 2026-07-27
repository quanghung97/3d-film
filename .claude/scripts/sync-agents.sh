#!/usr/bin/env bash
# Mirror canonical subagent definitions from .agents/agents/ into .claude/agents/ so
# Claude Code can discover them. Claude Code auto-discovers .claude/agents/*.md
# natively as subagent types. .claude/agents/ is a generated mirror — do NOT edit it
# by hand; edit the canonical sources in .agents/agents/ instead.
#
# This runs for the repo root AND every subrepo that has its own .agents/agents/
# (e.g. frontend/, backend/). Claude Code discovers nested .claude/agents/ for the
# directory it is working in, so mirroring there makes subrepo-local agents apply.
#
# Run automatically via the SessionStart hook (see .claude/settings.json), or
# manually: bash .claude/scripts/sync-agents.sh
set -euo pipefail

# Resolve repo root from this script's location (.claude/scripts/ -> repo root).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# mirror_agents <base-dir>: mirror <base-dir>/.agents/agents -> <base-dir>/.claude/agents.
# No-op when the base dir has no canonical agents source.
mirror_agents() {
  local base="$1"
  local src="$base/.agents/agents/"
  local dest="$base/.claude/agents/"

  [ -d "$src" ] || return 0
  # Skip when the source has no agent files — avoids creating an empty mirror.
  [ -n "$(find "$src" -mindepth 1 -name '*.md' -print -quit)" ] || return 0
  mkdir -p "$dest"

  if command -v rsync >/dev/null 2>&1; then
    # --delete keeps dest an exact mirror (removes agents deleted upstream).
    # Exclude README.md: it documents the canonical dir, not an agent to load.
    rsync -a --delete --exclude 'README.md' "$src" "$dest"
  else
    # Fallback without rsync: wipe and recopy.
    rm -rf "${dest:?}/"* 2>/dev/null || true
    # "$src" ends in "/", so "${src}." is ".../agents/." — copy the dir CONTENTS
    # into $dest (not the dir itself). The "." is intentional; don't remove it.
    cp -R "${src}." "$dest"
    rm -f "$dest/README.md"
  fi

  local count
  count="$(find "$dest" -type f -name '*.md' | wc -l | tr -d ' ')"
  echo "sync-agents: mirrored $count agents into ${dest#"$REPO_ROOT/"}"
}

# Root agents.
mirror_agents "$REPO_ROOT"

# Subrepo agents: any direct child dir of the repo root with its own .agents/agents/.
for sub in "$REPO_ROOT"/*/; do
  sub="${sub%/}"
  [ -d "$sub/.agents/agents" ] || continue
  mirror_agents "$sub"
done
