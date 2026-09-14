---
name: requesting-code-review
description: Use for a requested review, significant or high-risk changes, or pre-merge review; use a focused self-review for routine local edits.
---

# Review the Actual Change

Review requirements and the actual diff, including relevant uncommitted/untracked files. Choose the baseline from the task or branch merge-base; do not assume HEAD~1 includes the work.

For routine local changes, inspect scope, correctness, edge cases, and test coverage locally. For major features, public contracts, auth, money, data integrity, or merge readiness, seek an independent review when allowed and useful. Otherwise perform the review locally and state that limitation. Tool availability alone does not require delegation.

A reviewer needs the goal, owned files, actual diff/base, relevant decisions, and verification evidence. Use `references/code-reviewer.md` as a starting template when delegating; adapt its commit fields for working-tree changes. Require nearest subrepo instructions and relevant local skills. Pass focused context rather than the entire conversation.

Combine requirements and code-quality review at a coherent checkpoint. Separate specialized reviews only for distinct risks. Use CodeGraph for unresolved caller/consumer impact, reusing known context. Do not require a reviewer for every mechanical task.

Fix concrete correctness, security, and requirement gaps. Verify findings against source and tests; do not implement suggestions blindly or expand scope for cosmetic preferences. Re-review the changed area after fixes. Report findings with severity, location, impact, and evidence; distinguish unverified concerns from defects. A clean review does not replace runtime checks.
