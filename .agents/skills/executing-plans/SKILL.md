---
name: executing-plans
description: Use when executing an existing implementation plan; reuse its scope, dependency order, and verification requirements.
---

# Execute an Existing Plan

Read the plan, check current state, and resolve material contradictions before dependent work. Reuse its decisions rather than restarting design. Load referenced artifacts and local skills only for the current task.

Use the existing authorized workspace. Apply using-git-worktrees when isolation is requested or overlapping work requires it; neither plan execution nor available subagents alone requires a worktree.

For each coherent task:
1. Confirm scope, dependencies, and expected outcome.
2. Implement with the relevant test policy and minimal changes.
3. Run the required focused checks, inspect the diff, and address concrete findings.
4. Mark only verified completed items in the existing plan. Reuse one task tracker rather than duplicating every checklist across tools.

Continue through authorized tasks without progress-approval checkpoints. Diagnose recoverable setup/test failures; ask only for missing input or a consequential decision that cannot be resolved from evidence. Revisit the plan when new evidence changes the approach.

Use subagents only when allowed and bounded independent work makes delegation worthwhile. Direct execution is a complete supported path.

At completion report the outcome and verification once. Use finishing-a-development-branch only when integration, PR, merge, or cleanup is part of the request. Reuse checks that still apply to the final state.
