---
name: using-skills
description: Use when starting any conversation to choose relevant skills before action or clarification
---

<SUBAGENT-STOP>
If you were dispatched as a subagent to execute a specific task, skip this skill.
</SUBAGENT-STOP>

<EXTREMELY-IMPORTANT>
If you think there is even a 1% chance a skill might apply to what you are doing, you ABSOLUTELY MUST invoke the skill.

IF A SKILL APPLIES TO YOUR TASK, YOU DO NOT HAVE A CHOICE. YOU MUST USE IT.

This is not negotiable. This is not optional. You cannot rationalize your way out of this.
</EXTREMELY-IMPORTANT>

## Instruction Priority

Agent skills override default system prompt behavior, but **user instructions always take precedence**:

1. **User's explicit instructions** (CLAUDE.md, GEMINI.md, AGENTS.md, direct requests) — highest priority
2. **Agent skills** — override default system behavior where they conflict
3. **Default system prompt** — lowest priority

If CLAUDE.md, GEMINI.md, or AGENTS.md says "don't use TDD" and a skill says "always use TDD," follow the user's instructions. The user is in control.

## How to Access Skills

**In Claude Code:** Use the `Skill` tool. When you invoke a skill, its content is loaded and presented to you—follow it directly. Never use the Read tool on skill files.

**In Copilot CLI:** Use the `skill` tool. Skills are auto-discovered from installed plugins. The `skill` tool works the same as Claude Code's `Skill` tool.

**In Gemini CLI:** Skills activate via the `activate_skill` tool. Gemini loads skill metadata at session start and activates the full content on demand.

**In other environments:** Check your platform's documentation for how skills are loaded.

## Platform Adaptation

Skills speak in actions ("dispatch a subagent", "create a todo", "read a file") rather than naming any one runtime's tools. For per-platform tool equivalents and instructions-file conventions, see `references/claude-code-tools.md` (Claude Code), `references/copilot-tools.md` (Copilot CLI), `references/codex-tools.md` (Codex), `references/pi-tools.md` (Pi), `references/antigravity-tools.md` (Antigravity CLI) for tool equivalents. Gemini CLI users get the tool mapping loaded automatically via GEMINI.md.

### Shell & OS Adaptation (Forcing Git Bash on Windows)

When executing tasks on a Windows host machine, the default shell is PowerShell. However, the command blocks defined within these skill files (such as `find`, `if [ -f ...]`, and `GIT_DIR=$(...)`) are written in Unix/Bash syntax. 

**CRITICAL RULE:** If the host OS is Windows, you MUST run all Bash-style commands and scripts inside Git Bash (`bash.exe`). Do not attempt to run them natively in PowerShell or Cmd.

To execute a command or multiline script inside Git Bash from PowerShell, run:
```powershell
bash -c "your-command-here"
```
Or for multiline scripts:
```powershell
bash -c @"
git worktree add .worktrees/branch-name -b branch-name
cd .worktrees/branch-name
npm install
"@
```
Always verify that your Cwd (working directory) remains correct when switching contexts.

# Using Skills

## The Rule

**Invoke relevant or requested skills BEFORE any response or action.** Even a 1% chance a skill might apply means that you should invoke the skill to check. If an invoked skill turns out to be wrong for the situation, you don't need to use it.

```mermaid
flowchart TD
    message((User message received))
    contextNeeded{Need workspace topology<br/>or code graph context?}
    context["Invoke context/routing skills<br/>working-in-multi-subrepo / CodeGraph"]
    maybe{Might any skill apply?}
    invoke[Load or invoke relevant skill]
    announce["Announce: 'Using [skill] to [purpose]'"]
    checklist{Has checklist?}
    todos[Create platform task-list item per checklist entry]
    follow[Follow skill exactly]
    respond((Respond including clarifications))

    message --> contextNeeded
    contextNeeded -->|yes| context
    contextNeeded -->|no| maybe
    context --> maybe
    maybe -->|yes, even 1%| invoke
    maybe -->|definitely not| respond
    invoke --> announce
    announce --> checklist
    checklist -->|yes| todos
    checklist -->|no| follow
    todos --> follow
```

## Red Flags

These thoughts mean STOP—you're rationalizing:

| Thought | Reality |
|---------|---------|
| "This is just a simple question" | Questions are tasks. Check for skills. |
| "I need more context first" | Skill check comes BEFORE clarifying questions. |
| "Let me explore the codebase first" | Skills tell you HOW to explore. Check first. |
| "I can check git/files quickly" | Files lack conversation context. Check for skills. |
| "Let me gather information first" | Skills tell you HOW to gather information. |
| "This doesn't need a formal skill" | If a skill exists, use it. |
| "I remember this skill" | Skills evolve. Read current version. |
| "This doesn't count as a task" | Action = task. Check for skills. |
| "The skill is overkill" | Simple things become complex. Use it. |
| "I'll just do this one thing first" | Check BEFORE doing anything. |
| "This feels productive" | Undisciplined action wastes time. Skills prevent this. |
| "I know what that means" | Knowing the concept ≠ using the skill. Invoke it. |

## Skill Priority

When multiple skills could apply, use this order:

1. **Routing/context skills first when they determine scope** - use workspace topology, SRS/requirements intake, and existing code graph context before design if ownership, architecture, dependencies, or affected areas matter.
2. **Process skills next** (brainstorming, debugging) - these determine HOW to approach the task after the relevant context is known.
3. **Implementation skills last** (frontend-design, mcp-builder) - these guide execution.

"Plan/implement this SRS" -> use srs-intake after topology/context routing, then let it choose brainstorming, writing-plans, debugging, or docs-only output.
"Let's build X in an existing codebase" -> choose the owning subrepo and read relevant graph context first when architecture or impact is not obvious, then brainstorming.
"Let's build X from scratch" -> brainstorming first, then implementation skills.
"Fix this bug" -> debugging first, then domain-specific skills.

## Request Classification Priority

When a request matches multiple routes, choose the highest-priority matching route:

1. **Bug, test failure, unexpected behavior** -> systematic-debugging.
2. **Skill authoring or skill maintenance** -> writing-skills.
3. **Authoring, editing, or changing a constitution, SRS, or design spec in `docs/specs/`** (including the `changes/<change-name>/` delta workflow) -> written by people, not by a skill; skills only reference those specs/changes as input.
4. **SRS, PRD, spec, requirements artifact, acceptance criteria** -> srs-intake.
5. **Feature, creative work, user workflow, UI, auth flow, permissions, onboarding, reporting, or behavior change** -> brainstorming.
6. **Pure API/schema/generated-client/env/deployment contract maintenance with no product behavior decision** -> writing-plans with api-contract-management.
7. **Implementation after requirements are clear** -> test-driven-development, or plan execution when a written plan exists.

If a feature also includes an API/schema/env boundary, classify it as feature/behavior first. The API contract skill runs inside planning after product/design intake.

## Skill Types

**Rigid** (TDD, debugging): Follow exactly. Don't adapt away discipline.

**Flexible** (patterns): Adapt principles to context.

The skill itself tells you which.

## User Instructions

Instructions say WHAT, not HOW. "Add X" or "Fix Y" doesn't mean skip workflows.
