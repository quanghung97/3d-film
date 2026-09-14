---
name: working-in-multi-subrepo-workspaces
description: Use when ownership or command context is unclear, or a change affects multiple subrepos; reuse an established workspace map.
---

# Route Work to the Owning Subrepo

This workspace has areas such as `backend/`, `mobile/`, `frontend/`, `infra/`, and `docs/`; inspect only those relevant to the task. Directory names alone do not prove separate Git repositories or toolchains.

1. Choose the owner from the supplied paths or current context. Read its nearest `AGENTS.md` and discover relevant local `.agents/skills/`. Reuse instructions already read. Edit canonical skills, never generated `.claude/skills/` mirrors.
2. Confirm commands from the owner's dependency/config files. Run from that directory; root is for orchestration. Do not assume a language or install dependencies merely to map the workspace.
3. When relationships are unclear, use the single root CodeGraph index with subrepo path filters. Reuse known results and confirm decision-critical live source. Direct reads suffice for known paths and text changes.
4. For changed contracts, inspect affected producers and consumers with api-contract-management. For changed persistence schemas/integrity, use database-schema-management. These checks do not automatically require a separate plan or artifact.
5. Verify affected areas. One local change needs a focused command; multiple runtime boundaries need a compact matrix of owner, behavior, command, and result. Do not test unrelated subrepos.

When delegating, pass exact ownership, relevant shared context, and the requirement to read/report local instructions and skills. Missing evidence can be resolved by a focused follow-up or controller inspection; do not repeat the entire implementation.
