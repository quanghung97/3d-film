---
name: writing-skills
description: Use when creating, editing, or auditing repository skills and their supporting resources.
---

# Maintain Useful Skills

Treat skills as operational documentation. Preserve repository-specific invariants and remove repeated general advice, speculative rules, conflicting instructions, and workflows that attract unrelated tasks.

1. Inspect the target skill and callers/nearby instructions that can override or duplicate it. Edit canonical `.agents/skills/`, not generated `.claude/skills/` mirrors.
2. Define the concrete failure the edit addresses and the expected behavior for a routine case, a risky case, and a case that should not activate the skill.
3. Make the smallest coherent revision. Keep valid YAML `name` and `description`; describe precise triggers. Put conditional detail in linked references, with explicit instructions for when to read them.
4. Validate metadata, local links, contradictory directives, and affected routing scenarios. Run changed scripts with representative input. A wording-only edit does not require new application tests.
5. For substantial routing/behavior changes, compare representative scenarios before and after. Distinguish static walkthroughs from actual agent executions. Use agent trials only when authorized and their evidence justifies the cost; repeated pressure tests are for observed reliability failures, not every edit.

Keep decision-critical safety, authorization, compatibility, data-integrity, and verification constraints. Prefer observable conditions (e.g. changing a response schema) over blanket mandates (e.g. every backend edit requires a contract document).

Do not delete working implementation because a test was added later. Do not require loading TDD, spawning reviewers, one task-list item per checklist bullet, or committing for a documentation change. Batch related edits and validate the combined routing once; retest when a change or failure gives a reason.

For deeper skill evaluation design, read `references/testing-skills-with-subagents.md` only when conducting that evaluation; it is optional methodology, not a gate for routine maintenance. Read `references/mermaid-conventions.md` only when writing Mermaid diagrams.

Report what changed, checks actually performed, and limits. File-size reductions measure instruction volume, not demonstrated runtime/token savings or accuracy improvement.
