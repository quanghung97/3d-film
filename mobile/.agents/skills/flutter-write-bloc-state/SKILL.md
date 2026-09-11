---
name: flutter-write-bloc-state
description: Design, implement, or review Flutter BLoC/Cubit state, events, concurrency, UI listeners/builders, and provider lifetime in repositories that use flutter_bloc. Use when defining state ownership, handling async workflows, preventing event races or rebuild issues, mapping typed failures to UI state, or scoping a controller to a route, multi-route flow, or app lifetime.
---

# Write BLoC State

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

Inspect neighboring BLoCs, installed flutter_bloc/bloc versions, state modeling, error types, DI, routing, and tests before writing code. Read:

- `references/bloc-patterns.md` for responsibility, events, concurrency, UI access, and lifetime.
- `references/error-to-ui-state.md` for async state and failure presentation.

## Core rules

- Define BLoCs by cohesive responsibility and state ownership, not one per screen.
- Share a BLoC across screens only when they form one workflow and need the same transient state.
- Split controllers when dependencies, lifetime, event frequency, or failure behavior differ.
- Keep ephemeral visual state local unless it must survive/replay or coordinate business behavior.
- Inject dependencies through constructors. Never resolve services inside handlers.
- Keep DTOs and transport exceptions out of BLoC state.
- Keep closed business values typed in BLoC events and state with the canonical domain/shared enum. Never downgrade an enum to `String` for UI convenience, compare raw literals, or define a presentation-only duplicate when the value crosses a repository/API boundary.
- Use Freezed, Equatable, sealed classes, or plain immutable Dart according to the repository's existing convention.
- Prefer Cubit for simple command/state transitions; prefer BLoC when explicit events, concurrency semantics, or traceability add value.

Use `BlocBuilder` for render state, `BlocListener` for one-shot effects, `BlocConsumer` only when both belong at the same scope, and `BlocSelector` for a narrow comparable slice. Add `buildWhen` or `listenWhen` only when the default behavior is too broad and the predicate is demonstrably correct; they are optional filters, not mandatory boilerplate.

Provide state at the route/flow/app boundary that owns it and read it through local context inside widgets. Do not use a root navigator context or service locator to access route-scoped state.

## Finish

Test initial state, success/failure, rapid/repeated events, cancellation/restart behavior, stale response protection, one-shot effects, and disposal at the owning boundary. Format, analyze, and run focused BLoC/widget/router tests.
