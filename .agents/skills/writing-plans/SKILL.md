---
name: writing-plans
description: Use when an approved implementation-ready spec or requirements packet exists for a multi-step task, before touching code
---

# Writing Plans

## Overview

Write compact implementation plans that route work, not source dumps. Document the goal, references, owned files, task order, test behaviors, verification commands, and review checkpoints. Link PRD/API/database/design artifacts instead of restating them. DRY. YAGNI. TDD. Frequent commits at task boundaries.

> **Mobile exception:** `[MOBILE]` tasks are not TDD and do not write tests. Verification for `[MOBILE]` tasks is static/code analysis (lint, type/build check, code review against the referenced contract) instead of a RED/GREEN test cycle. See "Mobile: no TDD, code-analyze only" under Task Structure for the concrete task shape.

Assume they are a skilled developer, but know almost nothing about our toolset or problem domain. Assume they don't know good test design very well.

**Announce at start:** "I'm using the writing-plans skill to create the implementation plan."

**Context:** If working in an isolated worktree, it should have been created via the `using-git-worktrees` skill at execution time.

**Save plans to:** `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md` — the Tier-3 planning path named in `docs/README.md`. `[detail]` is the specific sub-topic of this artifact (e.g. `restore-purchase` inside a `paywall` feature folder); reuse `[feature]` as `[detail]` when the feature name is already specific enough. All supporting artifacts (brainstorm, PRD, API contract, database) live in the same `docs/specs/planning/[feature]/` folder, so the plan and the artifacts it references sit side by side.

- Each planning artifact opens with YAML frontmatter `status: active | superseded`. When a later plan replaces this one, write the new dated file as `status: active` and set the old plan to `status: superseded`; references must point at the `active` version.
- (User preferences for plan location override this default)


## Plan Tiers — match ceremony to task size

Classify the work FIRST, then write only the structure that tier needs. The Parts, mandatory layer tags, per-part verification matrix, and full reference header below are **required for Full-stack plans**. Forcing them onto a one-file fix burns tokens and buries the actual task in boilerplate.

| Tier | When it applies | Plan shape |
| --- | --- | --- |
| **Micro** | One file or a tight cluster; bugfix, config tweak, copy change, small local refactor. No API/schema/env/contract change, no cross-layer impact. | Mini-plan: trimmed header (Goal + the 1–2 references that apply) and 1–3 tasks. No Parts, no layer tags. Include all execution-critical detail proportionate to the work's complexity; there is no word-count target or cap. |
| **Single-layer** | All work lives in ONE subrepo (backend-only, frontend-only, mobile-only, infra-only) — a service refactor, one UI screen, a CLI, a library. Touches only its own tests (mobile: touches only its own code-analysis verification — see Mobile exception above). | One Part (or none), tasks carry that one layer's tag or stay untagged since they're uniform. Compact header — list only references that apply. Include all detail required to implement and verify every coherent slice; there is no word-count target or cap. |
| **Full-stack / multi-subsystem** | Work spans 2+ layers (e.g. BE + FE), or changes an API/schema/env boundary consumed across layers. | Full structure below: Parts ordered by dependency, mandatory layer tags, per-part verification. Include all cross-layer contracts, dependencies, rollout constraints, and verification detail needed for unambiguous execution; there is no word-count target or cap. |

If you're between two tiers, pick the lighter one and add a Part or a layer tag only where a real boundary forces it. The contract, red flags, and "no placeholders" rules apply to **every** tier — only the structural ceremony scales.

## Compact Plan Contract

The implementation plan is an execution map. It is not the place to paste complete source files, migrations, OpenAPI documents, env files, or test bodies that already belong in code or supporting artifacts.

**Plan size:** There is no word-count target or cap for any tier. Size the plan by the work's actual complexity and include the maximum useful detail needed for correct, unambiguous implementation and verification. Optimize for execution quality, information density, and readability—not for the smallest word count. Never omit requirements, constraints, edge cases, exact paths or contract names, dependency ordering, or verification commands merely to shorten the plan. Remove repetition and boilerplate; retain every detail that reduces implementation ambiguity, risk, or rework.

**Allowed inline code:**

