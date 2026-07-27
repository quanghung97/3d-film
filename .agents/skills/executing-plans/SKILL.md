---
name: executing-plans
description: Use when you have a written implementation plan to execute in a separate session with review checkpoints
---

# Executing Plans

## Overview

Load plan, review critically, execute each task contract, report when complete.

**Announce at start:** "I'm using the executing-plans skill to implement this plan."

**Note:** Tell your human partner that this workflow works much better with access to subagents. The quality of its work will be significantly higher if run on a platform with subagent support (Claude Code, Codex CLI, Codex App, Copilot CLI, and Gemini CLI all qualify; see the per-platform tool refs in `../using-skills/references/`). If subagents are available, use subagent-driven-development instead of this skill.

## The Process

### Step 0: Ensure Execution Workspace

Before executing the first plan task, confirm `using-git-worktrees` has already run for this work. If not, use **REQUIRED SUB-SKILL:** using-git-worktrees, including the multi-subrepo verification matrix when applicable.

### Step 1: Load and Review Plan

1. Read plan file
2. Load referenced PRD/API contract/code graph context only as needed for the current review or task
3. If the plan relies on graph-based architecture or dependency context, use MCP CodeGraph for targeted context instead of broad filesystem scans
4. Review critically - identify any questions or concerns about the plan
5. If concerns: Raise them with your human partner before starting
6. If no concerns: create or update the platform task list and proceed (Codex: `update_plan`; Claude Code: `TodoWrite`)

### Step 2: Execute Tasks

For each task:

1. Mark as in_progress
2. Treat the plan as the scope, order, ownership, and verification contract. Write code from the current codebase and referenced artifacts; do not expect the plan to contain full source files.
3. Follow the task's TDD instructions: create the named failing test first, confirm the expected failure, implement minimally, then verify green.
4. Run verifications as specified
5. Update the plan file: change only the completed task's checkboxes from `- [ ]` to `- [x]`
6. Mark as completed in the platform task list

Only update the plan file after the task's required verification has passed. Do not check off future tasks, skipped steps, failed verification, or work that has not been reviewed when review is required.

### Step 3: Complete Development

After all tasks complete and verified:

- Announce: "I'm using the finishing-a-development-branch skill to complete this work."
- **REQUIRED SUB-SKILL:** Use finishing-a-development-branch
- Follow that skill to verify tests, present options, execute choice

## When to Stop and Ask for Help

**STOP executing immediately when:**

- Hit a blocker (missing dependency, test fails, instruction unclear)
- Plan has critical gaps preventing starting
- You don't understand an instruction
- Verification fails repeatedly

**Ask for clarification rather than guessing.**

## When to Revisit Earlier Steps

**Return to Review (Step 1) when:**

- Partner updates the plan based on your feedback
- Fundamental approach needs rethinking

**Don't force through blockers** - stop and ask.

## Remember

- Review plan critically first
- Ensure using-git-worktrees has run before editing
- Follow the plan's scope, ownership, TDD, and verification contract
- Do not treat a compact plan's lack of pasted code as a blocker
- Keep the plan file's checkboxes in sync as each task completes
- Don't skip verifications
- Reference skills when plan says to
- Stop when blocked, don't guess
- Never start implementation on main/master branch without explicit user consent

## Integration

**Required workflow skills:**

- **using-git-worktrees** - Ensures isolated workspace (creates one or verifies existing)
- **writing-plans** - Creates the plan this skill executes
- **finishing-a-development-branch** - Complete development after all tasks
