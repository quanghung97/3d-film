---
name: subagent-driven-development
description: Use when executing an existing implementation plan with mostly independent tasks and subagent support is available
---

# Subagent-Driven Development

Execute an implementation plan by using one fresh subagent per task, followed by two independent reviews: spec compliance first, then code quality.

## Use When

Use this skill only when:

- There is an existing implementation plan.
- Tasks are mostly independent.
- The current platform supports subagents.
- Worktree isolation has already been verified.

If subagents are unavailable, use `executing-plans`.

If tasks are tightly coupled, execute manually or split the plan first.

## Core Principle

Fresh subagent per task + spec review before quality review = focused implementation with low context pollution and strong quality gates.

The controller coordinates. Subagents implement and review. The human should not be asked for progress confirmation between tasks.

## Required Preflight

Before dispatching the first implementer subagent:

1. Read the plan once.
2. Extract all tasks with their full task text.
3. Confirm `using-git-worktrees` has already run for this work.
4. Create or update the platform task list.
5. Identify touched subrepos, owned files, constraints, and verification commands for each task.

Never start implementation on `main` or `master` without explicit user consent.

If `using-git-worktrees` has not run yet, run it first. For multi-subrepo work, include the multi-subrepo verification matrix.

## Context Rules

The controller must curate context for each subagent.

Subagents must not inherit the full conversation, broad repository dumps, or the entire plan unless the task explicitly requires it.

Give each subagent only:

- Full task text.
- Owned files.
- Relevant constraints.
- Relevant PRD/API contract excerpts.
- Relevant CodeGraph or repo excerpts.
- Required verification commands.
- Relevant local instructions and skills.

Do not give each subagent:

- Whole conversation history.
- Broad repo dumps.
- The entire plan file by default.
- Unrelated design discussion.
- Old alternatives that were rejected.

## Subrepo Skill Gate

For any implementer or reviewer subagent whose scope touches a subrepo such as `backend/`, `frontend/`, `mobile/`, `infra/`, `docs/`, or another nested repo, the controller prompt must require the subagent to:

1. Read the nearest `AGENTS.md`.
2. Inspect that subrepo's `.agents/skills`.
3. Load relevant local skills before planning, editing, or reviewing.
4. Report which local instructions and skills were used.

If no local skill applies, the subagent must explicitly say so.

Do not accept `DONE`, spec approval, or quality approval from a subrepo subagent if the report omits local instruction and local skill evidence.

## Per-Task Workflow

For each task, run this sequence:

1. Dispatch one fresh implementer subagent.
2. The implementer may ask for missing context before or during work.
3. The implementer implements, runs required verification, self-reviews, and reports status.
4. Dispatch one fresh spec compliance reviewer subagent.
5. If spec review fails, send the issues back to the implementer.
6. The implementer fixes the spec gaps.
7. The spec reviewer re-reviews.
8. Only after spec compliance passes, dispatch one fresh code quality reviewer subagent.
9. If quality review fails, send the issues back to the implementer.
10. The implementer fixes the quality issues.
11. The quality reviewer re-reviews.
12. After implementation, verification, spec review, and quality review all pass, mark only that task's completed checkboxes in the plan file.
13. Continue to the next task without asking the human for progress confirmation.

After all tasks:

1. Dispatch a final code review subagent for the entire implementation.
2. Resolve any final review issues with targeted fix subagents.
3. Run `finishing-a-development-branch`.

Mandatory order:

```text
implementation -> spec review -> quality review -> mark task complete
```

Never start code quality review before spec compliance passes.

## Implementer Status Handling

The implementer must report exactly one status.

### DONE

The task is complete, required verification passed, and the implementer self-reviewed the work.

Proceed to spec compliance review.

### DONE_WITH_CONCERNS

The task is complete, but the implementer has concerns.

Read the concerns before review.

- Correctness or scope concerns must be addressed before spec review.
- Minor observations may be noted and reviewed normally.

