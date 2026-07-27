---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

# Subagent-Driven Development

Execute plan by dispatching fresh subagent per task, with two-stage review after each: spec compliance review first, then code quality review.

**Why subagents:** You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

**Core principle:** Fresh subagent per task + two-stage review (spec then quality) = high quality, fast iteration

**Platform support:** Use this skill only when the current platform can dispatch subagents. Claude Code supports this with the `Task` tool. Codex supports this with `spawn_agent`, `wait_agent`, and `close_agent` when multi-agent support is enabled. If subagents are unavailable, use executing-plans instead.

**Context strategy:** The controller reads the plan once, extracts each task, then gives each subagent only the full task text, owned files, constraints, PRD/API contract references, relevant CodeGraph excerpts, local subrepo instruction/skill requirements, and verification commands. Do not make subagents read the whole plan, broad repository dumps, or inherit the full conversation.

**Subrepo Skill Gate:** For every implementer or reviewer subagent whose scope touches a subrepo (`backend/`, `frontend/`, `mobile/`, `infra/`, `docs/`, or another nested repo), the controller prompt MUST require the subagent to read the nearest `AGENTS.md`, inspect that subrepo's `.agents/skills`, load relevant local skills before planning/editing/reviewing, and report which local instructions and skills were used. If no local skill applies, the report must say so. Do not accept DONE/approval reports that omit this evidence.

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the plan without stopping. The only reasons to stop are: BLOCKED status you cannot resolve, ambiguity that genuinely prevents progress, or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to execute the plan, so execute it.

**Execution preflight:** Before dispatching the first implementation subagent, confirm `using-git-worktrees` has already run for this work. If not, use **REQUIRED SUB-SKILL:** using-git-worktrees, including the multi-subrepo verification matrix when applicable.

## When to Use

```mermaid
flowchart TD
    plan{Have implementation plan?}
    independent{Tasks mostly independent?}
    support{Claude Task or<br/>Codex spawn_agent available?}
    subagent[subagent-driven-development]
    executing[executing-plans]
    manual[Manual execution or brainstorm first]

    plan -->|yes| independent
    plan -->|no| manual
    independent -->|yes| support
    independent -->|no - tightly coupled| manual
    support -->|yes| subagent
    support -->|no| executing
```

**vs. Executing Plans (parallel session):**

- Same session (no context switch)
- Fresh subagent per task (no context pollution)
- Two-stage review after each task: spec compliance first, then code quality
- Faster iteration (no human-in-loop between tasks)

## The Process

```mermaid
flowchart TD
    read[Read plan, extract all tasks with full text, note context, create platform task list]
    more{More tasks remain?}
    finalReview[Dispatch final code reviewer subagent for entire implementation]
    finish[Use finishing-a-development-branch]:::success

    subgraph perTask[Per Task]
        implementer["Dispatch implementer subagent<br/>(references/implementer-prompt.md)<br/>with subrepo skill gate"]
        asks{Implementer subagent asks questions?}
        answer[Answer questions, provide context]
        implements[Implementer subagent implements, tests, commits, self-reviews]
        specReviewer["Dispatch spec reviewer subagent<br/>(references/spec-reviewer-prompt.md)"]
        specOk{Spec reviewer subagent confirms code matches spec?}
        fixSpec[Implementer subagent fixes spec gaps]
        qualityReviewer["Dispatch code quality reviewer subagent<br/>(references/code-quality-reviewer-prompt.md)"]
        qualityOk{Code quality reviewer subagent approves?}
        fixQuality[Implementer subagent fixes quality issues]
        mark[Mark task complete in plan file and platform task list]
    end

    read --> implementer
    implementer --> asks
    asks -->|yes| answer
    answer --> implementer
    asks -->|no| implements
    implements --> specReviewer
    specReviewer --> specOk
    specOk -->|no| fixSpec
    fixSpec -->|re-review| specReviewer
    specOk -->|yes| qualityReviewer
    qualityReviewer --> qualityOk
    qualityOk -->|no| fixQuality
    fixQuality -->|re-review| qualityReviewer
    qualityOk -->|yes| mark
    mark --> more
    more -->|yes| implementer
    more -->|no| finalReview
    finalReview --> finish

    classDef success fill:#ccffcc,stroke:#008000,color:#000
```

