---
name: srs-intake
description: Use when interpreting or implementing referenced requirements, SRS, PRD, specs, issues, or acceptance criteria.
---

# Intake Requirements Without Duplicating Them

Read the referenced artifact and relevant linked sections. Identify the requested outcome, acceptance criteria, owning code, and unresolved contradictions. Use existing IDs; never invent approval or requirement IDs.

- Clear behavior plus an implementation request: proceed to implementation, or writing-plans when dependencies warrant it. A second brainstorm artifact or explicit phrase "implementation-ready" is not required.
- Material product/architecture ambiguity: use brainstorming for that decision only.
- Observed bug: diagnose the gap between expected and actual behavior.
- API or persistence change: use the applicable contract/schema skill.
- Docs-only request: produce the requested documentation without starting implementation.

House Constitution/SRS/Design sources under `docs/specs/` remain user-maintained unless the user asks to edit them. Preserve them as inputs. A missing administrative ID or change-request file does not by itself block an explicitly authorized change; record the gap. Ask when source conflicts materially affect correctness or when changing approved behavior lacks authorization.

Reference source requirements in plans rather than creating a parallel PRD/SRS. Use writing-prds only for a requested standalone PRD or when a PRD is the actual requirements deliverable. Read `docs/README.md` when writing artifacts that need house path/frontmatter conventions.
