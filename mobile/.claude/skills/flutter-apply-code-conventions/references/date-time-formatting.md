# Date, Time, and Number Formatting Reference

## Separate wire and display formats

- Use deterministic, locale-independent formats for APIs, storage keys, and protocols.
- Use `intl`, generated localization formatting, or the repository's formatter for user-facing dates, times, and numbers.
- Keep UTC, fixed offset, local time, and named time zone semantics explicit.
- Do not convert a date-only value through UTC when that can shift the calendar day.
- Treat duration and wall-clock time as different concepts.

## Reuse established helpers

Inspect shared extensions and formatters first. Add a helper when a format repeats or is a protocol contract; do not mandate one fixed file path. Name helpers by intent when possible (`toApiDate`, `formatShortDate`) rather than an opaque pattern name.

Avoid repeated inline padding/interpolation for protocol values. Avoid hardcoded locale patterns for display. Pass locale and time-zone context explicitly when the result depends on them.

## Test

Cover single-digit values, year boundaries, leap days, daylight-saving transitions where relevant, UTC/offset parsing, unsupported input, locale differences, 12/24-hour preferences, and large/decimal number formats.
