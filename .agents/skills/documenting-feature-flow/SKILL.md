---
name: documenting-feature-flow
description: Use when a feature or bugfix is implemented and verified and its runtime behavior should be captured as architecture documentation — produces a how-it-works doc with mermaid sequence/flowchart, an entry-point/file table, prose, and data/ER+state diagrams under docs/architecture/. Triggers on "document this flow", "/document-flow", "write architecture docs for X", post-merge documentation, onboarding diagrams.
---

# Documenting Feature Flow

## Overview

Turn a **finished, verified** feature into a `docs/architecture/<feature>.md` that explains how it
actually runs — derived from the **real code**, not from memory. The document carries mermaid diagrams
(sequence + flowchart, plus ER/state when relevant), a table of real entry points and files, and a short
prose walkthrough.

**Core principle:** Every box, arrow, and file reference must trace to a real symbol at a real
`file:line`. A diagram you cannot back with the call graph is fiction — don't draw it.

This is **post-implementation** documentation. It is different from `docs/specs/design/` (which is
pre-implementation, "how it *will* be built", owned by Tech Lead). Never overwrite design specs; this
skill only writes under `docs/architecture/`.

## When to Use

- A substantial new runtime flow is verified, or the user requests flow documentation. A local fix does not by itself require a new document.
- Someone runs `/document-flow <feature>` or asks "document how X works / draw the flow for X".
- Onboarding/handoff docs for an existing flow.
- A flow that **already has a doc** under `docs/architecture/` had its code changed → update that doc
  so it matches the real flow again (the Stop hook names stale docs as a reminder).

**When NOT to use:**

- Code isn't working/verified yet → finish and verify first (you'd document a flow that doesn't run).
- Pre-implementation design intent ("how should we build X?") → that's `brainstorming` + `docs/specs/design/`.
- Pure API/schema contract docs with no behavior → `api-contract-management`.

## Procedure

Reuse known flow context; track steps only when useful for a substantial documentation task.

### 1. Identify the feature and its owning subrepo

- Decide the kebab-case feature name → output path `docs/architecture/<feature-kebab>.md`.
- **Check for an existing doc first.** Before creating a new file, scan `docs/architecture/` for a doc
  whose `related:` frontmatter or entry-point table already references the file(s) you touched — if one
  exists, **update it in place** instead of writing a duplicate.
- If the flow lives in or touches `backend/` `frontend/` `mobile/` `infra/`, **read that subrepo's
  `AGENTS.md`** (and any relevant subrepo skill) before tracing. Record the subrepo(s) for the frontmatter.
- The doc always lands in **root `docs/architecture/`** even for subrepo features; the `subrepos:`
  frontmatter field records which subrepo(s) it belongs to.

### 2. Trace the real flow

Reuse verified flow context. Use CodeGraph for unresolved relationships and confirm decision-critical source.

1. Reuse current `codegraph_status` or check it at first graph use — confirm the index covers the repo/subrepo you're documenting. If missing/stale,
   sync from workspace root when needed. Never initialize inside a subrepo; use scoped source inspection if the graph is unavailable.
2. `codegraph_explore "<feature symbols / files>"` — get the verbatim source of the relevant symbols
   grouped by file. This is usually the main call.
3. `codegraph_callers` / `codegraph_callees` — establish who triggers the entry point and what it calls,
   so the sequence diagram matches reality (confirm dynamic-dispatch hops against source/config; static graph coverage may be incomplete).
4. `codegraph_impact` — only if you need the blast radius / downstream effects.

Use scoped `rg` / `Read` when graph coverage is unavailable or to confirm a specific detail CodeGraph didn't cover (e.g. an exact
line number, a config string, a non-indexed file like a shell script or YAML).

### 3. Fill the template

Copy the structure from `docs/templates/architecture/feature-flow.template.md` into
`docs/architecture/<feature-kebab>.md` and fill every section:

| Section | Source |
|---|---|
| Frontmatter (`feature`, `subrepos`, `related`, `last-updated`) | step 1 + any SRS/design IDs |
| Summary (1–2 sentences) | what the feature does |
| Entry points & key files (table) | CodeGraph callers/callees → real `file:line` + symbol |
| Runtime flow (`sequenceDiagram`) | the call path from step 2 |
| Logic & branches (`flowchart`) | decisions, error/edge handling |
| How it works (prose) | input → processing → output, side effects, error/edge cases |
| Data & state (`erDiagram` / `stateDiagram-v2`) | only if the feature changes data or has a state machine |
| Notes / gotchas | non-obvious behavior |

Then **update the index** `docs/architecture/00-readme.md`: add a row for the new/updated doc.

### 4. Mermaid conventions

- `sequenceDiagram` for **runtime call order** across participants (the happy path through the layers).
- `flowchart TD` for **decisions / branches / error paths** (diamonds for decisions, labeled edges
  `yes`/`no`/`error`).
- `erDiagram` only when the feature creates/changes persisted data; `stateDiagram-v2` only when there's
  a real state machine. **Omit a diagram type that doesn't apply** — don't pad.
- Node ids short and meaningful; **labels are human-readable, never raw code dumped into a node**.
- Keep each diagram focused; if it sprawls past ~15 nodes, split it.

### 5. Quality gate (before claiming done)

- Every participant/box maps to a real symbol; spot-check 2–3 against their `file:line`.
- The arrows match `codegraph_callers`/`callees` — not what you assumed the flow was.
- Anything you could not verify against the code is marked **`(unverified)`** in the doc, not stated as fact.
- Mermaid parses (no syntax errors). Optionally render with
  `.agents/skills/writing-skills/scripts/render-mermaid.js`.

## Common Mistakes

| Mistake | Fix |
|---|---|
| Writing the flow from memory / the PR description | Trace with CodeGraph first; the code is the source of truth. |
| Diagram arrows don't match the real call graph | Reconcile against `codegraph_callers`/`callees` before drawing. |
| No `file:line` references — just prose | Fill the entry-point table with real locations; make boxes traceable. |
| Dumping code into mermaid nodes | Nodes hold human-readable labels; code goes in fenced blocks, not diagrams. |
| Padding with empty ER/state diagrams | Omit diagram types that don't apply to this feature. |
| Writing into `docs/specs/design/` or overwriting a design spec | This skill writes only under `docs/architecture/`. |
| Documenting code that isn't verified working | Verify first; otherwise you document a flow that may not run. |
| Forgetting the index | Always add/update the row in `docs/architecture/00-readme.md`. |

## Red Flags — STOP

- "I remember how this works, I'll just write it" → trace it.
- "The diagram is close enough" → if an arrow isn't in the call graph, it's wrong.
- Repeating flow discovery already established during implementation → reuse evidence and inspect only changed details.
- "I'll note the file later" → fill the entry-point table now, with `file:line`.
