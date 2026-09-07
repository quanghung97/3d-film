# Logging Reference

## Reuse the existing logger

Locate the repository's logging and crash-reporting abstractions. Use them consistently; do not hardcode Talker, `logger`, `developer.log`, or a platform channel when the project chose another solution.

- Remove committed `print`/`debugPrint` diagnostics unless they are part of an explicitly approved debug-only tool.
- Use structured context where supported: operation, feature, stable identifiers, duration, and failure category.
- Include stack traces for unexpected exceptions.
- Avoid duplicate logs at client, repository, BLoC, and UI layers. Log once at the boundary with the best context.
- Set verbosity by explicit build/environment policy.

## Protect sensitive data

Never log tokens, passwords, authorization headers, cookies, private keys, payment data, personal content, or full sensitive request/response bodies. Redact fields before handing data to interceptors or crash reporting. Assume release/device logs can leave the device.

## HTTP and native logging

- Reuse existing interceptors and platform sinks.
- Enable verbose network logging only in approved non-production environments.
- Do not add a native MethodChannel solely for logging unless repository requirements justify and test it.
- Preserve cancellation and original stack traces through error reporting.

## Review checklist

- [ ] Existing logger is reused.
- [ ] No committed ad hoc print debugging.
- [ ] Sensitive values are absent or redacted.
- [ ] Unexpected errors retain stack traces.
- [ ] The same failure is not logged redundantly across layers.
- [ ] Verbose logs are disabled by explicit production policy.
