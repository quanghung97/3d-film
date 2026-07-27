---
name: working-in-multi-subrepo-workspaces
description: Use when a workspace contains multiple subrepos or modules such as backend, frontend, mobile, infra, nested .agents folders, per-subproject dependency files, or changes that may cross subsystem boundaries
---

# Working In Multi-Subrepo Workspaces

## Overview

Multi-subrepo workspaces need topology discovery before commands run. Root may be only orchestration; each subrepo can have its own `.agents`, toolchain, git state, and verification commands.

**Core principle:** Map the workspace first, choose the correct subrepo context, then build a verification matrix for the touched subrepos.

## When To Use

Use when you see:

- Top-level directories like `backend/`, `frontend/`, `mobile/`, `infra/`, `docs/`, `packages/`, `services/`, or `apps/`
- Nested `.agents/skills`, `.git`, `package.json`, `go.mod`, `pyproject.toml`, `pubspec.yaml`, `Cargo.toml`, `Dockerfile`, or `docker-compose.yml`
- API contracts, shared schemas, generated clients, env vars, deployment config, or local dev stack changes

Do not assume the current directory is the correct project root.

## Process

1. **Map topology**

   ```bash
   rg --files -g '!.git' -g '!node_modules' -g '!dist' -g '!build' | head -200
   find . -maxdepth 3 -type d -name .agents -o -name .git
   ```

   Note each subrepo/module, instruction file, skill folder, and dependency/config file.

2. **Choose context**
   Work from the smallest subrepo that owns the change. If root orchestration is required, say so and run from root. Prefer nearest instruction files and the subrepo's own skills.

   **Subrepo Skill Gate:** Before planning, editing, reviewing, or dispatching work for a subrepo:

   - Read that subrepo's nearest `AGENTS.md`.
   - List that subrepo's skills when present, from the path your harness reads — Claude Code: `<subrepo>/.claude/skills/` (synced mirror); Codex: `<subrepo>/.agents/skills/` (canonical). Edit skills only in canonical `.agents/skills/`.
   - Load the relevant local skills for that task and repo.
   - If no local skill applies, state that explicitly.
   - For subagents, include this gate in the prompt and require their report to list the local `AGENTS.md` and local skills they used.

   Do not proceed with subrepo work from global/root skills alone when local skills exist.

3. **Use CodeGraph context before design when topology is unclear**
   If ownership, cross-layer dependencies, affected areas, or code documentation are not obvious from direct inspection, use MCP CodeGraph from root (the only CodeGraph index in this workspace — no subrepo has its own index). Start with `codegraph_status` from root; use `codegraph_files` with a path filter to scope results to the target subrepo; use `codegraph_explore` as the primary context call for architecture, flows, and related symbols. Use `codegraph_search` only to find exact symbol names, `codegraph_node` only for trimmed or ambiguous bodies, and `codegraph_callers`, `codegraph_callees`, or `codegraph_impact` for dependency tracing and refactor blast radius. If the root index is missing, run `codegraph init -i` from root; if stale, run `codegraph sync` or `codegraph index --force` from root. Never run `codegraph init` inside a subrepo. Treat CodeGraph output as context only, not verification.

4. **Create a verification matrix**

   | Subrepo     | Change Type    | Setup                   | Focused Check           | Final Check         |
   | ----------- | -------------- | ----------------------- | ----------------------- | ------------------- |
   | `backend/`  | Go/API/data    | `go mod download`       | `go test ./path/...`    | `go test ./...`     |
   | `frontend/` | UI/client      | package-manager install | route/component test    | lint + test + build |
   | `mobile/`   | app/client     | platform install        | screen/unit test        | platform test/build |
   | `infra/`    | compose/deploy | validate env            | `docker compose config` | smoke/health checks |

   Fill only rows that exist or are affected. For empty subrepos, record that no verification exists yet.

5. **Track cross-subrepo effects**
   If backend changes affect frontend/mobile clients, generated SDKs, OpenAPI/GraphQL/protobuf schemas, webhooks, env vars, ports, or auth flows, route through writing-plans and use **REQUIRED SUB-SKILL:** api-contract-management there. The plan must reference `docs/specs/planning/[feature]/YYYY-MM-DD-api-contract.md`.

   If backend changes touch database tables, columns, types, constraints, indexes, or migrations, route through writing-plans and use **REQUIRED SUB-SKILL:** database-schema-management there. The plan must reference `docs/specs/planning/[feature]/YYYY-MM-DD-database.md`.

6. **Verify by matrix**
   Before completion claims, run every required row or state exactly which row could not run and why.

## Quick Reference

| Situation                                              | Action                                                         |
| ------------------------------------------------------ | -------------------------------------------------------------- |
| Root has no build files                                | Look inside subrepos before skipping setup                     |
| Nested `.agents` exists                                | Prefer nearest skill guidance for that subrepo                 |
| Dispatching subagent into a subrepo                    | Prompt must require nearest `AGENTS.md` plus relevant local skills, and report evidence |
| Multiple subrepos touched                              | Build one verification matrix covering all touched areas       |
| Ownership, architecture, or affected areas are unclear | Use MCP CodeGraph (root index only) before brainstorming or planning |
| CodeGraph already returned source                      | Do not re-read it unless stale or exact live content is needed        |
| Need subrepo-scoped CodeGraph results                  | Use `codegraph_files` or `codegraph_explore` with subrepo path filter |
| API/schema/env boundary changed                        | Route through writing-plans; use api-contract-management there |
| DB schema/index/constraint/migration changed           | Route through writing-plans; use database-schema-management there |
| Command fails from root                                | Re-run from owning subrepo if that is the intended context     |

## Common Mistakes

- Running root-level tests and claiming all subrepos are verified.
- Editing backend contract code without updating frontend/mobile clients.
- Ignoring `infra/` because it is "just config".
- Loading only global skills when a subrepo has its own `.agents/skills`.
- Accepting a subagent report that does not say which subrepo skills were checked or used.
- Treating CodeGraph output as test/build verification.
- Running `codegraph init` inside a subrepo — only root has a `.codegraph` index.
- Treating an empty subrepo as irrelevant without noting that verification is not available yet.
