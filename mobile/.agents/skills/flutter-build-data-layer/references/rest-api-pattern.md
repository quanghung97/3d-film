# REST API and Remote Data Source Reference

## Select the existing client stack

Inspect dependencies and neighboring features. Use Retrofit/Dio, `http`, generated clients, GraphQL, or another stack only when the repository already chose it or the user requests it. Do not introduce a second networking stack for convenience.

## Separate responsibilities

- Keep client construction, base URL, headers, authentication, timeouts, and interceptors in technical networking infrastructure.
- Keep endpoint declarations or remote data sources close to the owning feature.
- Keep repositories responsible for business-facing coordination and mapping, not raw request construction details.
- Pass cancellation, paging, and retry capabilities only when callers need them.
- Apply retry only to safe/idempotent operations or when the contract supports idempotency keys.

## Security and observability

- Never log authorization headers, tokens, passwords, payment data, or sensitive payloads.
- Preserve error causes and stack traces through translation.
- Configure logging through the repository's existing logger and environment policy.
- Keep secrets out of Flutter assets and source code.

## Retrofit/Dio when already installed

- Match annotations and return types to installed versions and the actual backend envelope.
- Do not mandate a factory such as `ApiException.fromDioException`; call only APIs that exist in the repository.
- Let one boundary translate Dio/client failures into the established app failure type.
- Run the pinned generator after annotation changes.

## Review checklist

- [ ] Existing networking stack is reused.
- [ ] Endpoint code is feature-owned and client setup is technical core.
- [ ] Timeouts, headers, and logging are not duplicated per repository.
- [ ] Retry semantics are safe.
- [ ] Sensitive data is not logged.
- [ ] Client-specific errors do not escape the data boundary.
