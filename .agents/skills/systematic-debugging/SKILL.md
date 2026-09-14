---
name: systematic-debugging
description: Use when encountering a bug, test failure, build error, crash, performance issue, or unexpected behavior that needs diagnosis before a fix
---

# Systematic Debugging

Find the first divergence. Do not guess a fix. For Flutter mobile, prefer supplied evidence and a narrow code path over broad discovery.

## Choose a Path

| Evidence | Path |
|---|---|
| Supplied evidence isolates a boundary/line, or the failure is stable and local | **Fast** |
| Intermittent/lifecycle-dependent, not reproducible, or crosses storage, sync, platform, API, CI/signing without boundary evidence | **Deep** |

Start Fast. Escalate when evidence is insufficient, contradictory, or the hypothesis fails.

## Fast Path — Mobile Default

1. State symptom and expectation in one sentence.
2. Trust facts already proven; do not collect them again.
3. Inspect the failing line and nearest producer/caller only.
4. State one hypothesis: **X because evidence Y places divergence at Z.**
5. Run one narrow confirmation if needed. Stop when root cause is supported.

Avoid unrelated files, cause lists, entire implementations, and history unless evidence points there.

Example: API, entity, and widget contain `title = 'Focus'`, but rendering uses `state.subtitle`. Confirm it and diagnose the binding; do not retrace the repository.

## Deep Path — Triggered Only

1. Capture reproduction conditions: device/OS, lifecycle, connectivity, state, sequence, frequency.
2. Trace backward through the smallest relevant path.
3. Instrument only unproven boundaries with one correlation ID, input, output, transition, and timestamp.
4. For mobile sync, trace: UI action → local transaction → outbox → restart/hydration → reconciler → API → local merge → UI query.
5. Compare one failing and working run; keep explanatory differences.
6. Test one hypothesis with one variable. Incorporate new evidence before the next hypothesis.

Load `references/root-cause-tracing.md` only if origin remains hidden in a deep call chain. Load other references only when their named problem applies.

## Scope

- **Diagnose/review:** report root cause or smallest missing evidence; do not edit or create tests.
- **Fix:** make one confirmed root-cause fix, then verify proportionally.
- Follow local test policy. For mobile behavior work, read `mobile/.agents/rules/testing.md`; do not assume tests require a separate user request.
- After three failed fixes, stop and discuss the architecture/invariant.

## Output Contract

- **Observed:** verified facts.
- **Divergence:** first incorrect boundary/line, or “not isolated.”
- **Hypothesis:** one explanation and evidence.
- **Next:** one narrow check, or confirmed root cause.

## Common Mistakes

| Mistake | Correction |
|---|---|
| Re-checking proven layers | Start at the first unproven boundary |
| Listing many causes | Keep one ranked hypothesis |
| Instrumenting everything | Deep path; unproven boundaries only |
| Turning diagnosis into a fix/test | Respect requested scope and repo policy |
| Running full suites/builds initially | Use the narrowest relevant check |

Red flags: fixes before divergence, multiple changes per hypothesis, or investigation continuing after root cause is supported.

Use `verification-before-completion` before claiming a fix works. Use `test-driven-development` only when repo policy and task scope require it.
