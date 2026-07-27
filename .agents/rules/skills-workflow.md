## Skills workflow (always-on)

Applies to EVERY request in the session, not just the first message. This rule points to
the skills — it does not replace them; once you invoke a skill, follow its content.

1. **Skill before action.** If there is a ≥1% chance a skill applies, invoke it via the
   Skill tool BEFORE replying or editing code. If a suitable skill already exists, you must use it.
   The skill check comes before both clarifying questions and reading/exploring the codebase.

2. **Pick the highest-priority route** when multiple skills match:
   1. Bug / test failure / unexpected behavior        → `systematic-debugging`
   2. Writing / editing a skill                        → `writing-skills`
   3. SRS / PRD / spec / acceptance criteria           → `srs-intake`
   4. Feature / UI / workflow / auth / behavior change → `brainstorming`
   5. API/schema/env contract only (no behavior change)→ `writing-plans` + `api-contract-management`
   6. Requirements clear, start coding                 → `test-driven-development` (or execute the written plan)

   A feature that also includes an API/schema/env boundary is still classified as a feature
   first (route 4); the contract runs inside the planning phase.

3. **Routing/context before design.** If you touch `backend/` `frontend/` `mobile/` `infra/`
   `docs/`: read that subrepo's `AGENTS.md` + skills before planning/editing. For architecture /
   dependency / impact / "what is in this module" questions: use CodeGraph first (`codegraph_status`
   to confirm the index, then `codegraph_explore`), and fall back to `rg`/file reads only when verification is needed.

4. **Dispatch subagents with evidence.** The controller MUST put these requirements in the subagent prompt:
   (a) read the relevant subrepo's `AGENTS.md` + skills before working,
   (b) report which instructions/skills were read (or state explicitly that no suitable skill exists).
   Do not accept a report missing this evidence — re-dispatch or fix it yourself with the skills loaded.

5. **Gate before claiming completion.** Before saying "done / fixed / passing", and before
   committing or opening a PR: run `verification-before-completion` — produce verification output,
   then assert. Evidence first, claims second.

6. **Document the flow once done.** When a feature/bugfix has passed verification and has a
   meaningful behavior change: consider `documenting-feature-flow` (or the `/document-flow <feature>` command)
   to generate the mermaid "how-it-works" documentation in `docs/architecture/`. If a doc there already
   references a file you changed (via its `related:` frontmatter or an entry-point path), **update that
   existing doc** rather than creating a duplicate — the Stop hook names stale docs as a reminder.