- Commands to run, with expected pass/fail outcome.
- Short interface, route, schema, or type snippets when exact names are required and no referenced artifact already defines them.
- Tiny examples under 20 lines that prevent ambiguity.
- **Core logic the executor cannot re-derive** — when a task's hard part is a specific algorithm, ordering, state transition, or non-obvious formula (not boilerplate, not a standard CRUD/handler the codebase already patterns), paste that core logic even if it exceeds 20 lines. The 20-line ceiling and the "no bodies" red flag are about *boilerplate the executor would rewrite anyway*; they do not apply to the decision-bearing core. Paste only that core, not the scaffolding around it, and say in one line why it's load-bearing (`# ordering matters: settle before refund or balance goes negative`).

Everything larger belongs in a referenced PRD/API/database/design artifact or in the implementation itself during execution.

**What a task contract IS (write this shape, not a source dump):** Outcome → Files (exact paths) → References (PRD/contract IDs) → Test-first (behaviors named, not bodied) → Implement (the types/functions/signatures to add + constraints) → Verify (command + expected result) → Commit. Naming `Login(ctx, input) (AuthResult, error)` and "returns `ErrInvalidCredentials` for unknown/inactive/wrong-password" is enough — the executor writes the body from the codebase and the referenced contract. A function body in the plan is the executor's job done twice: once speculatively by the planner, once for real during execution. (For `[MOBILE]` tasks, drop the Test-first slot entirely — see Mobile exception.)

**Before pasting any block, check the referenced artifacts first.** If the envelope, error code, schema, env var, or route shape is already defined in the linked API contract, database, or PRD artifact, cite it (`API Contract → Cookie Contract`) instead of copying it. The artifact is the single source of truth; a second copy in the plan only drifts.

### Red Flags — you are bloating the plan, stop and reference instead

- You are about to paste a function/method/component **body** that is boilerplate or a standard pattern the codebase already shows — i.e. the executor could write it from the signature alone. (Decision-bearing core logic is the exception above, not a red flag.)
- The block you are typing **already exists** in a referenced PRD/API/database artifact.
- A code fence is longer than ~20 lines, or is `go`/`ts`/`sql`/`yaml`/`json`/`dockerfile`/`dotenv`/`nginx` config you could name and locate instead.
- You are pasting full test bodies rather than naming the test functions and the behavior each one asserts. (Does not apply to `[MOBILE]` tasks, which have no test bodies to begin with.)
- You catch yourself thinking *"pasting it is more convenient / prevents ambiguity / the executor might read tasks out of order."* Convenience to the planner is cost paid three times (planner writes it, executor reads it, executor rewrites it). Reference the artifact and name the contract instead.

**All of these mean: replace the block with a reference + the exact names, and let execution write the code.**

## Entry Gate

This skill is not the requirements intake router.

Do not use `writing-plans` directly from a raw SRS for a feature, user workflow, UI, auth flow, permissions, onboarding, notifications, reporting, or other observable behavior. Route through **REQUIRED SUB-SKILL:** srs-intake or `brainstorming` first so the SRS becomes an approved design artifact.

Direct planning from an SRS/spec is allowed only when one of these is true:

- An approved brainstorm/design artifact already exists and is linked, or the requirement is captured as house SRS/Design specs in `docs/specs/` at `status: review`/`approved`.
- The user explicitly says the SRS/spec is approved and implementation-ready, and remaining gaps are minor enough to state as assumptions.
- The request is pure internal maintenance or pure contract maintenance with no product/design decision.

If a request includes both product behavior and an API/schema/env boundary, product/design intake comes first; API contract planning happens after that inside this skill.

**Constitution + REQ-ID gate (house methodology):** When the workspace uses `docs/specs/`, before decomposing tasks: (1) check the plan against `docs/specs/00-constitution.md` — no task may violate a `PRIN-NNN`; if the design needs to, stop and ask the user to update the constitution via a change request under `docs/specs/changes/<change-name>/` first. (2) Every product-facing task must trace to a `REQ-<DOMAIN>-NNN` from `docs/specs/srs/`. If a needed requirement has no REQ-ID yet, stop and ask the user to capture it in `docs/specs/srs/` before planning that task. Specs and change requests are written by people; this skill references them, it does not author or edit them.

