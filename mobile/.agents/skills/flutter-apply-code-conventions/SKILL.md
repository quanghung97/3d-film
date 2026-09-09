---
name: flutter-apply-code-conventions
description: Apply or review cross-cutting Flutter conventions for imports, logging, date/time/number formatting, localization, reuse, design tokens, and generated code. Use when a change spans these concerns or when removing hardcoded strings, ad hoc formatting/logging, duplicated helpers, or inconsistent imports; inspect and follow repository conventions instead of imposing package-specific policy.
---

# Apply Flutter Code Conventions

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

Inspect repository instructions, analyzer rules, neighboring files, shared utilities, design-system APIs, localization generation, logging abstraction, and asset generation before editing. Do not introduce a new logger, formatter, barrel policy, localization accessor, asset generator, or state convention when the repository already has one.

Read the matching references:

- `references/import-conventions.md` for imports and layer boundaries.
- `references/logging.md` for safe, structured diagnostics.
- `references/date-time-formatting.md` for wire versus localized display values.
- `references/localization.md` for user-facing copy.
- `references/reusability-dry.md` for pragmatic extraction and App* tokens.

## Follow pattern-based file organization

When a component or feature has multiple named responsibilities, follow the
repository's existing decomposition pattern and any explicit target tree from
the user. Keep the root file focused on the public composition API, and place
distinct enums/models/extensions and cohesive subwidgets in their named
neighboring files or `widgets/` folder.

- Inspect the nearest sibling components before choosing file boundaries.
- Treat an explicit target structure as part of the acceptance criteria; do not
  flatten it into one file to save lines.
- Preserve the root import/export API where callers depend on it, and update
  callers and production-mirroring tests when files move.
- Do not split trivial one-use helpers or create speculative layers when the
  repository pattern does not call for it. Minimum code means the minimum
  coherent structure, not one file by default.

## Cross-cutting decisions

- Prefer explicit, analyzer-compliant imports that preserve architectural boundaries.
- Route diagnostics through the existing logging abstraction; never expose secrets or use committed `print` debugging.
- Centralize repeated wire formats and use locale-aware APIs for display formats.
- Localize all user-facing copy, including errors and accessibility labels.
- Consume the established `AppColors`, `AppTypography`, component, spacing, and asset APIs instead of creating feature-local aliases.
- Extract code when reuse or complexity is real; do not create abstractions for hypothetical reuse. When an established or requested pattern decomposes a component, honor that pattern instead of keeping every responsibility in one file.
- Represent closed business sets with enums, sealed types, or value objects rather than magic strings across layers.
- Never edit generated code manually.

Use this repository's local `context.appColors`, `AppTypography.of(context)`, and a local `final l10n = AppLocalizations.of(context)!` in reactive UI. For BLoC, services, controllers, and callbacks that do not have a consuming `BuildContext`, import `core/i18n/l10n.dart` and use the existing global `l10n` getter. That getter resolves through `rootNavigatorKey.currentCtx` and must only be read after the navigator is mounted. Do not use the global getter inside `build`/`didChangeDependencies`: a root-context lookup does not register the consuming widget as an inherited dependency, so local context is required for locale changes, subtree overrides, and widget tests. Use local context for BLoC/Provider, MediaQuery/LayoutBuilder, Navigator/GoRouter, and subtree overrides.

## Review

Report concrete violations with file and line, distinguishing mandatory repository policy from optional improvement. Format, analyze, and run the narrowest tests affected by convention changes.
