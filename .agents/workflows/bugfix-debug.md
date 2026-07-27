# Bugfix Debug Workflow

Use this workflow for bugs, failed tests, regressions, flaky behavior, or
unexpected runtime behavior.

## Flow

1. `codebase-explorer`
   - Find the smallest owning area when the failure location is unclear.

2. `tdd-implementer`
   - Reproduce the bug with a focused failing test or diagnostic command.
   - Fix the root cause with the smallest change.

3. `api-contract-reviewer`
   - Run if the fix changes producer-consumer behavior.

4. `security-reviewer`
   - Run if the fix touches auth, permissions, input handling, URLs, files, or secrets.

5. `quality-reviewer`
   - Review regression coverage and scope control.

6. `release-finisher`
   - Prepare handoff only after fresh verification.

## Auto Handoff Rules

- Start each named step in a separate agent context.
- Skip `codebase-explorer` only when the failing area is already known.
- `codebase-explorer` hands the smallest owning area and evidence to
  `tdd-implementer`.
- `tdd-implementer` hands the reproducer, fix, changed files, and verification
  output to applicable specialist reviewers.
- Specialist reviewers hand confirmed findings back to `tdd-implementer`; if no
  blocking findings remain, hand off to `quality-reviewer`.
- `quality-reviewer` hands remaining verification gaps to `tdd-implementer`; if
  clean, hand off to `release-finisher`.

## Parallelism Rules

Multiple failures may run in parallel only when root causes and write scopes are
independent. If one fix may affect the others, debug locally or sequentially.