## Model Selection

**Claude Code:** Always dispatch subagents with the `sonnet` model by default, for every role and every task complexity — implementer, spec reviewer, and code quality reviewer alike. Do not tier down to a cheaper model or up to a more capable one based on task size; only deviate when the user explicitly requests a different model for that specific dispatch.

**Codex / other platforms:** Use the least powerful model that can handle each role to conserve cost and increase speed.

**Mechanical implementation tasks** (isolated functions, clear specs): use a fast, cheap model. Most implementation tasks are mechanical when the plan is well-specified.

**Integration and judgment tasks** (multi-component coordination, pattern matching, debugging): use a standard model.

**Architecture, design, and review tasks**: use the most capable available model.

**Task complexity signals:**

- Mechanical work with a complete spec → cheap model
- Integration concerns or pattern matching across components → standard model
- Requires design judgment or broad codebase understanding → most capable model

## Handling Implementer Status

Implementer subagents report one of four statuses. Handle each appropriately:

**DONE:** Proceed to spec compliance review.

**DONE_WITH_CONCERNS:** The implementer completed the work but flagged doubts. Read the concerns before proceeding. If the concerns are about correctness or scope, address them before review. If they're observations (e.g., "this file is getting large"), note them and proceed to review.

**NEEDS_CONTEXT:** The implementer needs information that wasn't provided. Provide the missing context and re-dispatch.

**BLOCKED:** The implementer cannot complete the task. Assess the blocker:

1. If it's a context problem, provide more context and re-dispatch with the same model
2. If the task requires more reasoning, re-dispatch with a more capable model
3. If the task is too large, break it into smaller pieces
4. If the plan itself is wrong, escalate to the human

**Never** ignore an escalation or force the same model to retry without changes. If the implementer said it's stuck, something needs to change.

## Prompt Templates

- `references/implementer-prompt.md` - Dispatch implementer subagent
- `references/spec-reviewer-prompt.md` - Dispatch spec compliance reviewer subagent
- `references/code-quality-reviewer-prompt.md` - Dispatch code quality reviewer subagent

## Example Workflow

```
You: I'm using Subagent-Driven Development to execute this plan.

[Read plan file once: docs/specs/planning/[feature]/YYYY-MM-DD-plan.md]
[Extract all 5 tasks with full text and context]
[Create platform task list with all tasks; Codex uses update_plan]

Task 1: Hook installation script

[Get Task 1 text and context (already extracted)]
[Dispatch implementation subagent with full task text + context]
[Prompt includes nearest AGENTS.md requirement and relevant local subrepo skills]

Implementer: "Before I begin - should the hook be installed at user or system level?"

You: "User level (~/.config/hooks/)"

Implementer: "Got it. Implementing now..."
[Later] Implementer:
  - Implemented install-hook command
  - Added tests, 5/5 passing
  - Self-review: Found I missed --force flag, added it
  - Committed

[Dispatch spec compliance reviewer]
Spec reviewer: ✅ Spec compliant - all requirements met, nothing extra

[Get git SHAs, dispatch code quality reviewer]
Code reviewer: Strengths: Good test coverage, clean. Issues: None. Approved.

[Mark Task 1 checkboxes complete in the plan file and platform task list]

Task 2: Recovery modes

[Get Task 2 text and context (already extracted)]
[Dispatch implementation subagent with full task text + context]

Implementer: [No questions, proceeds]
Implementer:
  - Added verify/repair modes
  - 8/8 tests passing
  - Self-review: All good
  - Committed

[Dispatch spec compliance reviewer]
Spec reviewer: ❌ Issues:
  - Missing: Progress reporting (spec says "report every 100 items")
  - Extra: Added --json flag (not requested)

[Implementer fixes issues]
Implementer: Removed --json flag, added progress reporting

[Spec reviewer reviews again]
Spec reviewer: ✅ Spec compliant now

[Dispatch code quality reviewer]
Code reviewer: Strengths: Solid. Issues (Important): Magic number (100)

[Implementer fixes]
Implementer: Extracted PROGRESS_INTERVAL constant

[Code reviewer reviews again]
Code reviewer: ✅ Approved

[Mark Task 2 checkboxes complete in the plan file and platform task list]

...

[After all tasks]
[Dispatch final code-reviewer]
Final reviewer: All requirements met, ready to merge

Done!
```

