# Review Gate Workflow

Use this workflow after implementation, before merge, or when subagents return
changes that need independent review.

## Flow

1. `quality-reviewer`
   - Review correctness, scope, tests, maintainability, and missing verification.

2. `api-contract-reviewer`
   - Required for API, schema, SDK, generated client, env, auth boundary, or
     backend/frontend/mobile integration changes.

3. `security-reviewer`
   - Required for auth, authorization, public endpoints, user input, file paths,
     network calls, secrets, or permission checks.

4. `tdd-implementer`
   - Applies accepted review feedback in a bounded write scope.

5. `release-finisher`
   - Summarizes verified state and handoff options.

## Auto Handoff Rules

- Start each reviewer in a separate agent context.
- Run `quality-reviewer` for every implemented change.
- Run `api-contract-reviewer` and `security-reviewer` only when their trigger
  conditions apply.
- If any reviewer returns blocking findings, hand them to `tdd-implementer` with
  an exact write scope and focused verification command.
- After accepted fixes, rerun `quality-reviewer` plus any specialist reviewer
  that raised findings before `release-finisher`.
- `release-finisher` runs only after required checks and review gates have fresh
  evidence.

## Output Standard

Findings lead. Summaries are secondary. Every finding must include a concrete
file reference, behavioral risk, and required fix or test. Security findings
must provide those fields inside the required JSON schema.