### NEEDS_CONTEXT

The implementer needs missing information.

Provide the missing context and re-dispatch.

### BLOCKED

The implementer cannot complete the task.

Do not retry unchanged. Choose one:

- Provide missing context.
- Use a more capable model.
- Split the task into smaller tasks.
- Escalate to the human if the plan is wrong or ambiguity cannot be resolved.

Never ignore an escalation. If a subagent is stuck, something must change.

## Spec Compliance Review

Spec compliance review must happen before code quality review.

The spec reviewer checks:

- Required behavior is implemented.
- No required scope is missing.
- No unrequested behavior was added.
- Public APIs and contracts match the plan.
- Edge cases from the plan are covered.
- Required tests or verification commands were run.
- The task did not modify unrelated scope.

Spec review result must be one of:

```text
SPEC_APPROVED
SPEC_CHANGES_REQUESTED
BLOCKED
```

If result is `SPEC_CHANGES_REQUESTED`, the implementer fixes the issues and the spec reviewer re-reviews.

Do not accept "close enough" on spec compliance.

## Code Quality Review

Code quality review starts only after spec compliance is approved.

The code quality reviewer checks:

- Simplicity.
- Maintainability.
- Architecture fit.
- Naming.
- Error handling.
- Test quality.
- No unnecessary complexity.
- No duplicated logic.
- No hidden coupling.
- No avoidable performance or lifecycle issues.

Quality review result must be one of:

```text
QUALITY_APPROVED
QUALITY_CHANGES_REQUESTED
BLOCKED
```

If result is `QUALITY_CHANGES_REQUESTED`, the implementer fixes the issues and the quality reviewer re-reviews.

The implementer's self-review does not replace independent review.

## Human Interaction

Do not ask the human:

- "Should I continue?"
- "Do you want me to do the next task?"
- "Should I proceed with the plan?"

The user asked for plan execution, so execute the plan.

Ask the human only when:

- A blocker cannot be resolved from repo, plan, docs, or available context.
- The plan is contradictory.
- A product decision is required.
- Continuing could cause destructive changes.
- Required credentials, permissions, or external access are missing.

## Plan File Tracking

After a task passes implementation, required verification, spec review, and quality review:

- Change only that task's completed checkboxes from `- [ ]` to `- [x]`.
- Do not check off future tasks.
- Do not check off skipped steps.
- Do not check off work with unresolved review issues.
- Do not rewrite unrelated plan content.

Marking a task complete is a final step, not a progress note.

## Parallelism Policy

Default to sequential implementation.

Do not dispatch multiple implementation subagents in parallel unless all of the following are true:

- Tasks touch disjoint files or isolated worktrees.
- The platform/worktree setup guarantees no conflicts.
- The plan explicitly allows parallel execution or the controller can prove it is safe.
- Review and merge order are still controlled by the controller.

When uncertain, execute sequentially.

## Controller Responsibilities

The controller must:

- Read the plan once.
- Extract tasks and relevant context.
- Maintain the platform task list.
- Dispatch fresh subagents.
- Enforce the subrepo skill gate.
- Answer subagent context questions.
- Route review issues back to implementers.
- Ensure verification commands are run.
- Update plan checkboxes only after all gates pass.
- Keep the human out of routine progress loops.
- Escalate real blockers.

The controller should avoid manual implementation.

Controller may perform only coordination-safe edits, such as:

- Plan checkbox updates.
- Small documentation status updates.
- Conflict-safe housekeeping.
- Reverting accidental unrelated changes when clearly safe.

For code fixes, prefer a targeted fix subagent.

## Model Policy

### Claude Code

Use `sonnet` by default for every role:

- Implementer.
- Spec reviewer.
- Code quality reviewer.
- Final reviewer.

Do not tier down to a cheaper model or up to a more capable one unless the user explicitly requests it for that dispatch.

### Codex / Other Platforms