**Brainstorm and source references:** If planning follows brainstorming or an approved design/spec/SRS that passed the Entry Gate:

- Read the design/spec/SRS before decomposing tasks.
- Link the approved brainstorm artifact from `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-brainstorm.md` when brainstorming produced one.
- Link the source house specs — `docs/specs/srs/…` and `docs/specs/design/…` — and the constitution `docs/specs/00-constitution.md` when the plan is driven by them.
- Treat the design/spec/SRS as plan inputs. Do not replace them with PRD/API contract artifacts or omit them from the plan header.

**Product requirements references:** If the plan is for a product/user-facing feature or changes user workflows, permissions, onboarding, notifications, reporting, integrations, or other observable behavior:

- **REQUIRED SUB-SKILL:** Use writing-prds during planning. In this workspace the house SRS tier (`docs/specs/srs/`) is the primary product-requirements home; produce a standalone PRD only when the user asks for one or no SRS exists.
- Save any standalone Product Requirements Document to `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-prd.md`.
- Treat that file as a reference artifact for `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md`.
- Link it from the implementation plan and make each product-facing task trace back to PRD or `REQ-ID` requirements.

**API contract references:** If the plan affects REST, OpenAPI, Swagger, GraphQL, gRPC, protobuf, webhooks, events, generated clients, SDKs, env/port/auth boundaries, or backend/frontend/mobile integration:

- **REQUIRED SUB-SKILL:** Use api-contract-management during planning.
- Save the contract analysis to `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-api-contract.md`.
- Treat that file as a reference artifact for `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md`.
- Link it from the implementation plan and make the plan tasks implement its compatibility, surface-update, and verification matrix requirements.

**Database schema references:** If the plan adds or changes database tables, columns, types, nullability, constraints (FK/unique/check), indexes, migrations, backfills, ORM schema, or data integrity:

- **REQUIRED SUB-SKILL:** Use database-schema-management during planning.
- Save the schema analysis to `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-database.md`.
- Treat that file as a reference artifact for `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md`.
- Link it from the implementation plan and make the plan tasks implement its migration compatibility, surface-update, and verification matrix requirements.

**Code documentation references:** If the plan depends on existing architecture, ownership, cross-layer relationships, domain flows, or unfamiliar code:

- **REQUIRED CONTEXT TOOL:** Use MCP CodeGraph before planning.
- Use `codegraph_status` first and `codegraph_files` when repo routing or product-code coverage is uncertain.
- Use `codegraph_explore` as the primary context call for architecture, domain flows, and related symbols. Use `codegraph_search` to find exact symbol names, `codegraph_node` only for trimmed or ambiguous bodies, and `codegraph_callers`, `codegraph_callees`, or `codegraph_impact` for dependency tracing or blast-radius analysis.
- If CodeGraph reports a stale-file banner, read only the named stale files directly before planning from their contents.
- Treat CodeGraph outputs as reference context for decomposition and risk analysis, not as verification evidence.
- Link CodeGraph-derived notes from the implementation plan when they materially shaped the task breakdown.

## Scope Check

If the spec covers multiple independent subsystems, it should have been broken into sub-project specs during brainstorming. If it wasn't, suggest breaking this into separate plans — one per subsystem. Each plan should produce working, testable software on its own. (`[MOBILE]`-only plans: "testable" means analyzable/reviewable per the Mobile exception, not test-covered.)

### Layer-Oriented Plan Grouping (Layered Mono-repo)

**Applies to Full-stack tier plans.** Micro and Single-layer plans skip this grouping (see Plan Tiers).

This codebase uses a layered mono-repo structure where layers are top-level directories (`backend/`, `frontend/`, `mobile/`, `infra/`). A Full-stack plan MUST group tasks into distinct phases/parts matching these architectural layers, ordered by dependency:

1. **Part 1: Infrastructure (`infra/`)** (DB migrations, compose config, ports setup)
2. **Part 2: Backend API (`backend/`)** (API logic, routing, API testing)
3. **Part 3: Frontend Web (`frontend/`)** (UI components, API integration)
4. **Part 4: Mobile (`mobile/`)** (Mobile UI, state management — no TDD/tests; verify by code analysis, see Mobile exception)

