---
name: srs-intake
description: Use when a request references SRS files, requirements docs, PRDs, specs, issues, acceptance criteria, or asks to plan or implement from requirements artifacts
---

# SRS Intake

## Overview

Requirements artifacts are intake inputs, not implementation plans. An SRS can describe desired behavior, but the harness must still classify scope, resolve design ambiguity, and choose the right downstream skills before planning or coding.

**House methodology:** Specs live in `docs/specs/` across four tiers (Constitution → SRS → Design → Planning); the structure is documented in `docs/README.md`. Tiers 0–2 and the `changes/<change-name>/` delta workflow are written and maintained by people — this skill treats them as input and references them, and does not author or edit them. If an `approved` spec needs changing or a required `REQ-ID`/`PRIN-NNN` is missing, stop and ask the user to write/update it before planning.

## When To Use

Use this skill when the user references:

- `docs/specs/srs/`, the constitution, SRS, requirements, acceptance criteria, use cases, user stories, issues, or tickets
- "plan from this spec", "implement this SRS", "build from requirements", or similar wording
- A PRD/spec that may be approved but still needs routing through product, API, or code-context gates

Do not use for a simple code question that does not ask for planning, implementation, or requirements interpretation.

## Routing Rules

```mermaid
flowchart TD
    req["Requirements artifact"] --> context["Map repo/context first<br/>working-in-multi-subrepo or understand* when needed"]
    context --> classify{Classify request}
    classify -->|Feature, creative work,<br/>or behavior change| brainstorm["brainstorming"]
    brainstorm --> design["Approved brainstorm artifact"]
    design --> plan["writing-plans"]
    classify -->|Author/edit/change a constitution,<br/>SRS, or design spec| humanSpec["People author/update docs/specs/ and changes/<br/>(not a skill)"]
    humanSpec --> plan
    classify -->|Pure API/schema/env<br/>contract maintenance| contractPlan["writing-plans + api-contract-management"]
    classify -->|Pure DB schema/index/<br/>constraint/migration maintenance| dbPlan["writing-plans + database-schema-management"]
    classify -->|Bug or observed failure| debug["systematic-debugging"]
    classify -->|Docs-only explanation| docs["Answer or update docs only"]
    plan --> exec["using-git-worktrees before execution"]
    contractPlan --> exec
    dbPlan --> exec
```

## Implementation-Ready Gate

Do not route a raw SRS directly to `writing-plans` for a feature, user workflow, UI, auth flow, permissions, onboarding, notifications, reporting, or other observable behavior.

Before `writing-plans`, one of these must be true:

- An approved brainstorm/design artifact exists at `docs/specs/planning/[feature]/YYYY-MM-DD-brainstorm.md`, or the requirement is captured as a house SRS/Design spec under `docs/specs/srs/` or `docs/specs/design/` at `status: review`/`approved`.
- The user explicitly says the SRS/spec is approved and implementation-ready, and remaining gaps are minor enough to state as assumptions.
- The request is pure internal maintenance or pure contract maintenance with no product/design decision.

When the SRS/spec is already `approved` and the request is to change it, the change request under `docs/specs/changes/<change-name>/` is authored by the user (not by this skill). Reference that change request as input and plan its implementation; if it does not exist yet, ask the user to write it before planning.

If the requirement changes REST, OpenAPI, GraphQL, gRPC, webhooks, events, generated clients, env vars, ports, auth headers, or deployment boundaries, `writing-plans` must use **REQUIRED SUB-SKILL:** api-contract-management.

If the requirement changes database tables, columns, types, constraints, indexes, or migrations, `writing-plans` must use **REQUIRED SUB-SKILL:** database-schema-management.

If the requirement is product-facing, `writing-plans` must use **REQUIRED SUB-SKILL:** writing-prds.

## Common Mistakes

- Treating a raw SRS as approval to skip `brainstorming`.
- Routing an API-backed feature straight to contract planning even though it changes product behavior.
- Asking implementation questions before mapping the owning subrepo and nearest instructions.
- Using PRD/API contract artifacts as replacements for the original SRS instead of references linked from the plan.
- Editing an `approved` spec in `docs/specs/` from a skill instead of asking the user to author the change request under `docs/specs/changes/<change-name>/`.
- Generating a constitution, SRS, or design spec from a skill instead of treating it as user-written input; if a needed `REQ-ID`/`PRIN-NNN` is missing, ask the user to capture it (frontmatter, REQ-ID, GIVEN/WHEN/THEN).
