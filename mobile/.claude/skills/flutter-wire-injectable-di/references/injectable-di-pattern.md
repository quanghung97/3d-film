# Injectable DI Reference

## Choose annotations from ownership

- Use a factory for short-lived mutable objects such as route-owned BLoCs unless the repository establishes another pattern.
- Use lazy singletons for stateless/shared services that should have one app-container instance.
- Bind implementation to interface with installed-version-compatible injectable syntax.
- Use modules for Dio, clients, SDK instances, platform adapters, clocks, and other external constructors.
- Use named instances only when multiple objects of the same type are genuinely required; centralize names to avoid string drift.

Do not turn every class into a singleton. Mutable route state should not become globally shared merely because DI can hold it.

## Resolve at composition boundaries

- Resolve route-owned state in `BlocProvider(create: ...)` inside the route builder.
- Resolve flow-owned state above the participating child routes.
- Resolve app-owned state once during app composition.
- Inside widgets, read BLoCs/Providers from local context rather than calling the service locator.
- In tests, prefer container scopes or explicit overrides supported by the existing setup; reset only the test-owned container state.

## Initialization and generation

- Await asynchronous registrations before `runApp` when consumers require them.
- Keep environment selection explicit and typed where possible.
- Never edit generated `.config.dart` files.
- Run the pinned generator after annotations or modules change.
- Inspect output for unintended scope or binding changes.

## Review checklist

- [ ] Repository already uses get_it/injectable.
- [ ] Constructor injection is used in feature code.
- [ ] Interface bindings and lifetimes reflect ownership.
- [ ] Mutable route state is not accidentally singleton-scoped.
- [ ] Service locator calls stay at composition boundaries, not widgets/handlers.
- [ ] Generated output is current and unedited.
- [ ] Tests can override external dependencies deterministically.
