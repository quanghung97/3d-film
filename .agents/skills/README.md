# Agent Workspace Skills Guide

This directory contains workspace skills. The skills are not a linear checklist; they are routed by the user's request, the owning repo/subrepo, and the current platform capabilities.

Root/user instructions still have priority over skill guidance. In this workspace, do not read files whose names contain `HUMAN`.

---

## Platform Rules

### Windows Command Blocks

If the host operating system is Windows, run Bash-style command blocks from skills inside Git Bash (`bash.exe`). Do not run Unix snippets such as `find`, `if [ -f ... ]`, command substitutions, or shell variable assignments directly in PowerShell or Cmd.

```powershell
bash -c "git status --short"
```

### Codex Tool Mapping

These skills were written with several agent platforms in mind. In Codex:

| Skill reference | Codex behavior |
| :--- | :--- |
| `Skill` tool | Read only the relevant `SKILL.md` files and any directly needed references. |
| `TodoWrite` | Use `update_plan`. |
| `Task` subagent | Use `multi_agent_v1.spawn_agent` / `wait_agent` / `close_agent` only when the current platform exposes them and current instructions permit delegation. |
| No subagent support or delegation not permitted | Use `executing-plans` or local focused execution. |
| `Read`, `Edit`, `Bash` | Use native Codex file and shell tools. |

Use `tool_search` to discover deferred subagent tools only when a skill or user request actually requires that capability.

---

## Actual Router Flow

Every controller turn starts by checking applicable skills. A dispatched subagent follows only the task it was given and may skip the global `using-skills` bootstrap when instructed by that skill.

```mermaid
flowchart TD
    start["User request"] --> boot["using-skills"]
    boot --> routeContext{"Need repo routing<br/>context?"}
    routeContext -->|Multi-subrepo, nested .agents,<br/>contracts, env, deployment| multi["working-in-multi-subrepo-workspaces"]
    routeContext -->|No| graphNeed{"Need CodeGraph<br/>context?"}
    multi --> graphNeed
    graphNeed -->|Existing-code architecture,<br/>ownership, affected areas| graphCtx["MCP CodeGraph"]
    graphNeed -->|No| classify{"Classify request"}
    graphCtx --> classify

    classify -->|Bug, test failure,<br/>unexpected behavior| debug["systematic-debugging -> test-driven-development"]
    classify -->|Skill authoring<br/>or skill maintenance| skillDocs["writing-skills"]
    classify -->|Author, edit, or change a<br/>constitution/SRS/design spec in docs/specs/| humanSpec["People author/update docs/specs/ and changes/<br/>(not a skill)"]
    classify -->|SRS, PRD, spec,<br/>requirements, acceptance criteria| srs["srs-intake"]
    classify -->|Creative work, feature,<br/>workflow, UI, auth, permissions,<br/>observable behavior| brainstorm["brainstorming"]
    classify -->|Pure API/schema/generated client,<br/>env or deployment contract maintenance| planWithContract["writing-plans<br/>with api-contract-management"]
    classify -->|Pure DB schema, table/column,<br/>index, constraint, or migration| planWithDb["writing-plans<br/>with database-schema-management"]
    classify -->|Approved implementation plan| execute["using-git-worktrees -> execution choice"]
    classify -->|Clear non-bug implementation<br/>with no planning gap| tdd["test-driven-development"]
    classify -->|Code docs, explanation,<br/>graph context| docs["CodeGraph-backed docs output"]

    srs --> srsGate{"Route SRS"}
    srsGate -->|Feature or behavior| brainstorm
    srsGate -->|Author or change house spec| humanSpec
    srsGate -->|Pure contract maintenance| planWithContract
    srsGate -->|Bug or observed failure| debug
    srsGate -->|Docs only| docs

    verify["verification-before-completion"]
    brainstorm --> brainstormGate{"Design approved<br/>and planning requested?"}
    brainstormGate -->|Yes| approved["Approved brainstorm artifact<br/>docs/specs/planning/[feature]/YYYY-MM-DD-brainstorm.md"]
    brainstormGate -->|No, brainstorm only| verify
    approved --> plan["writing-plans"]
    humanSpec --> plan
    planWithContract --> planGate{"Execute implementation?"}
    planWithDb --> planGate
    plan --> planGate
    planGate -->|Yes| execute
    planGate -->|Plan/spec only| verify
    docs --> verify
    tdd --> verify
    debug --> verify
    skillDocs --> verify
    execute --> verify
    verify --> review{"Review required?"}
    review -->|Subagent task, major feature,<br/>or before merge| requestReview["requesting-code-review -> receiving-code-review"]
    review -->|No| finish{"Branch finalization needed?"}
    requestReview --> finish
    finish -->|Implementation complete,<br/>tests pass, integrate/PR/cleanup| branch["finishing-a-development-branch"]
    finish -->|Docs-only or no branch action| docNeed
    branch --> docNeed
    docNeed{"Meaningful behavior<br/>change to capture?"}
    docNeed -->|Yes| docFlow["documenting-feature-flow"]
    docNeed -->|No| done["Report verified result"]
    docFlow --> done
```

