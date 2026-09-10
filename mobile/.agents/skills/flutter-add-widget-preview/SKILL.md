---
name: flutter-add-widget-preview
description: Add isolated interactive Flutter Widget Previewer entries for a component or screen state, including theme/localization wrappers and representative variants. Use when the repository's Flutter SDK supports widget previews and rapid visual iteration is useful; on Flutter 3.44.x treat preview tooling as pre-stable and keep widget tests as the reliable fallback.
---

# Add a Flutter Widget Preview

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

## Check support first

1. Confirm the repository's pinned Flutter SDK and run the SDK's preview help command before assuming annotation or CLI APIs.
2. Inspect existing preview files and project conventions.
3. On Flutter 3.44.x, treat Widget Previewer APIs/tooling as pre-stable: keep the change small, expect version-specific syntax, and do not make previews a CI correctness gate.
4. If the SDK, platform dependency, or repository cannot support previews, add or improve a widget test instead.

## Build a representative preview

- Import the SDK preview library supported by the pinned version.
- Use a valid public/top-level/static preview target accepted by that version.
- Provide deterministic sample data and callbacks.
- Wrap the widget with the same minimum theme, localization, directionality, and inherited dependencies it needs.
- Fake native/plugin boundaries because the previewer runs in a web-style isolated environment and may not support `dart:io`, FFI, MethodChannel, or platform views.
- Give unconstrained widgets an explicit preview size.
- Add a small set of useful variants: light/dark, loading/content/error, narrow/wide, or locale/text-scale cases relevant to the component.
- Avoid live network, storage, time, randomness, and global service-locator dependencies.

Use custom preview annotations or multi-preview helpers only after repeated configuration demonstrates value. Match exact APIs to the installed SDK; do not copy examples from a newer stable release blindly.

## Verify

1. Start the previewer using the command supported by the pinned SDK.
2. Confirm discovery and rendering without console errors.
3. Check representative theme, locale, state, and constraint variants.
4. Run the component's widget tests; previews supplement tests and do not replace assertions.