Each part should have its own dedicated verification checklist. Within one Part, size tasks per feature/screen/behavior as described in Task Granularity (see Size tasks at feature boundaries).

## File Structure

Before defining tasks, map out which files will be created or modified and what each one is responsible for. This is where decomposition decisions get locked in.

- Design units with clear boundaries and well-defined interfaces. Each file should have one clear responsibility.
- You reason best about code you can hold in context at once, and your edits are more reliable when files are focused. Prefer smaller, focused files over large ones that do too much.
- **Layered Mono-repo Structure:** In this project, layers are top-level directories (`backend/`, `frontend/`, `mobile/`, `infra/`). Files should be organized inside their respective top-level layer subrepos using the standard conventions and structures of each subrepo.
- In existing codebases, follow established patterns. If the codebase uses large files, don't unilaterally restructure - but if a file you're modifying has grown unwieldy, including a split in the plan is reasonable.

This structure informs the task decomposition. Each task should produce self-contained changes that make sense independently.

## Task Granularity

Default to fewer, larger tasks. Each task should be a coherent implementation slice — a single component, or a full feature vertical slice within one layer — with one owned file set and one focused verification path. A vertical slice is everything needed to prove one feature end-to-end within a layer, whatever the architectural roles inside it: backend CRUD resource → Controller → Service → Repository/Model → DTO; backend event/queue feature → producer → consumer/worker → queue config; frontend/mobile screen → state/store → components → API client. **Architectural role is never a task boundary by itself** — "wrote the Service" and "wrote the Controller that calls it" is one task, not two, as long as both belong to the same feature and layer. Size the task by coherence, not by a clock: a slice a model can generate coherently in one pass belongs in one task even if it would have taken a human 3 hours. One coherent slice stays one task; a second independent resource, event/queue feature, or screen is a second task (see the sizing triggers below). Keep TDD inside the task instead of expanding every test and implementation action into separate plan prose. (`[MOBILE]` tasks have no TDD cycle — keep the code-analysis verification step inside the task instead.)

Don't open a new task just because a new class or file exists. Open a new task only when it has an independent verify boundary or a checkpoint a reviewer needs to see on its own — see the sizing triggers below.

Every task must say:

- What behavior changes.
- Which files are created or modified.
- Which tests to write first, named by behavior. (`[MOBILE]`: omit — see Mobile exception.)
- Which implementation constraints matter.
- Which command proves RED/GREEN or final pass. (`[MOBILE]`: the command proves a clean lint/type/build + code-review pass, not RED/GREEN.)
- Which requirement or contract reference it satisfies.

### Size tasks at feature boundaries — split only at real boundaries

Write each task at the size of the whole feature/screen/behavior from the start — one task = one thing a subagent can build, test, and verify end-to-end (for `[MOBILE]`: build, analyze, and verify end-to-end). Don't draft one task per component (Service, then Controller, then DTO) and merge afterward; decide the boundary before you write the first task, using the triggers below.

A task always carries exactly one Layer Tag — never span layers. If two components would need different tags (`[BE]`+`[FE]`, `[FE]`+`[MOBILE]`, etc.), they are always separate tasks in separate Parts regardless of how small either one is. Cross-layer work ships and is reviewed on different schedules (backend merges before frontend/mobile can integrate against it), so folding it into one task hides a real dependency order, not just ceremony.

**A component belongs inside the feature task (not its own task) when any of these hold:**