---

## Routing Rules

### 1. Bootstrap

Use [using-skills](using-skills/SKILL.md) before action. It provides the classification priority:

1. Bugs, test failures, unexpected behavior -> [systematic-debugging](systematic-debugging/SKILL.md).
2. Skill authoring or skill maintenance -> [writing-skills](writing-skills/SKILL.md).
3. Authoring, editing, or changing a constitution, SRS, or design spec in `docs/specs/` (including the `changes/<change-name>/` delta workflow) is written by people, not by a skill. Skills only reference those specs/changes as input.
4. SRS, PRD, spec, requirements, acceptance criteria -> [srs-intake](srs-intake/SKILL.md).
5. Feature, creative work, user workflow, UI, auth, permissions, onboarding, reporting, or behavior change -> [brainstorming](brainstorming/SKILL.md).
6. Pure API/schema/generated-client/env/deployment contract maintenance -> [writing-plans](writing-plans/SKILL.md) with [api-contract-management](api-contract-management/SKILL.md).
7. Pure database schema, table/column, index, constraint, or migration maintenance -> [writing-plans](writing-plans/SKILL.md) with [database-schema-management](database-schema-management/SKILL.md).
8. Implementation after requirements are clear -> [test-driven-development](test-driven-development/SKILL.md), or plan execution when a written plan exists.

### 2. Repo And Context Routing

Use [working-in-multi-subrepo-workspaces](working-in-multi-subrepo-workspaces/SKILL.md) when work touches `backend/`, `frontend/`, `mobile/`, `infra/`, `docs/`, nested `.agents`, nested git repos, contracts, env vars, or deployment config.

Choose the smallest owning repo/subrepo and run commands there unless root orchestration is required. Build a verification matrix for every affected subrepo.

Use MCP CodeGraph when architecture, ownership, dependencies, domain flows, diffs, or code documentation matter. Start with the owning repo/subrepo index; use `codegraph_explore` as the primary rich-context call; fall back to direct file reads only for routing confirmation, stale-file banners, or exact live content after recent edits. Graph output is context, not proof that code works.

### 3. Requirements Intake

Use [srs-intake](srs-intake/SKILL.md) for SRS/spec/PRD/issue/acceptance-criteria requests. A raw SRS is not automatically implementation-ready.

Route requirements as follows:

| Requirement type | Next skill |
| :--- | :--- |
| Feature, product behavior, UI, workflow, permissions, onboarding, notifications, reporting | [brainstorming](brainstorming/SKILL.md) |
| Author/edit a constitution, SRS, or design spec in `docs/specs/`, or change one already at `status: approved` | Written by people (not a skill); skills reference it as input |
| Pure API/schema/env/deployment contract maintenance with no product decision | [writing-plans](writing-plans/SKILL.md) + [api-contract-management](api-contract-management/SKILL.md) |
| Pure database schema/table/column/index/constraint/migration maintenance with no product decision | [writing-plans](writing-plans/SKILL.md) + [database-schema-management](database-schema-management/SKILL.md) |
| Bug or observed failure | [systematic-debugging](systematic-debugging/SKILL.md) |
| Docs-only explanation or update | Answer/update docs only |

#### Spec Authoring (House Methodology)

