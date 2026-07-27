#!/usr/bin/env bash
# codegraph-sync.sh — Init + sync CodeGraph across all subrepos in parallel.
# Used by SessionStart hook and PostToolUse hook (after git commit).
#
# Worktree support: if running inside a git worktree, symlink .codegraph
# database from the main repo (read-only) so sub-agents and sessions still
# have CodeGraph access.  Index writes are delegated to the main repo.

set -euo pipefail

# Only run if codegraph is available
if ! command -v codegraph &>/dev/null; then
  exit 0
fi

# Find the repo root (where .codegraph/ lives or should be created)
ROOT_DIR="${CLAUDE_PROJECT_DIR:-}"
if [ -z "$ROOT_DIR" ] || [ ! -d "$ROOT_DIR" ]; then
  ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
fi

GIT_COMMON="$(cd "$(git -C "$ROOT_DIR" rev-parse --git-common-dir 2>/dev/null)" 2>/dev/null && pwd -P)" || GIT_COMMON="$ROOT_DIR/.git"
GIT_DIR="$(cd "$(git -C "$ROOT_DIR" rev-parse --git-dir 2>/dev/null)" 2>/dev/null && pwd -P)" || GIT_DIR="$ROOT_DIR/.git"

# Detect if we are in a git worktree (GIT_DIR != GIT_COMMON, and not a submodule).
# Submodule guard: check for a superproject path.
SUPERPROJECT="$(git -C "$ROOT_DIR" rev-parse --show-superproject-working-tree 2>/dev/null || true)"

if [ "$GIT_DIR" != "$GIT_COMMON" ] && [ -z "$SUPERPROJECT" ]; then
  # ── We are in a worktree ──────────────────────────────────────────
  # GIT_COMMON/.. is the main working tree (e.g. root repo).
  MAIN_REPO="$(cd "$GIT_COMMON/.." && pwd -P)"

  cd "$ROOT_DIR"
  mkdir -p .codegraph

  # Symlink the database files from the main repo.
  # The main repo is expected to run init+sync on its own (normal session).
  # We only need read access to the shared index.
  for _cgf in codegraph.db codegraph.db-shm codegraph.db-wal; do
    if [ -f "$MAIN_REPO/.codegraph/$_cgf" ] && [ ! -L ".codegraph/$_cgf" ]; then
      ln -sf "$MAIN_REPO/.codegraph/$_cgf" ".codegraph/$_cgf" 2>/dev/null || true
    fi
  done

  # Attempt to symlink daemon.sock so the MCP server can talk to it.
  if [ -S "$MAIN_REPO/.codegraph/daemon.sock" ] && [ ! -L ".codegraph/daemon.sock" ]; then
    ln -sf "$MAIN_REPO/.codegraph/daemon.sock" ".codegraph/daemon.sock" 2>/dev/null || true
  fi

  # Do NOT run init/sync in a worktree — the main repo handles that.
  exit 0
fi

# ── Normal (non-worktree) session ─────────────────────────────────
cd "$ROOT_DIR"
codegraph init -i 2>/dev/null && codegraph sync 2>/dev/null
exit 0
