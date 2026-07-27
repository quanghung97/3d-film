---
description: Document how a finished feature works as a mermaid how-it-works doc in docs/architecture/
---

Invoke the `documenting-feature-flow` skill via the Skill tool, then follow it to document the feature: **$ARGUMENTS**

If `$ARGUMENTS` is empty, document the change that was just completed (infer it from the recent
conversation and the current uncommitted source changes).

Requirements (the skill covers the details — follow it):

- Trace the **real** runtime flow with CodeGraph first (`codegraph_status` → `codegraph_explore` →
  `codegraph_callers`/`codegraph_callees`). Don't write from memory.
- If the flow touches `backend/` `frontend/` `mobile/` `infra/`, read that subrepo's `AGENTS.md` first.
- Write the doc to `docs/architecture/<feature-kebab>.md` using
  `docs/templates/architecture/feature-flow.template.md`, and update the index `docs/architecture/00-readme.md`.
- Every diagram box and file reference must trace to a real `file:line`; mark anything unverifiable as `(unverified)`.
