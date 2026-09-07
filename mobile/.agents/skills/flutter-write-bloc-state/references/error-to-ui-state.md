# Async Failure to UI State Reference

## Choose a state shape

Use sealed variants for a simple load-and-display responsibility:

```text
initial -> loading -> loaded(data)
                   -> failure(kind, message)
```

Use one immutable record when a workflow updates several independent fields. Reuse an existing shared async-status type only when it fits; do not mandate or invent a global status enum for every BLoC.

Keep domain data available during refresh when the UX needs stale-while-refresh behavior. Distinguish initial loading, refreshing, empty, and failure only when the UI behaves differently.

## Translate failures

- Let the data/domain boundary expose the repository's typed failure/result convention.
- Map failures into presentation-safe state; do not store Dio, HTTP responses, stack traces, or raw backend payloads in UI state.
- Keep user-facing copy localized. Prefer a semantic failure kind plus localized mapping over a backend English message.
- Preserve diagnostic cause/stack trace in the logging/error-reporting boundary, redacting sensitive values.
- Do not catch broad errors merely to hide programming defects.

## Present feedback by impact

- Render blocking load failures as state with retry where meaningful.
- Surface secondary-action failures as one-shot feedback while restoring or retaining durable state.
- Confirm destructive actions before dispatching them.
- Prevent duplicate effects by modeling effect consumption according to the repository's established pattern.

## Test

Cover initial load, success, expected operational failure, unexpected defect behavior, retry, refresh with existing data, stale completion, optimistic rollback, duplicate event/effect prevention, and localized error presentation at widget level.
