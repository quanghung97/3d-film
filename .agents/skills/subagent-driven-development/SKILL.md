---
name: subagent-driven-development
description: Use when delegation is authorized and an implementation plan contains bounded tasks that can be assigned independently.
---

# Execute with Bounded Delegation

Use only when allowed by session instructions and the independent work is substantial enough to justify dispatch and integration overhead. For coupled or small work, execute directly with executing-plans. Subagents are optional, not a quality guarantee.

## Prepare

Read the plan once. Assign each worker an outcome, owned files, dependencies, relevant context, and verification commands. Use disjoint write scopes or worktree isolation when necessary. Reuse existing isolation; do not require a new worktree merely because work is delegated.

Tell workers they are not alone: preserve others' changes and accommodate shared updates. Require reading the nearest subrepo `AGENTS.md`, relevant canonical `.agents/skills/`, and reporting which were used. Pass bounded context instead of full conversation history; reuse the same worker for related follow-ups.

## Execute and review

1. Dispatch independent tasks while the controller performs useful integration or other work.
2. Workers implement, run focused checks, self-review, and report changed files, evidence, and unresolved concerns.
3. Inspect returned diffs and evidence. Resolve missing context with a focused follow-up.
4. Review requirements and quality together at a coherent checkpoint. Use an independent reviewer for significant/high-risk changes when allowed; separate specialist reviews only when risks warrant them.
5. Address concrete findings, rerun affected checks, and mark only verified tasks complete.
6. Run integration checks that individual workers could not cover. Reuse their valid focused test evidence; do not automatically repeat every check.

Do not spawn one implementer plus two reviewers for every small task or add a final full review that repeats the same unchanged scope. A final review should focus on combined behavior and integration gaps. Do not silently select a different model; follow session preferences and available capabilities.

Continue authorized tasks without human progress confirmations. Ask for missing requirements or consequential unresolved decisions. Use branch-finishing only when integration/cleanup is requested. Report actual verification and limitations, never just worker status labels.
