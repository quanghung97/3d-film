---
name: dispatching-parallel-agents
description: Use when facing 2+ independent failures, plan tasks, or work domains that can be handled without shared state, overlapping files, or sequential dependencies
---

# Dispatching Parallel Agents

## Overview

You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

When you have multiple unrelated failures or plan domains (different test files, different subsystems, different bugs, disjoint backend/frontend/docs tasks), investigating or implementing them sequentially can waste time. Each domain must be independent before it can run in parallel.

**Core principle:** Dispatch one agent per independent problem domain. Let them work concurrently.

**Platform support:** Use this skill only when the platform can dispatch parallel subagents. Claude Code supports this with multiple `Task` calls. Codex supports this with multiple `spawn_agent` calls plus `wait_agent` / `close_agent` when multi-agent support is enabled. If parallel subagents are unavailable, run the same domains sequentially with executing-plans or a focused local workflow.

## When to Use

```mermaid
flowchart TD
    multiple{Multiple failures<br/>or plan domains?}
    independent{Are they independent?}
    single[Single agent investigates all]
    parallelCheck{Can they work in parallel?}
    sequential[Sequential agents]
    parallel[Parallel dispatch]

    multiple -->|yes| independent
    independent -->|no - related| single
    independent -->|yes| parallelCheck
    parallelCheck -->|yes| parallel
    parallelCheck -->|no - shared state| sequential
```

**Use when:**
- 3+ test files failing with different root causes
- Multiple subsystems broken independently
- Multiple implementation-plan tasks have disjoint write scopes
- Backend/frontend/docs tasks can proceed without shared generated artifacts, migrations, or sequencing
- Each problem can be understood without context from others
- No shared state between investigations or implementations

**Don't use when:**
- Failures are related (fix one might fix others)
- Need to understand full system state
- Agents would interfere with each other
- Tasks edit the same files, generated clients, schemas, migrations, or shared fixtures
- One task must complete before another can start

## The Pattern

### 1. Identify Independent Domains

Group failures or plan tasks by ownership:
- File A tests: Tool approval flow
- File B tests: Batch completion behavior
- File C tests: Abort functionality
- Backend auth service: `backend/internal/auth/*`
- Frontend login form: `frontend/src/features/login/*`
- Docs update: `docs/specs/planning/[feature]/*`

Each domain is independent only when its writes cannot affect the others. If two domains share generated clients, schema files, migrations, auth state, or verification setup, do not dispatch them in parallel.

For large codebases, use MCP CodeGraph to identify affected layers and connected components before splitting work. Pass only the relevant CodeGraph excerpts to each agent, not broad repository dumps.

### 2. Choose the Model

**Claude Code:** Always dispatch with the `sonnet` model by default, regardless of task size or scope — only deviate when the user explicitly requests a different model for that specific dispatch.

**Codex / other platforms:** Use the least powerful model that can handle the task to conserve cost and increase speed.

### 3. Create Focused Agent Tasks

Each agent gets:
- **Specific scope:** One test file or subsystem
- **Clear goal:** Make these tests pass
- **Owned write set:** Exact files or directories it may edit
- **Subrepo instructions:** If the scope is inside a subrepo, require the agent to read the nearest `AGENTS.md`, inspect that subrepo's `.agents/skills`, load relevant local skills before planning/editing, and report which ones were used.
- **Constraints:** Don't change other code or revert edits made by other agents
- **Expected output:** Summary of what you found and fixed

### 4. Dispatch in Parallel

```text
Claude Code:
Task("Fix agent-tool-abort.test.ts failures")
Task("Fix batch-completion-behavior.test.ts failures")
Task("Fix tool-approval-race-conditions.test.ts failures")

Codex:
spawn_agent("Fix agent-tool-abort.test.ts failures")
spawn_agent("Fix batch-completion-behavior.test.ts failures")
spawn_agent("Fix tool-approval-race-conditions.test.ts failures")
```

### 5. Review and Integrate