Use the least powerful model that can reliably complete the role.

Suggested policy:

- Mechanical implementation with complete spec: fast/cheap model.
- Integration, debugging, or pattern matching across components: standard model.
- Architecture, design judgment, difficult review, or final review: strongest available model.

## Red Flags

Never:

- Start implementation on `main` or `master` without explicit user consent.
- Skip spec review.
- Skip code quality review.
- Start quality review before spec compliance is approved.
- Accept "close enough" when a reviewer found issues.
- Move to the next task with open review issues.
- Mark plan checkboxes before implementation, verification, and both reviews pass.
- Let implementer self-review replace independent review.
- Dispatch subrepo work without the subrepo skill gate.
- Accept `DONE` or reviewer approval without required local instruction evidence.
- Make subagents read broad context instead of curated task context.
- Give subagents the whole conversation by default.
- Continue after `BLOCKED` without changing context, model, or task shape.
- Ignore subagent questions.
- Force the same failed attempt repeatedly.
- Make destructive changes without explicit user confirmation.

## Prompt Requirements

Every implementer prompt must include:

- Task name and full task text.
- Owned files.
- Explicit out-of-scope items.
- Relevant constraints.
- Required local instructions and skills.
- Verification commands.
- Expected status format.
- Requirement to self-review before reporting `DONE`.

Every spec reviewer prompt must include:

- Original task text.
- Relevant spec or contract excerpts.
- Implemented diff or commit range.
- Verification evidence.
- Requirement to check under-building and over-building.
- Required result format.

Every code quality reviewer prompt must include:

- Original task text for context.
- Implemented diff or commit range.
- Spec review approval evidence.
- Architecture and style constraints.
- Required result format.

## Required Report Formats

### Implementer Report

```text
STATUS: DONE | DONE_WITH_CONCERNS | NEEDS_CONTEXT | BLOCKED

LOCAL_INSTRUCTIONS_USED:
- <nearest AGENTS.md or "none">
- <local skills used or "none">

CHANGES:
- <short list>

VERIFICATION:
- <command>: <pass/fail/not run + reason>

SELF_REVIEW:
- <what was checked>
- <issues found and fixed>

CONCERNS:
- <none or list>
```

### Spec Reviewer Report

```text
STATUS: SPEC_APPROVED | SPEC_CHANGES_REQUESTED | BLOCKED

LOCAL_INSTRUCTIONS_USED:
- <nearest AGENTS.md or "none">
- <local skills used or "none">

SPEC_FINDINGS:
- <approved items or requested changes>

MISSING_SCOPE:
- <none or list>

EXTRA_SCOPE:
- <none or list>

VERIFICATION_REVIEW:
- <adequate / inadequate + reason>
```

### Code Quality Reviewer Report

```text
STATUS: QUALITY_APPROVED | QUALITY_CHANGES_REQUESTED | BLOCKED

LOCAL_INSTRUCTIONS_USED:
- <nearest AGENTS.md or "none">
- <local skills used or "none">

QUALITY_FINDINGS:
- <approved items or requested changes>

ARCHITECTURE_REVIEW:
- <fit / issues>

TEST_REVIEW:
- <adequate / inadequate + reason>

RISK:
- <none / low / medium / high + reason>
```

## Required References

Use these prompt templates when available:

- `references/implementer-prompt.md`
- `references/spec-reviewer-prompt.md`
- `references/code-quality-reviewer-prompt.md`

Required workflow skills:

- `using-git-worktrees`
- `writing-plans`
- `requesting-code-review`
- `finishing-a-development-branch`

Subagents should also use:

- `test-driven-development`
- Relevant local subrepo skills from `.agents/skills`

## Fallback

If subagents are unavailable, switch to `executing-plans`.

If tasks are too tightly coupled for safe delegation, split the plan or execute manually with the same review order:

```text
implementation -> spec review -> quality review -> mark task complete
```