## Advantages

**vs. Manual execution:**

- Subagents follow TDD naturally
- Fresh context per task (no confusion)
- Parallel-safe (subagents don't interfere)
- Subagent can ask questions (before AND during work)

**vs. Executing Plans:**

- Same session (no handoff)
- Continuous progress (no waiting)
- Review checkpoints automatic

**Efficiency gains:**

- No file reading overhead (controller provides full text)
- Controller curates exactly what context is needed
- Subagent gets complete information upfront
- Questions surfaced before work begins (not after)

**Quality gates:**

- Self-review catches issues before handoff
- Two-stage review: spec compliance, then code quality
- Review loops ensure fixes actually work
- Spec compliance prevents over/under-building
- Code quality ensures implementation is well-built

**Cost:**

- More subagent invocations (implementer + 2 reviewers per task)
- Controller does more prep work (extracting all tasks upfront)
- Review loops add iterations
- But catches issues early (cheaper than debugging later)

## Red Flags

**Never:**

- Start implementation on main/master branch without explicit user consent
- Skip reviews (spec compliance OR code quality)
- Proceed with unfixed issues
- Mark plan-file checkboxes before verification and required reviews pass
- Dispatch multiple implementation subagents in parallel (conflicts)
- Make subagent read plan file (provide full text instead)
- Skip scene-setting context (subagent needs to understand where task fits)
- Dispatch subrepo work without requiring nearest `AGENTS.md` and relevant local `.agents/skills`
- Accept DONE or reviewer approval from a subrepo agent that omits local instruction/local skill evidence
- Ignore subagent questions (answer before letting them proceed)
- Accept "close enough" on spec compliance (spec reviewer found issues = not done)
- Skip review loops (reviewer found issues = implementer fixes = review again)
- Let implementer self-review replace actual review (both are needed)
- **Start code quality review before spec compliance is ✅** (wrong order)
- Move to next task while either review has open issues

**Plan file tracking:** After a task's implementation, required verification, spec review, and code quality review all pass, update the original plan file by changing only that task's completed checkboxes from `- [ ]` to `- [x]`. Do not check off future tasks, skipped steps, or work that still has open review issues.

**If subagent asks questions:**

- Answer clearly and completely
- Provide additional context if needed
- Don't rush them into implementation

**If reviewer finds issues:**

- Implementer (same subagent) fixes them
- Reviewer reviews again
- Repeat until approved
- Don't skip the re-review

**If subagent fails task:**

- Dispatch fix subagent with specific instructions
- Don't try to fix manually (context pollution)

## Integration

**Required workflow skills:**

- **using-git-worktrees** - Ensures isolated workspace (creates one or verifies existing)
- **writing-plans** - Creates the plan this skill executes
- **requesting-code-review** - Code review template for reviewer subagents
- **finishing-a-development-branch** - Complete development after all tasks

**Subagents should use:**

- **test-driven-development** - Subagents follow TDD for each task
- Relevant local subrepo skills from `.agents/skills` - Controller must require these in prompts when the task touches that subrepo

**Alternative workflow:**

- **executing-plans** - Use when multi-agent support is unavailable or tasks are too tightly coupled for safe delegation
