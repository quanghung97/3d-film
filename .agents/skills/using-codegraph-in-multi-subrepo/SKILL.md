---
name: using-codegraph-in-multi-subrepo
description: Use for unresolved code ownership, architecture, caller/callee, or impact questions; skip known-path text edits and reuse existing graph context.
---

# Focused CodeGraph Discovery

There is one CodeGraph index at workspace root. All subrepo queries use it with path filters. Never initialize an index inside a subrepo.

1. Reuse established ownership and relevant graph results. Check `codegraph_status` at first graph use, or after a branch/index change or stale-result evidence; not once per skill.
2. Use `codegraph_files` for coverage/ownership, `codegraph_explore` for a focused flow, and callers/callees/impact for dependencies. Discover exact symbols only when needed for a subsequent query.
3. Confirm decision-critical live source, especially files marked stale. Dynamic dispatch, generated code, and non-indexed config may require direct reads. A missing graph edge is not proof that a runtime relationship does not exist.
4. If unavailable, incomplete, or stale, use scoped `rg` and direct reads. Initialize/sync at root when needed for the task; a full forced rebuild is reserved for demonstrated index problems, not a prerequisite for a local edit.
5. Stop discovery when ownership, relevant behavior, and impact are established. Reopen source only for a missing detail, freshness, or editing context.

Known file/text/config changes can start with direct reads. Do not run graph discovery and then repeat a broad filesystem survey. Pass relevant excerpts to collaborators instead of making them rediscover the same area. Respect filename exclusions from repository instructions.

CodeGraph is context, not tests or proof of runtime correctness. Run appropriate owning-repo verification after changes.
