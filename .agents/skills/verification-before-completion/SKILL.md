---
name: verification-before-completion
description: Use before claiming work is complete or checks pass; match claims to executed checks on the current relevant state.
---

# Verify Before Claiming Completion

1. Identify the evidence needed for the requested outcome.
2. Run the appropriate checks from the owning repo; inspect exit status and relevant output.
3. Review the final diff for scope, omissions, and unintended changes.
4. Report what passed, what failed or could not run, and the limits of the evidence.

Evidence remains valid while the relevant code, dependencies, configuration, and environment are unchanged. Reuse a completed run within the task; do not rerun solely because another message, review, or handoff occurred. Rerun affected checks after fixes or relevant state changes.

Select the smallest sufficient checks plus explicit repository requirements:
- Bug/behavior change: focused regression or acceptance tests.
- Shared code or cross-subsystem contract: affected callers/consumers and integration checks.
- Build/type/config change: corresponding build/type/config validation.
- Docs/skills: metadata, links, consistency, and affected scripts/examples where applicable.

A focused test proves that scope, not the health of the entire repo. Lint does not prove build success; a graph does not prove runtime behavior; a subagent summary is not a substitute for reviewing its diff and check evidence. Reuse inspectable agent test output when it matches the final state; do not duplicate all checks automatically.

For several affected subsystems, maintain one compact verification matrix. For a single local change, a command and result suffice. Do not run unrelated suites or repeat an already demonstrated RED cycle. If verification is blocked, say precisely why; never label blocked or skipped checks as passing.
