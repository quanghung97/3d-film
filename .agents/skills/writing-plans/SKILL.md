---
name: writing-plans
description: Use for implementation work with meaningful dependencies, multiple affected subsystems, or a requested written plan; skip straightforward local edits.
---

# Write an Executable Plan

Plan from the user request and relevant existing requirements. Resolve material ambiguity; do not require a separate brainstorm or PRD when behavior is already specified.

## Scale the plan

- Local, clear change: a short sequence in conversation, or execute directly when the sequence is obvious.
- Several dependent changes in one subsystem: goal, affected files, ordered tasks, focused verification.
- Cross-subsystem or high-risk change: also record producer/consumer contracts, data migration and rollout constraints, dependencies, and checks for each affected boundary.

Read nearest subrepo instructions and relevant local skills once. Reuse known context. Use root CodeGraph for unresolved relationships, then confirm decision-critical source. Do not map unrelated modules.

## Task contract

For each meaningful task include:
- Outcome/acceptance behavior and owning files (mark paths tentative if not confirmed).
- Dependencies and the necessary implementation decisions.
- Verification command(s) from the owning repo and what they prove.

Group by real dependency and review boundaries. Do not split one coherent change into a task per function, test assertion, or TDD step. Do not paste full implementations into plans or restate linked specs.

Use api-contract-management when changing a consumed interface, and database-schema-management when changing persistence structure or integrity. Keep a short analysis inline; a separate reference is useful for substantial compatibility/migration decisions or independently maintained contracts. Use writing-prds only for a requested standalone PRD or when it is actually the requirements deliverable.

For meaningful testable behavior, plan a failing regression/acceptance test before implementation. For refactoring, use existing behavior tests. Follow the owning repo's test policy, including mobile testing rules; do not invent test requirements for unrelated layers. Tests should assert behavior, not mirror implementation.

## Durable artifacts and execution

Save a plan when requested or needed for later execution at `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md`, with `status: active`. Reference existing SRS/design IDs without inventing them. When replacing an old plan, mark it superseded only if actually replaced. Otherwise an in-conversation plan is sufficient.

Execute when requested; do not stop to offer execution modes. Use the existing workspace unless isolation is needed. Subagents are optional and must be allowed by the session. Review at coherent checkpoints, not after each mechanical step. Do not commit, publish, or merge just because a plan exists.
