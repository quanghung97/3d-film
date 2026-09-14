---
name: brainstorming
description: Use when product behavior, scope, or architecture has unresolved decisions that materially affect implementation; skip clear fixes and specified UI edits.
---

# Resolve Design Decisions

Read the request and the smallest relevant implementation/spec context. Identify what remains undecided. Existing requirements and user choices are decisions to reuse.

1. State the intended outcome and material unknowns.
2. If an unknown blocks a correct implementation, ask a concise question. Bundle closely related questions. Continue independent work while awaiting a required answer.
3. Compare alternatives only when there is a real tradeoff. Recommend the simplest option that satisfies the request.
4. Record the selected behavior, relevant states/errors, affected boundaries, and how to verify it. For a small task this can be a short message.
5. Proceed within the user's authorization. Ask for a design decision only when it changes product intent, scope, compatibility, or a consequential architectural choice; do not request approval for every section or again for the same decision.

A detailed SRS need not be rewritten into a brainstorm document. Respect ownership of house specs; flag substantive conflicts, but a missing administrative ID alone does not block authorized implementation. Do not invent requirement IDs or mark specs approved.

Create a design artifact only for requested design deliverables or substantial decisions needed for handoff. Use `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-brainstorm.md` with `status: active` when applicable. Update an existing artifact instead of duplicating it. Use writing-plans only if dependencies or handoff justify a plan. Do not offer a separate visual tool or start a visual workflow unless it helps resolve the current decision.