- The new component is a thin dependency only the current task's core logic calls (no other task or external contract depends on it) — e.g. a small catalog/lookup service feeding straight into the service being built.
- Both write their core change to the same primary file — e.g. two controllers that both get registered in the same `*.module.ts` and share no other file.
- The new component's tests would already run inside the current task's verify command; it has no standalone verification a reviewer needs to see in isolation. (`[MOBILE]`: read this as "the component's code-analysis check would already run inside the current task's verify command.")
- **Feature vertical slice:** the components together form one coherent feature flow within a single layer, with no independent external contract per component and no natural checkpoint between them. One task spans all architectural roles (Controller/Service/Repository, producer/consumer, store/component) whenever they all exist only to deliver the same feature — never open a task for "write the Service" and a separate one for "write the Controller that calls it"; that split recreates a waterfall handoff inside a plan that's supposed to be sliced by feature, not by layer-of-abstraction.
  - Backend CRUD: Controller → Service → Repository/Model → DTO for one resource, or Create+Read+Update+Delete endpoints — don't split `Create post endpoint` and `Get post endpoint` into separate `[BE]` tasks just because they're separate routes; one `[BE]: Post CRUD API` task naming all operations as test-first behaviors keeps DTO fields, service signatures, and response shapes consistent.
  - Backend event/queue feature: queue/topic config → producer → consumer/worker → handler for one feature is one `[BE]`/`[INFRA]` task (split BE/INFRA only if they're genuinely different Parts) — e.g. one `[BE]: Email notification queue` task covering the SQS queue definition, the publish call, and the worker handler, instead of a "producer" task and a separate "worker" task that both exist only to serve the same event.
  - Frontend screen: one screen with its state/store, components, and API client is one `[FE]` task — don't split the list view, the form, and the store into three tasks when they share one screen and drift if named separately.
  - Frontend cross-cutting feature (not tied to a single screen): e.g. a websocket-driven live-update feature or a global toast/notification system reused across screens — connection setup, subscription/event handling, and the shared store update is one `[FE]` task; don't split "open the connection" and "handle incoming events" into two tasks that exist only to serve the same feature.
  - Mobile screen: same shape as a frontend screen — state/store, components, and API client for one screen is one `[MOBILE]` task, verified by code analysis, not tests.
  - Mobile platform/async feature: e.g. push notifications (token registration, notification handler, tap-to-navigate) or deep-link routing is one `[MOBILE]` task covering the full register→handle→respond loop, not split into a registration task, a handler task, and a navigation task.
  - **FE and Mobile are still different layers** — the same conceptual screen or feature built for both web and mobile is always two tasks, one `[FE]` and one `[MOBILE]` (see "never span layers" above), even though the internal merge logic is identical for each. `[FE]` keeps its normal test-first behaviors; `[MOBILE]` skips them per the Mobile exception.

**Give a component its own task when any of these hold:**

- It's the load-bearing/complex piece of the plan and deserves its own focused review checkpoint (e.g. upsert-with-ownership-transfer logic, webhook dedup+lock logic).
- It has its own independent external contract — its own `REQ-ID`, its own route surface, its own error catalog.
- The task stops being **one coherent slice**. Test it by the task title and the verify command, not by a file count: if the honest title needs "and" to join two independent nouns (two resources, two screens, two unrelated flows — `Post CRUD **and** Comment CRUD`), or if proving the task needs two unrelated verify commands, it's two tasks. One slice = one resource/screen provable by one verify path; a second independent noun is a second task. This is the real ceiling — a slice that no longer reads as one thing has already outgrown a single subagent's context and a single review pass, whatever the file count.
- Another task in a different Part genuinely depends on this one finishing first (see Part/Phase dependency ordering below) — don't fold two components into one task just to hit a task-count target if doing so hides a real sequencing dependency another Part needs to build against.

A feature task contract holds multiple sub-components under ONE shared Outcome/Files/References/Verify/Commit — give each sub-component (or each CRUD operation) its own Test-first/Implement bullets (`[MOBILE]`: Implement bullets only, no Test-first), don't repeat the full 7-slot template per class.

**Why this matters for execution:** under subagent-driven-development, each task is one subagent spawn plus one two-stage review round-trip, so ten single-class tasks means ten spawns and ten re-reads of shared files. Sizing tasks by one-coherent-slice keeps a feature task inside one subagent's context budget while giving it room to self-correct (verify, fix, re-run) *inside* the task instead of bouncing every small mistake back to review. A typical Full-stack feature should land as roughly 3-6 tasks total (e.g. 1 Infra + 1-2 BE + 1-2 FE/Mobile slices) — but never by spanning layers or hiding a cross-Part dependency in one task.

### Part/Phase dependency ordering

Full-stack plans already order Parts by layer dependency (Infra → Backend → Frontend → Mobile, see Layer-Oriented Plan Grouping). Within that ordering, a task that a later Part's task depends on (e.g. the exact response DTO shape a frontend task will call) must finish — and state its exact contract in Outcome/Implement — before the dependent task starts. Name that dependency explicitly in the depending task's References (e.g. `Depends on: Task 2 [BE] response shape`) rather than leaving it implicit in Part ordering alone; a reviewer or subagent picking up the frontend task should not have to infer it.

## Plan Document Header

**Full-stack tier** uses the full header below. **Micro and Single-layer tiers** use a trimmed header — keep `Goal`, keep only the `References` lines that actually apply, drop the rest. Never list a reference line for an artifact that doesn't exist; an empty `References:` block is noise.

```markdown
---
status: active   # active | superseded — set the superseded plan to `superseded` when a newer dated plan replaces it
---

# [Feature Name] Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking; executors must update completed task checkboxes to `- [x]` in this plan file after that task's verification and required reviews pass.

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

**Plan Detail:** Compact; source code and long contract bodies live in referenced artifacts or implementation files, not in this plan.

**References:**

- Constitution: `docs/specs/00-constitution.md` (cite the `PRIN-NNN` the plan must respect; required when the workspace uses the house methodology)
- Brainstorm Artifact: `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-brainstorm.md` (required when brainstorming or an approved design preceded the plan; omit only when the Entry Gate allows direct planning from approved requirements)
- Source SRS / Design: `docs/specs/srs/[file].md`, `docs/specs/design/[file].md` (required when the plan is driven by house specs; list the `REQ-ID`s the plan implements)
- PRD: `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-prd.md` (required only when a standalone PRD was produced instead of, or in addition to, the SRS tier)
- API Contract: `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-api-contract.md` (required when this plan changes API, schema, generated client, env/port/auth, or producer-consumer boundaries)
- Database Schema: `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-database.md` (required when this plan changes database tables, columns, types, constraints, indexes, or migrations)
- Code Graph: CodeGraph query summary or index path (required when this plan relies on graph-based architecture or dependency context; otherwise omit)

---
```

## Task Structure

In **Full-stack** plans, every task title **MUST** be prefixed with a Layer tag: `### Task N [Layer]: [Component Name]` — this is how readers tell which subrepo a task touches when several are in play. In **Single-layer** plans the tag is optional (every task shares one layer); use a plain `### Task N: [Component Name]` if you prefer. **Micro** plans need no tag.

The full task template (see `references/task-structure-examples.md`) shows every slot. Smaller tiers keep the same slots (Outcome → Files → Test first → Implement → Verify → Commit) but drop ones that don't apply — e.g. a Micro task with no contract omits the `References` line rather than writing `References: none`.

**Mobile: no TDD, code-analyze only.** Every `[MOBILE]` task drops the `Test-first` slot entirely — do not name test behaviors, do not ask the executor to write widget/integration/unit tests, and do not reference a test skill. The task shape for `[MOBILE]` is: Outcome → Files → References → Implement (types/functions/signatures + constraints) → Verify → Commit, where Verify is a code-analysis pass (lint, static analysis/type check, build, and a code-review read against the referenced contract) rather than a RED/GREEN test run. If the user explicitly asks for mobile tests on a specific plan, follow that explicit request instead of this default.

**Allowed Layer Tags:**

- `[INFRA]` - Infrastructure setup, Docker compose, ports.
- `[BE]` - Backend APIs, routing, controllers, models, and backend unit/integration tests.
- `[FE]` - Frontend UI components, state, styling, client-side APIs, and frontend tests.
- `[MOBILE]` - Mobile screens, state management, mobile components. No tests/TDD — verified by code analysis (see "Mobile: no TDD, code-analyze only" above).
- `[QC]` - Dedicated Quality Control/testing tasks (e.g., E2E integration, smoke tests, performance testing).

Full worked examples (single-task template and the merged-task shape) live in `references/task-structure-examples.md` — load it when writing the actual task blocks.

## No Placeholders

Every task must contain the actual content an engineer needs. These are **plan failures** — never write them:

- "TBD", "TODO", "implement later", "fill in details"
- "Add appropriate error handling" / "add validation" / "handle edge cases"
- "Write tests for the above" without naming the behaviors to cover. (Does not apply to `[MOBILE]`, which never writes tests — see Mobile exception.)
- "Similar to Task N" when it hides a file path, behavior, command, or contract requirement.
- Steps that only say what to do without enough file ownership, behavior, or verification detail to execute.
- References to types, functions, methods, routes, or env vars not defined in the plan, referenced artifacts, or existing code.

## Remember

- Pick the tier first; write only the structure that tier needs
- Exact file paths always
- Compact task contracts over pasted source code
- Exact commands with expected output
- DRY, YAGNI, TDD (except `[MOBILE]`, which skips TDD and tests — code-analyze instead), frequent commits

## Self-Review

After writing the complete plan, look at the spec with fresh eyes and check the plan against it. This is a checklist you run yourself — not a subagent dispatch.

**1. PRD/spec/SRS coverage:** Skim each PRD requirement, design/spec section, and source SRS requirement. Can you point to a task that implements it? List any gaps.

**2. Placeholder scan:** Search your plan for red flags — any of the patterns from the "No Placeholders" section above. Fix them.

**3. Type consistency:** Do the types, method signatures, and property names you used in later tasks match what you defined in earlier tasks? A function called `clearLayers()` in Task 3 but `clearFullLayers()` in Task 7 is a bug.

**4. Completeness and optimization scan:** Do not count words or trim toward an arbitrary length. Confirm every task is detailed enough to execute without guessing: required behavior, edge cases, exact files and contract names, dependency order, implementation constraints, and verification commands must remain explicit. Then remove only repetition, irrelevant commentary, unnecessary ceremony, and source/config bodies the executor can reliably derive from concrete referenced artifacts or established code patterns. If the plan is long because the work is complex, improve headings, task boundaries, and references instead of deleting useful detail. Parts, layer tags, or empty reference lines on a Micro/Single-layer plan are still bloat unless a real boundary requires them.

**5. Reference resolvability:** Compactness only saves tokens if each externalized reference actually resolves. For every `References:` line, open the cited artifact and confirm the specific thing the task points to (the named route, error code, schema field, env var, contract section) is really there and concrete enough to implement from. If the artifact is missing, vague, or still a TODO, the detail is not externalized — it is lost. Either inline the exact names/signature the executor needs, or stop and get the artifact filled in first. A dangling reference fails the executor at the worst time, mid-task.

**6. Mobile TDD scan:** For every `[MOBILE]` task, confirm there is no `Test-first` slot and no instruction to write tests. If one slipped in, remove it and convert the Verify step to a code-analysis check (lint/type/build + review against the contract).

If you find issues, fix them inline. No need to re-review — just fix and move on. If you find a spec requirement with no task, add the task.

## Execution Handoff

After saving the plan, offer execution choice. **For a Micro plan**, skip the menu — just say it's saved and offer to execute it inline now (a one-file fix doesn't need subagent-per-task ceremony). For Single-layer and Full-stack plans, offer the three options:

