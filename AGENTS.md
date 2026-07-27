# Instructions

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

## 5. Multi-Subrepo Routing

**Use the nearest instructions for the repo you are touching.**

When work touches `backend/`, `frontend/`, `mobile/`, `infra/`, or `docs/`:
- Read that subrepo's `AGENTS.md` before planning or editing.
- Inspect that subrepo's skills and load only relevant ones before planning or editing.
  Discover from the path your harness reads: **Claude Code** uses the synced mirror
  `<subrepo>/.claude/skills/`; **Codex** uses the canonical `<subrepo>/.agents/skills/`.
  Either way, **edit skills only in the canonical `.agents/skills/`** — `.claude/skills/`
  is a generated mirror (gitignored, rebuilt each session by the SessionStart hook).
- For delegated/subagent work, the controller must put this requirement in the subagent prompt. The subagent must report which subrepo `AGENTS.md` files and which subrepo skills it read, or explicitly say that no relevant subrepo skill exists.
- Do not accept a subagent implementation report for a subrepo if it omits this local-instruction/local-skill evidence. Re-dispatch or review/fix the work with the missing skills loaded.
- Run commands from the owning subrepo unless root orchestration is required.

## 6. CodeGraph First

For codebase questions, architecture, dependency tracing, impact analysis, or "what is in this module?" requests:
- Use MCP CodeGraph before raw filesystem scanning.
- There is only one CodeGraph index at root — no subrepo has its own `.codegraph`. All queries use the root index regardless of which subrepo you are working in.
- Start with `codegraph_status` from root to confirm the index is healthy.
- Use `codegraph_files`, `codegraph_explore`, `codegraph_callers`, `codegraph_callees`, or `codegraph_impact` for discovery. Use path filters in `codegraph_files` to scope results to a subrepo.
- If the root index is missing, run `codegraph init -i` from root. Never run `codegraph init` inside a subrepo. If stale, run `codegraph sync` or `codegraph index --force` from root. Fall back to `rg`/file reads only when CodeGraph cannot answer or needs source confirmation.

## 7. Don't Read any file name have `HUMAN` like (FOR-HUMAN.md, HUMAN.md, HUMAN-READ.md). Commit, Push Code still accept

## 8. Document Feature Flow After Verify

**When a feature/bugfix is done and verified with a meaningful behavior change, capture how it runs.**

- Use the `documenting-feature-flow` skill (lives in `.agents/skills/`, discovered natively by both
  Claude Code and Codex). On Claude Code you can also run `/document-flow <feature>`.
- It traces the real flow with CodeGraph and writes a mermaid how-it-works doc into `docs/architecture/`.
- **Update existing docs, don't just create new ones.** When you change a file, check whether any
  `docs/architecture/*.md` already references it (via its `related:` frontmatter or an entry-point
  path) — if so, update that doc instead of leaving it stale or writing a duplicate. The Stop hook
  surfaces stale docs by name as a reminder.
- Skip for trivial changes (no behavior change, pure config/doc edits).

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