This workspace keeps the living specs in `docs/specs/` (structure in `docs/README.md`) across four tiers: `00-constitution.md` (Tier 0, `PRIN-NNN`), `srs/` (Tier 1, WHAT/WHY, `REQ-ID` + GIVEN/WHEN/THEN), `design/` (Tier 2, HOW), and `planning/` (Tier 3, generated by writing-plans). **Tiers 0–2 and the `changes/<change-name>/` delta workflow are written and maintained by people** (BA, Product, Tech Lead) — no skill authors or edits them. Skills only *reference* those specs and change requests as input and link them from `planning/` artifacts; if a required spec element is missing (`REQ-ID`, `PRIN-NNN`, or an approved spec that needs changing), the skill stops and asks the user to write/update it.

### 4. Brainstorming To Planning

[brainstorming](brainstorming/SKILL.md) is required before creative work, product features, UI/workflow changes, new components, or observable behavior changes that need design decisions. It must produce an approved design artifact at `docs/specs/planning/[feature]/YYYY-MM-DD-brainstorm.md` before planning. Trivial mechanical edits, config-only changes, and direct bug fixes with clear expected behavior should route to the appropriate execution/debugging workflow instead.

After the brainstorm artifact is written, self-reviewed, and user-approved, the next workflow skill is [writing-plans](writing-plans/SKILL.md). House SRS/Design specs in `docs/specs/` are written by people; the plan references them as input — if the design needs requirements that have no `REQ-ID` yet, ask the user to capture them in `docs/specs/srs/` first.

### 5. Planning

[writing-plans](writing-plans/SKILL.md) is for approved, implementation-ready work. Plans are saved to `docs/specs/planning/[feature]/YYYY-MM-DD-plan.md` (the Tier-3 path in `docs/README.md`) unless the user specifies another path. Before decomposing, the plan is checked against `docs/specs/00-constitution.md` (`PRIN-NNN`) and each task traces to a `REQ-ID` from `docs/specs/srs/`.

During planning:

| Trigger | Required reference artifact |
| :--- | :--- |
| Product/user-facing behavior | house SRS in `docs/specs/srs/` (written by people); standalone [writing-prds](writing-prds/SKILL.md) -> `docs/specs/planning/[feature]/YYYY-MM-DD-prd.md` only when explicitly requested or no SRS tier exists |
| API, schema, generated client, SDK, env/port/auth, producer-consumer boundary | [api-contract-management](api-contract-management/SKILL.md) -> `docs/specs/planning/[feature]/YYYY-MM-DD-api-contract.md` |
| Database table/column, type, index, constraint, or migration | [database-schema-management](database-schema-management/SKILL.md) -> `docs/specs/planning/[feature]/YYYY-MM-DD-database.md` |
| Existing architecture or dependency uncertainty | CodeGraph query output as planning context |

Do not use PRD, API contract, or database artifacts as replacements for the source SRS/spec/brainstorm. Link them as references from the plan.

### 6. Execution

Before executing an implementation plan, use [using-git-worktrees](using-git-worktrees/SKILL.md) unless the platform already provides isolation or the user explicitly declines.

Execution choices:

| Situation | Skill |
| :--- | :--- |
| Independent plan tasks and subagent support is available/permitted | [subagent-driven-development](subagent-driven-development/SKILL.md) |
| No subagent support, delegation not permitted, or tasks are tightly coupled | [executing-plans](executing-plans/SKILL.md) |
| Multiple independent failures/domains with disjoint write scopes | [dispatching-parallel-agents](dispatching-parallel-agents/SKILL.md) |
| Direct feature/bugfix without a written plan | [test-driven-development](test-driven-development/SKILL.md) |

### 7. Verification, Review, Finish

Use [verification-before-completion](verification-before-completion/SKILL.md) before any completion, fixed, passing, commit, or PR claim. In multi-subrepo workspaces, verify by matrix.

Use [requesting-code-review](requesting-code-review/SKILL.md) after each subagent-driven task, after major features, and before merge. Use [receiving-code-review](receiving-code-review/SKILL.md) before applying review feedback.

Use [finishing-a-development-branch](finishing-a-development-branch/SKILL.md) only after implementation is complete and required checks pass, when deciding merge, PR, or cleanup.

### 8. Document Feature Flow

Use [documenting-feature-flow](documenting-feature-flow/SKILL.md) after a feature or bugfix is implemented and verified and it has a meaningful behavior change. It traces the real flow with CodeGraph and writes a how-it-works mermaid doc into `docs/architecture/` (also runnable as `/document-flow <feature>` on Claude Code). Skip for trivial changes with no behavior change (pure config/doc edits).

