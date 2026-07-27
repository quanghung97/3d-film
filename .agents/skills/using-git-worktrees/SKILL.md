---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from current workspace or before executing implementation plans - ensures an isolated workspace exists via native tools or git worktree fallback
---

# Using Git Worktrees

## Overview

Ensure work happens in an isolated workspace. Prefer your platform's native worktree tools. Fall back to manual git worktrees only when no native tool is available.

**Core principle:** Detect existing isolation first. Then use native tools. Then fall back to git. Never fight the harness.

**Announce at start:** "I'm using the using-git-worktrees skill to set up an isolated workspace."

**Multi-subrepo guard:** If the workspace has subrepos or modules such as `backend/`, `frontend/`, `mobile/`, `infra/`, nested `.agents`, or per-subproject dependency files, use **REQUIRED SUB-SKILL:** working-in-multi-subrepo-workspaces before setup or baseline verification.

## Step 0: Detect Existing Isolation

**Before creating anything, check if you are already in an isolated workspace.**

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
```

**Submodule guard:** `GIT_DIR != GIT_COMMON` is also true inside git submodules. Before concluding "already in a worktree," verify you are not in a submodule:

```bash
# If this returns a path, you're in a submodule, not a worktree — treat as normal repo
git rev-parse --show-superproject-working-tree 2>/dev/null
```

**If `GIT_DIR != GIT_COMMON` (and not a submodule):** You are already in a linked worktree. Skip to Step 2 (Project Setup). Do NOT create another worktree.

Report with branch state:

- On a branch: "Already in isolated workspace at `<path>` on branch `<name>`."
- Detached HEAD: "Already in isolated workspace at `<path>` (detached HEAD, externally managed). Branch creation needed at finish time."

**If `GIT_DIR == GIT_COMMON` (or in a submodule):** You are in a normal repo checkout.

Has the user already indicated their worktree preference in your instructions? If not, ask for consent before creating a worktree:

> "Would you like me to set up an isolated worktree? It protects your current branch from changes."

Honor any existing declared preference without asking. If the user declines consent, work in place and skip to Step 2.

## Step 1: Create Isolated Workspace

**You have two mechanisms. Try them in this order.**

### 1a. Native Worktree Tools (preferred)

The user has asked for an isolated workspace (Step 0 consent). Do you already have a way to create a worktree? It might be a tool with a name like `EnterWorktree`, `WorktreeCreate`, a `/worktree` command, or a `--worktree` flag. If you do, use it and skip to Step 2.

Native tools handle directory placement, branch creation, and cleanup automatically. Using `git worktree add` when you have a native tool creates phantom state your harness can't see or manage.

Only proceed to Step 1b if you have no native worktree tool available.

### 1b. Git Worktree Fallback

**Only use this if Step 1a does not apply** — you have no native worktree tool available. Create a worktree manually using git.

#### Directory Selection

Follow this priority order. Explicit user preference always beats observed filesystem state.

1. **Check your instructions for a declared worktree directory preference.** If the user has already specified one, use it without asking.

2. **Check for an existing project-local worktree directory:**

   ```bash
   ls -d .worktrees 2>/dev/null     # Preferred (hidden)
   ls -d worktrees 2>/dev/null      # Alternative
   ```

   If found, use it. If both exist, `.worktrees` wins.

3. **If there is no other guidance available**, default to `.worktrees/` at the project root.

#### Safety Verification (project-local directories only)

**MUST verify directory is ignored before creating worktree:**

```bash
git check-ignore -q .worktrees 2>/dev/null || git check-ignore -q worktrees 2>/dev/null
```

**If NOT ignored:** Add to .gitignore, commit the change, then proceed.

**Why critical:** Prevents accidentally committing worktree contents to repository.

#### Create the Worktree

```bash
# Determine path based on chosen location
path="$LOCATION/$BRANCH_NAME"

git worktree add "$path" -b "$BRANCH_NAME"
cd "$path"
```

**Sandbox fallback:** If `git worktree add` fails with a permission error (sandbox denial), tell the user the sandbox blocked worktree creation and you're working in the current directory instead. Then run setup and baseline tests in place.

## Step 2: Project Setup

Auto-detect and run appropriate setup. In a single-project repo, detect from the current directory:

```bash
# Node.js
if [ -f package.json ]; then npm install; fi

# Rust
if [ -f Cargo.toml ]; then cargo build; fi

# Python
if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f pyproject.toml ]; then poetry install; fi

