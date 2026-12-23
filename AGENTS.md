# Instructions

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State material assumptions. Ask only when uncertainty changes behavior, scope, compatibility, or authorization; resolve routine implementation details from local evidence.
- If materially different interpretations remain, present them; otherwise use the simplest interpretation consistent with the request.
- If a simpler approach exists, say so. Push back when warranted.
- Pause dependent work for a consequential unresolved decision; continue independent authorized work.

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

### Apply skills, not just load them

- Before implementation, map the actual changed concerns to the owning subrepo's
  skills and required references. Record a compact `concern → skill → source API /
  file decision`; reuse it during final diff review. Mark an item inapplicable
  only with a concrete reason, not because the task is small or urgent.
- For Flutter UI, the local `mobile/AGENTS.md` and canonical
  `mobile/.agents/rules/ui-verification.md` select the required skills. ScreenUtil
  sizing and screen/component ownership are mandatory for applicable edits;
  generic constraint-based layout guidance does not waive either contract.
- A skill being loaded, a passing test, or one screenshot is not proof that its
  rules were applied. Review the changed sizing expressions, tokens, file tree,
  state dependencies and tests against the selected rules before completion.
- If instructions disagree, resolve the conflict before dependent code: prefer
  the concrete repository contract over a generic example, preserve higher-level
  instructions, and report a genuinely unresolved requirement rather than silently
  choosing the faster approach. Do not rewrite policy merely to excuse existing code.
- Delegated work must report both instruction/skill evidence and concrete
  application evidence. Reject reports that say only `skill read` or `tests pass`.

## 6. Focused Discovery

- Use the root CodeGraph index for unresolved architecture, ownership, dependency, and impact questions. There is only one index; never initialize inside a subrepo.
- Reuse known file paths and context. Direct reads and scoped `rg` are appropriate for local edits, exact text, config, and skills.
- Check `codegraph_status` once at first graph use; repeat only after relevant branch/index changes or stale evidence.
- If unavailable or incomplete, proceed with scoped source inspection. Sync at root when needed; force-reindex only for demonstrated index problems.
- Stop discovery when the relevant behavior and impact are established. Do not repeat broad scans after a graph query.

## 7. Don't Read any file name have `HUMAN` like (FOR-HUMAN.md, HUMAN.md, HUMAN-READ.md). Commit, Push Code still accept

## 8. Document Feature Flow After Verify

**Update existing flow documentation when behavior it describes changes. Create a new flow doc for a substantial new runtime flow or an explicit documentation request.**

- Use the `documenting-feature-flow` skill (lives in `.agents/skills/`, discovered natively by both
  Claude Code and Codex). On Claude Code you can also run `/document-flow <feature>`.
- It traces the real flow with CodeGraph and writes a mermaid how-it-works doc into `docs/architecture/`.
- **Update existing docs, don't just create new ones.** When you change a file, check whether any
  `docs/architecture/*.md` already references it (via its `related:` frontmatter or an entry-point
  path) — if so, update that doc instead of leaving it stale or writing a duplicate. The Stop hook
  surfaces stale docs by name as a reminder.
- Skip new architecture artifacts for local fixes, presentation-only changes, and pure config/doc edits; update an existing doc only when its description would become inaccurate.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.

## Purchase measurement safety (mandatory)

For every purchase, subscription, trial, revenue, advertising attribution or new analytics integration, load [purchase-measurement-safety](.agents/skills/purchase-measurement-safety/SKILL.md) before planning or editing. Only an exact Store-verified production proof may authorize monetary attribution. Verified sandbox/test purchases and trials use dedicated nonfinancial events; unknown/conflicting environments suppress conversions without blocking entitlement, native completion, or restore. Audit automatic SDK and dashboard mappings as well as manual paths.

## 9. Scale Process to Risk

- Clear local edits: inspect, change, run focused verification. No mandatory brainstorm, PRD, written plan, worktree, or subagent cycle.
- Use deeper design/planning for unresolved behavior, consequential architecture, cross-subsystem dependencies, or high-risk changes (auth, payments, data integrity, public contracts).
- Load skills by concrete relevance and reuse already-read instructions. A matching keyword alone is not a reason to load a workflow.
- Review coherent changes once; rerun checks when relevant code/dependencies change or new evidence warrants it. Keep explicit owning-repo test requirements.
- Preserve user authorization across steps. Do not ask again to approve a decision already made or routine reversible implementation work.

## 10. Keep Chat Requests Below the Ingest Limit

The chat ingest budget is 22 MB per request. Keep every tool call, attachment, and
agent handoff comfortably below it; target at most 1 MB of returned text or data.

- Never read, paste, attach, or return a whole binary, screenshot, video, archive,
  generated build artifact, core dump, or large log/JSON file. Inspect size and
  metadata first, then read only the necessary byte or line range.
- Bound command output by default. Prefer focused `rg`, `sed -n`, `head`, `tail`,
  `git diff --stat`, or a file path plus a concise summary over recursive listings,
  bare `cat`, or full test/build logs.
- Treat generated directories such as `build/`, `.dart_tool/`, `node_modules/`,
  `Pods/`, `.codegraph/`, and `.ui-workspace/` as out of scope unless they are
  explicitly relevant. UI/layout work must save visual evidence in `.ui-workspace/`
  per section 11; this is local storage, not permission to dump its contents into
  the conversation.
- Before sending an artifact or request body, check its size. If it may be large,
  send a path, checksum, summary, or small excerpts instead; split only the exact
  required source data into bounded batches.
- If a request is rejected with HTTP 413, do not retry the same payload. Reduce it
  to the relevant files and excerpts before continuing.

## 11. Save Evidence for Every UI/Layout Change

- Any new or modified UI/layout, including small visual edits, must save rendered
  screenshots to the workspace root's `.ui-workspace/<feature-kebab-case>/app_screenshots/`
  before claiming completion. Follow `.agents/rules/ui-workspace-evidence.md` for
  descriptive filenames, verification notes, inspected captures, and blocked evidence.
- Include the evidence workspace path in the handoff. This applies with or without
  Figma and supplements, rather than replaces, required tests.