---

## Code Understanding And Documentation

Use MCP CodeGraph directly for codebase structure, symbol lookup, callers, callees, impact analysis, and architecture context:

| Task | CodeGraph tool |
| :--- | :--- |
| Verify index health | `codegraph_status` |
| List indexed files and layout | `codegraph_files` |
| Find exact symbol names | `codegraph_search` |
| Explore architecture, flows, or symbols | `codegraph_explore` |
| Inspect one trimmed or ambiguous symbol | `codegraph_node` |
| Trace callers or callees | `codegraph_callers` / `codegraph_callees` |
| Estimate refactor blast radius | `codegraph_impact` |

For "how does X work?", module surveys, and related-symbol questions, prefer one focused `codegraph_explore` query over `rg`/Read discovery. Do not re-open source already returned by CodeGraph unless the response marks a file stale or exact live content is required.

Run `codegraph init -i` from the owning repo/subrepo when an index is missing. During normal MCP sessions, CodeGraph auto-syncs through its watcher; run `codegraph sync` after branch switches or batch edits when the existing index is stale, and use `codegraph index --force` when coverage is wrong enough to need a clean rebuild.

---

## Skills Quick Reference

| Phase | Skill | When to use |
| :--- | :--- | :--- |
| Bootstrapping | [using-skills](using-skills/SKILL.md) | Start of controller turns; choose and load relevant skills before action. |
| Workspace Context | [working-in-multi-subrepo-workspaces](working-in-multi-subrepo-workspaces/SKILL.md) | Multi-module/subrepo workspaces, nested `.agents`, contracts, env, deployment, or cross-boundary changes. |
| Requirements Intake | [srs-intake](srs-intake/SKILL.md) | SRS/spec/PRD/issues/acceptance criteria or requests to plan/implement from requirements. |
| Requirements & Design | [brainstorming](brainstorming/SKILL.md) | Creative work, product features, UI/workflow changes, new components, or observable behavior changes that need design decisions before planning. |
| Planning | [writing-plans](writing-plans/SKILL.md) | Approved implementation-ready work that needs a task plan. |
| Planning | [writing-prds](writing-prds/SKILL.md) | Product/user-facing reference requirements for plans. |
| Planning | [api-contract-management](api-contract-management/SKILL.md) | Producer-consumer contracts, schemas, generated clients, SDKs, env/port/auth, deployment boundaries. |
| Planning | [database-schema-management](database-schema-management/SKILL.md) | Database tables/columns, types, constraints, indexes, migrations, backfills, ORM schema, data integrity. |
| Execution Prep | [using-git-worktrees](using-git-worktrees/SKILL.md) | Isolated workspace setup before feature work or plan execution. |
| Execution | [subagent-driven-development](subagent-driven-development/SKILL.md) | Execute independent plan tasks with subagents and two-stage review. |
| Execution | [executing-plans](executing-plans/SKILL.md) | Execute a written plan locally when subagents are unavailable or unsuitable. |
| Execution | [dispatching-parallel-agents](dispatching-parallel-agents/SKILL.md) | Parallel independent failures/domains with disjoint write scopes. |
| Development | [test-driven-development](test-driven-development/SKILL.md) | Feature or bugfix implementation before writing production code. |
| Development | [systematic-debugging](systematic-debugging/SKILL.md) | Bugs, test failures, and unexpected behavior. |
| Verification & Review | [verification-before-completion](verification-before-completion/SKILL.md) | Fresh evidence before completion/fixed/passing/commit/PR claims. |
| Verification & Review | [requesting-code-review](requesting-code-review/SKILL.md) | Review after subagent tasks, major features, or before merge. |
| Verification & Review | [receiving-code-review](receiving-code-review/SKILL.md) | Evaluate and apply review feedback rigorously. |
| Branch Finalization | [finishing-a-development-branch](finishing-a-development-branch/SKILL.md) | Merge, PR, or cleanup decisions after verified implementation work. |
| Documentation | [documenting-feature-flow](documenting-feature-flow/SKILL.md) | Capture a finished, verified feature's runtime behavior as a mermaid how-it-works doc in `docs/architecture/`. |
| Meta / Authoring | [writing-skills](writing-skills/SKILL.md) | Create, edit, or verify skills and skill documentation. |