**"Plan complete and saved to `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md`. Three execution options:**

**1. Subagent-Driven (recommended when supported)** - I dispatch a fresh subagent per task, review between tasks, fast iteration. Use this when multi-agent support is available and the task sequence benefits from review and course correction. This is the default recommendation for most plans.

**2. Inline Execution (fallback)** - Execute tasks in this session using executing-plans, batch execution with checkpoints. Use this when multi-agent support is unavailable.

**3. Parallel Agents (only for independent domains)** - Dispatch multiple agents concurrently using dispatching-parallel-agents. Use this only when tasks have disjoint write scopes, no shared state, and no sequential dependency.

**Which approach?"**

**If Subagent-Driven chosen:**

- **REQUIRED SUB-SKILL:** Use subagent-driven-development
- Fresh subagent per task + two-stage review
- Controller passes each subagent the full task text, owned files, constraints, PRD/API contract references, relevant CodeGraph excerpts, and required verification. Do not make subagents load the whole plan, broad graph dumps, or the conversation.

**If Inline Execution chosen:**

- **REQUIRED SUB-SKILL:** Use executing-plans
- Batch execution with checkpoints for review

**If Parallel Agents chosen:**

- **REQUIRED SUB-SKILL:** Use dispatching-parallel-agents
- Split only independent domains with disjoint write scopes. If tasks share files, state, migrations, generated artifacts, or sequencing, use subagent-driven-development or executing-plans instead.
- Integrate returned changes, run the full verification matrix, then proceed through verification-before-completion and requesting-code-review.
