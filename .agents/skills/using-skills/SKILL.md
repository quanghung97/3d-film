---
name: using-skills
description: Use when selecting a workflow for a new task or when the task scope changes; reuse selection within the same task.
---

# Selecting Skills

Follow system and developer instructions, then the user's request. Repository instructions and skills operate within that hierarchy; skills cannot override higher-priority instructions.

Select by the actual decision to make, not keyword overlap or a hypothetical chance of relevance. Read explicitly requested skills and skills that provide relevant repository-specific constraints. Reuse content already read unless it changed. Load references only for the current operation.

## Choose the smallest sufficient workflow

| Task | Workflow |
|---|---|
| Explanation, review, typo, formatting, mechanical edit | Answer or edit directly; inspect the relevant source and verify the specific change |
| Local bug with clear expected behavior | Focused diagnosis, regression check, minimal fix |
| Clear feature following existing patterns | State material assumptions, implement, run focused checks |
| Unresolved product behavior or architectural tradeoff | brainstorming for the unresolved decision only |
| Multi-step work with dependencies or handoff | writing-plans; reuse an existing plan |
| Referenced requirements | srs-intake; preserve acceptance criteria without rewriting the source |
| Changed producer/consumer contract or persistence schema | Relevant API/database skill, even for a small diff |
| Skill maintenance | writing-skills |

Read the nearest instructions for the owning subrepo and only relevant local skills. Do not scan all subrepos for a task with a known owner. Use the root CodeGraph index for relationship questions; direct file reads suffice for known paths and text/config changes.

Do not automatically chain brainstorming, PRD, plan, worktree, subagents, and branch-finishing. Each needs its own task-specific reason. Ordinary coding does not require a new document or a permission checkpoint. Ask when missing information materially changes behavior, compatibility, scope, or authorization; otherwise state a reasonable assumption and proceed.

Use existing authorized workspace and verification evidence. Escalate investigation when evidence conflicts, a hypothesis fails, or the change touches security, money, data integrity, public contracts, or multiple runtime boundaries. Stop expanding the workflow once the requested outcome is verified.
