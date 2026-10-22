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

## Mandatory local UI companions

For UI dimensions/animated geometry, apply
[responsive-screenutil-rule](../responsive-screenutil-rule/SKILL.md) and
[flutter-build-responsive-layout](../flutter-build-responsive-layout/SKILL.md).
For screens/section ownership, apply
[feature-folder-structure-rule](../feature-folder-structure-rule/SKILL.md).
Read the local canonical skills, not generic same-name examples using stale APIs.
Review changed expressions/file paths for compliance; `skill loaded` is not evidence.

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
- Screen-only cohesive visual sections belong in the owning screen's `widgets/`,
  even with one caller; feature-shared and cross-feature UI have distinct owners.
  Keep trivial helpers local and do not create speculative layers. Minimum code
  means the minimum coherent structure, not one file by default.

## Cross-cutting decisions

- Prefer explicit, analyzer-compliant imports that preserve architectural boundaries.
- Route diagnostics through the existing logging abstraction; never expose secrets or use committed `print` debugging.
- Centralize repeated wire formats and use locale-aware APIs for display formats.
- Before writing a private formatter, normalizer, or repeated conversion, search `lib/shared/extensions/` and neighboring helpers. If the transformation is deterministic, reused, or part of a wire contract, proactively add or extend a type-specific extension under `shared/extensions/`, cover it with focused tests, and call that extension from the feature. Do not hide reusable date/time padding, wire formatting, or enum conversion inside a BLoC, widget, repository, or generic utility.
- Localize all user-facing copy, including errors and accessibility labels.
- Consume the established `AppColors`, `AppTypography`, component, spacing, and asset APIs instead of creating feature-local aliases.
- Treat typography tokens as semantic contracts. Map Figma labels directly to the matching `AppTypography` getter: Body Text 1/Regular to `typography.body.text1`, Body Text 4/Regular to `typography.body.text4`, and Body Text 5/Regular to `typography.body.text5` (and the equivalent title/label getters when the Figma token is in another family).
- Never recreate an existing typography token in a widget with `fontSize`, `height`, `fontWeight`, or `letterSpacing` inside `copyWith`. If a required token is missing, add it centrally to `AppTypography` and cover it with a typography test first. Widget-level `copyWith` may change contextual properties such as color; a new font family or text metric is a design-system change, not a local override.
- Extract code when reuse or complexity is real; do not create abstractions for hypothetical reuse. When an established or requested pattern decomposes a component, honor that pattern instead of keeping every responsibility in one file.
- Treat closed business sets as typed contracts across presentation, domain, and data: use one canonical enum (or sealed/value type) in BLoC state, entities, and DTO/request fields. `String` is reserved for free text or opaque values. Preserve the exact wire value with the established annotation/mapping convention; never convert a closed value to `String` for convenience or branch on string literals.
- Never edit generated code manually.

Use this repository's local `context.appColors`, `AppTypography.of(context)`, and a local `final l10n = AppLocalizations.of(context)!` in reactive UI. For BLoC, services, controllers, and callbacks that do not have a consuming `BuildContext`, import `core/i18n/l10n.dart` and use the existing global `l10n` getter. That getter resolves through `rootNavigatorKey.currentCtx` and must only be read after the navigator is mounted. Do not use the global getter inside `build`/`didChangeDependencies`: a root-context lookup does not register the consuming widget as an inherited dependency, so local context is required for locale changes, subtree overrides, and widget tests. Use local context for BLoC/Provider, MediaQuery/LayoutBuilder, Navigator/GoRouter, and subtree overrides.

## Review

Report concrete violations with file and line, distinguishing mandatory repository policy from optional improvement. Format, analyze, and run the narrowest tests affected by convention changes.