When agents return:
- Read each summary
- Verify fixes don't conflict
- Verify any subrepo agent reported the nearest `AGENTS.md` and relevant local skills it checked or used
- Run full test suite
- Integrate all changes

## Agent Prompt Structure

Good agent prompts are:
1. **Focused** - One clear problem domain
2. **Self-contained** - All context needed to understand the problem
3. **Specific about output** - What should the agent return?

```markdown
Fix the 3 failing tests in src/agents/agent-tool-abort.test.ts:

1. "should abort tool with partial output capture" - expects 'interrupted at' in message
2. "should handle mixed completed and aborted tools" - fast tool aborted instead of completed
3. "should properly track pendingToolCount" - expects 3 results but gets 0

These are timing/race condition issues. Your task:

1. Read the test file and understand what each test verifies
2. Identify root cause - timing issues or actual bugs?
3. Fix by:
   - Replacing arbitrary timeouts with event-based waiting
   - Fixing bugs in abort implementation if found
   - Adjusting test expectations if testing changed behavior

Do NOT just increase timeouts - find the real issue.

If this task is inside a subrepo, before editing read the nearest `AGENTS.md`,
inspect that subrepo's `.agents/skills`, load relevant local skills, and include
the `AGENTS.md` and skills used in your report. If no local skill applies, say so.

Return: Summary of what you found and what you fixed, including local
instruction/local skill evidence for any subrepo touched.
```

## Common Mistakes

**❌ Too broad:** "Fix all the tests" - agent gets lost
**✅ Specific:** "Fix agent-tool-abort.test.ts" - focused scope

**❌ No context:** "Fix the race condition" - agent doesn't know where
**✅ Context:** Paste the error messages and test names

**❌ No constraints:** Agent might refactor everything
**✅ Constraints:** "Do NOT change production code" or "Fix tests only"

**❌ Vague output:** "Fix it" - you don't know what changed
**✅ Specific:** "Return summary of root cause and changes"

**Bad:** Subrepo agent skips local `.agents/skills`
**Good:** Prompt explicitly requires nearest `AGENTS.md`, local skill inspection/loading, and report evidence

## When NOT to Use

**Related failures:** Fixing one might fix others - investigate together first
**Need full context:** Understanding requires seeing entire system
**Exploratory debugging:** You don't know what's broken yet
**Shared state:** Agents would interfere (editing same files, using same resources)

## Real Example from Session

**Scenario:** 6 test failures across 3 files after major refactoring

**Failures:**
- agent-tool-abort.test.ts: 3 failures (timing issues)
- batch-completion-behavior.test.ts: 2 failures (tools not executing)
- tool-approval-race-conditions.test.ts: 1 failure (execution count = 0)

**Decision:** Independent domains - abort logic separate from batch completion separate from race conditions

**Dispatch:**
```
Agent 1 → Fix agent-tool-abort.test.ts
Agent 2 → Fix batch-completion-behavior.test.ts
Agent 3 → Fix tool-approval-race-conditions.test.ts
```

**Results:**
- Agent 1: Replaced timeouts with event-based waiting
- Agent 2: Fixed event structure bug (threadId in wrong place)
- Agent 3: Added wait for async tool execution to complete

**Integration:** All fixes independent, no conflicts, full suite green

**Time saved:** 3 problems solved in parallel vs sequentially

## Key Benefits

1. **Parallelization** - Multiple investigations happen simultaneously
2. **Focus** - Each agent has narrow scope, less context to track
3. **Independence** - Agents don't interfere with each other
4. **Speed** - 3 problems solved in time of 1

## Verification

After agents return:
1. **Review each summary** - Understand what changed
2. **Check for conflicts** - Did agents edit same code?
3. **Run full suite** - Verify all fixes work together
4. **Spot check** - Agents can make systematic errors

## Real-World Impact

From debugging session (2025-10-03):
- 6 failures across 3 files
- 3 agents dispatched in parallel
- All investigations completed concurrently
- All fixes integrated successfully
- Zero conflicts between agent changes
