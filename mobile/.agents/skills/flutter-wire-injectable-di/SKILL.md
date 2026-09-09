---
name: flutter-wire-injectable-di
description: Register and review Flutter dependencies in a repository that already uses get_it with injectable, including modules, interface bindings, environments, code generation, and composition-root resolution. Use when adding injectable annotations or registrations; distinguish DI registration lifetime from BlocProvider, route, flow, and app ownership.
---

# Wire get_it and injectable

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

Read `references/injectable-di-pattern.md` before editing DI configuration.

## Inspect first

Confirm installed get_it/injectable versions, generated configuration, environment names, initialization order, testing overrides, and neighboring annotations. Do not introduce get_it/injectable into a repository using another DI mechanism unless the user requests migration.

## Apply boundaries

- Register dependencies at a composition root, never opportunistically inside feature widgets or event handlers.
- Bind abstractions to implementations only at real boundaries.
- Use constructor injection for feature code.
- Put third-party SDK/client factories in modules when annotations cannot be placed on their classes.
- Keep feature registration close to its ownership while preserving the repository's established injectable layout.
- Never edit generated DI output manually.

Registration lifetime and UI ownership are different decisions. An injectable factory may be created at a route boundary; a lazy singleton may still be exposed through an app-level provider. Decide BLoC lifetime from the workflow, then resolve it exactly once at the route, flow, or app composition boundary.

## Generate and verify

After annotation or module changes, run the repository's pinned generator command, typically:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Use the repository's FVM/version-manager prefix when present. Inspect generated diffs, initialize dependencies before use, and run focused resolution/lifecycle tests. Do not add or commit generated output contrary to repository policy.
