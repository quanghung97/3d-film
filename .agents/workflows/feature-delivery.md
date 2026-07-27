# Feature Delivery Workflow

Use this workflow for product features, user-visible behavior, UI/workflow
changes, onboarding, permissions, reporting, or other work that needs design
before implementation.

## Flow

1. `requirements-analyst`
   - Clarify business goal, scope, acceptance criteria, edge cases.
   - Use `srs-intake`, `brainstorming`, and `writing-prds` when relevant.

2. `codebase-explorer`
   - Use only when ownership, dependencies, or affected areas are unclear.
   - Return evidence, not broad summaries.

3. `solution-planner`
   - Convert approved requirements and any required explorer evidence into an
     implementation plan.
   - Define tasks, write scopes, verification matrix, and contract artifacts.

4. `tdd-implementer`
   - Execute one bounded task at a time.
   - Use parallel workers only when write scopes are disjoint.

5. `api-contract-reviewer` or `security-reviewer`
   - Run when the diff touches their risk area.

6. `quality-reviewer`
   - Review implementation against plan, tests, and scope.

7. `release-finisher`
   - Prepare PR, merge, or handoff after required checks pass.

8. `documenting-feature-flow`
   - After verification passes and the change has meaningful behavior, capture
     how the feature runs (mermaid flow into `docs/architecture/`).
   - Update an existing doc when one already references a changed file (via its
     `related:` frontmatter or an entry-point path); otherwise create a new one.
   - On Claude Code, `/document-flow <feature>` runs this. Skip for trivial,
     no-behavior-change edits.

## Auto Handoff Rules

- Start each named step in a separate agent context.
- `requirements-analyst` hands off to `codebase-explorer` only when codebase
  ownership or existing behavior is unclear; otherwise hand off directly to
  `solution-planner`.
- `requirements-analyst` must stop on `NEEDS_CLARIFICATION` or `BLOCKED`.
- `codebase-explorer` hands evidence back to `solution-planner`.
- `solution-planner` hands bounded tasks, write scopes, and verification
  commands to `tdd-implementer`.
- `tdd-implementer` hands the diff and verification evidence to the applicable
  specialist reviewers. Continue to `quality-reviewer` only after required
  specialist reviewers return `workflow_status: NO_FINDINGS`.
- `quality-reviewer` hands accepted feedback back to `tdd-implementer`; if no
  blocking findings remain, hand off to `release-finisher`.
- After `release-finisher` returns `READY_FOR_PR`/`READY_FOR_HANDOFF`, run
  `documenting-feature-flow` when the change has a meaningful behavior change;
  skip it for trivial or no-behavior-change edits.

## Parallelism Rules

- Parallelize only independent tasks with disjoint write scopes.
- Do not parallelize shared schemas, migrations, generated clients, or fixtures.
- Final integration requires a fresh verification matrix.