# Go
if [ -f go.mod ]; then go mod download; fi
```

In a multi-subrepo workspace, do not stop at root if root has no dependency files. Build a setup row for each affected subrepo in the verification matrix.

## Step 2.5: CodeGraph Setup (ensures code intelligence in worktree)

**When creating a worktree, CodeGraph database is NOT automatically available.**

By default `git worktree add` only checks out tracked files. The `.codegraph/`
directory contains a local SQLite database (`.codegraph/codegraph.db`) that is
**gitignored** — worktrees start with an empty `.codegraph/`.

**This project has a SessionStart hook** (`codegraph-sync.sh`) that auto-detects
worktrees and creates symlinks to the main repo's database. Check if it worked:

```bash
# Verify CodeGraph is available inside the worktree
ls -la .codegraph/codegraph.db 2>/dev/null && echo "✓ CodeGraph linked" || echo "✗ No CodeGraph"
```

If `codegraph.db` is a symlink pointing to the main repo, the MCP server can
serve queries against the shared index. **If missing**, the symlink setup was
skipped (e.g. sandbox blocked the hook). You can run it manually from the
worktree:

```bash
bash "$CLAUDE_PROJECT_DIR/.claude/scripts/codegraph-sync.sh"
```

**Caveats:**

| Limitation | Impact |
|---|---|
| Read-only index | The worktree's CodeGraph is a symlink — do NOT run `codegraph index` or `codegraph init` inside the worktree. Index writes would corrupt the shared database. |
| Stale index | The main repo's database reflects committed `HEAD`. Files changed in the worktree but not committed are invisible to CodeGraph queries. Use `rg` / `Read` / `codegraph_node` for worktree-local files that have been edited. |
| Concurrent access | MCP CodeGraph server from the worktree talks to the same database. If both repos write concurrently, SQLite may lock. The hook's symlink is read-only by convention. |

**When dispatching sub-agents from a worktree,** pass the full project path
to the root repository for CodeGraph queries:

```text
Use codegraph_explore("...", {projectPath: "/full/path/to/root"})
```

Sub-agents that create their own isolated worktree (isolation: "worktree") inherit
the same symlink caveats — ensure they also run `codegraph-sync.sh` or use
`projectPath`.

## Step 3: Verify Clean Baseline

Run tests to ensure workspace starts clean. In a single-project repo:

```bash
# Use project-appropriate command
npm test / cargo test / pytest / go test ./...
```

In a multi-subrepo workspace, use the verification matrix from working-in-multi-subrepo-workspaces.

**If tests fail:** Report failures, ask whether to proceed or investigate.

**If tests pass:** Report ready.

### Report

```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

## Quick Reference

| Situation                      | Action                                                       |
| ------------------------------ | ------------------------------------------------------------ |
| Already in linked worktree     | Skip creation (Step 0)                                       |
| In a submodule                 | Treat as normal repo (Step 0 guard)                          |
| Native worktree tool available | Use it (Step 1a)                                             |
| No native tool                 | Git worktree fallback (Step 1b)                              |
| `.worktrees/` exists           | Use it (verify ignored)                                      |
| `worktrees/` exists            | Use it (verify ignored)                                      |
| Both exist                     | Use `.worktrees/`                                            |
| Neither exists                 | Check instruction file, then default `.worktrees/`           |
| Directory not ignored          | Add to .gitignore + commit                                   |
| Permission error on create     | Sandbox fallback, work in place                              |
| Tests fail during baseline     | Report failures + ask                                        |
| No package.json/Cargo.toml     | Skip dependency install                                      |
| Multi-subrepo workspace        | Use working-in-multi-subrepo-workspaces and verify by matrix |
| CodeGraph in worktree          | Check for symlinked `.codegraph/codegraph.db` (Step 2.5)     |
| Worktree → sub-agent           | Pass `{projectPath: mainRepoPath}` to codegraph tools        |
| Running `codegraph index` in worktree | Don't — symlink db → corruption. Run from main repo only     |

## Common Mistakes

### Fighting the harness

- **Problem:** Using `git worktree add` when the platform already provides isolation
- **Fix:** Step 0 detects existing isolation. Step 1a defers to native tools.

### Skipping detection

- **Problem:** Creating a nested worktree inside an existing one
- **Fix:** Always run Step 0 before creating anything

### Skipping ignore verification

- **Problem:** Worktree contents get tracked, pollute git status
- **Fix:** Always use `git check-ignore` before creating project-local worktree

### Assuming directory location

- **Problem:** Creates inconsistency, violates project conventions
- **Fix:** Follow priority: explicit instructions > existing project-local directory > default

### Proceeding with failing tests

- **Problem:** Can't distinguish new bugs from pre-existing issues
- **Fix:** Report failures, get explicit permission to proceed

### Ignoring CodeGraph in worktree

- **Problem:** Sub-agents in worktree isolation run `codegraph_explore` against the
  worktree's empty `.codegraph/` and get no results, silently losing context or
  falling back to slow grep/read sweeps.
- **Fix:** Step 2.5 provisions symlinks automatically via the SessionStart hook.
  Verify symlink existence and know the caveats (stale index for uncommitted files).

## Red Flags

**Never:**

- Create a worktree when Step 0 detects existing isolation
- Use `git worktree add` when you have a native worktree tool (e.g., `EnterWorktree`). This is the #1 mistake — if you have it, use it.
- Skip Step 1a by jumping straight to Step 1b's git commands
- Create worktree without verifying it's ignored (project-local)
- Skip baseline test verification
- Proceed with failing tests without asking
- Treat root-level "no package.json/go.mod" as proof that no setup or tests are needed in a multi-subrepo workspace

**Always:**

- Run Step 0 detection first
- Prefer native tools over git fallback
- Follow directory priority: explicit instructions > existing project-local directory > default
- Verify directory is ignored for project-local
- Auto-detect and run project setup
- Verify clean test baseline
- In multi-subrepo workspaces, use the working-in-multi-subrepo-workspaces skill and its verification matrix for setup and baseline verification
