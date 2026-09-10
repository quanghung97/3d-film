# Response Envelope and Failure Reference

## Follow the actual contract

Inspect representative responses, API documentation, existing models, and tests. Do not impose a universal `{success, data, message}` envelope. Model each backend's real success, error, metadata, and pagination shapes. Add an adjacent Dart doc comment (`///`) to every field in a handwritten request or response model, explaining its contract meaning and relevant wire-key, nullable/default, unit/format, or allowed-value semantics.

## Translate errors once

Choose one established boundary—normally the repository or a shared client adapter—to translate:

- connectivity, timeout, cancellation, and TLS failures;
- HTTP status and structured backend errors;
- decoding/schema failures;
- storage and platform exceptions.

Translate them into the repository's typed `Failure`, `Result`, `Either`, or app exception. Preserve the original cause and stack trace for diagnostics without exposing sensitive response data to UI.

Do not wrap an already translated failure repeatedly. Do not call exception factories that are absent from the codebase. Unexpected programming errors should remain distinguishable from expected operational failures.

## Pagination

- Model cursor, offset, page, total, and `hasNext` according to the real API.
- Keep page items and pagination metadata typed.
- Define duplicate, empty-page, refresh, and end-of-list behavior.
- Test the first page, continuation, final page, refresh, and malformed metadata.

## Review checklist

- [ ] Envelope matches observed backend data.
- [ ] Error translation occurs once at a clear boundary.
- [ ] Cause and stack trace remain available to diagnostics.
- [ ] Presentation receives typed failures, not client exceptions or raw codes.
- [ ] Pagination semantics and edge cases are tested.
