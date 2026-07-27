---
name: using-codegraph-in-multi-subrepo
description: Use when exploring, changing, reviewing, or debugging code in this multi-subrepo workspace and CodeGraph may answer ownership, architecture, dependency, symbol, trace, caller/callee, impact, or index-coverage questions
---

# Using CodeGraph In Multi-Subrepo

## Overview

Use CodeGraph as the first discovery layer, then confirm repo scope with the filesystem and nearest instructions. In this workspace, root is orchestration and subrepos may have separate `.git` and `.agents` state.

Primary rule: answer architecture, ownership, "how does X work?", symbol, caller/callee, impact, and module-survey questions with a few focused CodeGraph calls. Prefer `codegraph_explore` for rich context because it returns relevant source and relationships in one call. Do not rebuild the same context with broad `rg`/Read sweeps.

## Workspace Routing

Subrepos: `backend/`, `frontend/`, `mobile/`, `infra/`, `docs/`

Known CodeGraph state from inspection:

- **Root only has `.codegraph`.** There is no separate CodeGraph index in any subrepo.
- All CodeGraph queries use the root index regardless of which subrepo you are working in.
- CodeGraph honors project `.gitignore` for source discovery. `.codegraph/.gitignore` only protects CodeGraph's own local data from Git; do not assume it excludes source paths from the graph.
- Root instructions forbid reading filenames containing `HUMAN`; preserve that rule during filesystem confirmation.

If this map might be stale, refresh it with:

```bash
find . -maxdepth 3 -type d -name .codegraph
rg --files -g '!**/*HUMAN*' -g '!**/.git/**' -g '!**/node_modules/**' | head -200
```

## Discovery Flow

1. Choose the owning repo first. Use the nearest `AGENTS.md`, `.git`, dependency files, and `.agents/skills`.
2. Run `codegraph_status` from root — this is the only CodeGraph index in the workspace. All subrepo queries use the root index. If status reports `Pending sync`, avoid conclusions from those specific files until the sync finishes or read only the named stale files directly.
3. Run `codegraph_files` when coverage matters. Compare with `rg --files -g '!**/*HUMAN*'` only to confirm index coverage or suspicious results.
4. If no index exists, run `codegraph init -i` from root. If an existing index has wrong coverage after a branch switch or batch edit, run `codegraph sync`; use `codegraph index --force` when a clean rebuild is needed. During normal MCP sessions, the watcher and staleness banner usually make manual sync unnecessary.
5. Use `codegraph_explore` for architecture, "how does X work", module survey, domain flow, or several related symbols. Prefer one focused natural-language query plus key file/symbol names.
6. Use `codegraph_search` only when you need symbol names before the main query. Use `codegraph_node` only when `explore` trims a body or a symbol is ambiguous.
7. Use `codegraph_callers`, `codegraph_callees`, and `codegraph_impact` before refactors, API behavior changes, or test-selection decisions. If the platform exposes `codegraph_trace` or `codegraph_context`, use `trace` for "how does X reach Y?" and `context` for task-sized context; otherwise use `explore` plus callers/callees.
8. Do not re-open source already returned by `codegraph_explore` unless CodeGraph explicitly marks that file stale or exact live content is required after a recent edit.
9. Treat CodeGraph as discovery only. Verification still requires the owning repo's tests, lint, build, config validation, or the multi-subrepo verification matrix.

## Query Patterns

| Task                          | First CodeGraph Move                                       | Follow-Up                                                                   |
| ----------------------------- | ---------------------------------------------------------- | --------------------------------------------------------------------------- |
| Find owner or module          | `codegraph_status` then `codegraph_files`                  | Confirm with nearest `AGENTS.md` and `rg --files`                           |
| Find a symbol name            | `codegraph_search "symbol"`                                | Feed the exact symbol/file into `codegraph_explore` or `codegraph_node`      |
| Understand behavior           | `codegraph_explore "feature symbol file"`                  | Use `codegraph_node` only for trimmed or ambiguous bodies                   |
| Trace a bug                   | `codegraph_explore` around symptom and entrypoint          | Use `codegraph_trace` if exposed; otherwise callers/callees                 |
| Refactor a symbol             | `codegraph_impact` depth 2                                 | Inspect callers before editing                                              |
| Cross-subrepo change          | Query root for topology and each owning subrepo separately | Use API contract workflow for schema, env, SDK, webhook, or auth boundaries |
| Missing or suspicious results | Compare `.codegraph` presence and `rg --files`             | Re-index with `codegraph index --force` if discovery depends on it          |

## Current Workspace Traps

- There is only one CodeGraph index at root. Do not attempt to run `codegraph init` or `codegraph sync` inside any subrepo — queries for all subrepos go through the root index.
- Root CodeGraph indexes the entire workspace including subrepos. Use `codegraph_files` with a path filter (e.g. `backend/`) to scope results to a specific subrepo area.
- Do not assume adding `.agents`, `.codex`, `.claude`, or `.cursor` to `.codegraph/.gitignore` cleans the graph. If `codegraph_files` still lists those paths after `codegraph index --force`, the graph is behaving according to project `.gitignore`, not the `.codegraph` data ignore file.
- Do not re-open source already returned by `codegraph_explore`; use `codegraph_node` for one symbol when more detail is needed.
- Do not run `codegraph sync` after every edit. The MCP watcher auto-syncs; react to stale-file banners by reading only the named files directly.
- When dispatching or handing off to another agent, pass the relevant CodeGraph excerpts and affected symbols. Do not make the worker rediscover the same area with broad grep/read scans.

## Common Mistakes

- Querying root because it is the shell cwd, then editing a subrepo based on root-only context.
- Treating CodeGraph output as test/build verification.
- Ignoring stale-index signs: unexpected file counts, languages that do not match disk, or repeated root summaries from different project paths.
- Using CodeGraph for the first clue, then doing a full filesystem exploration anyway.
- Reading a `HUMAN` file while trying to confirm file coverage.
