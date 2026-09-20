---
name: flutter-compose-ui-widgets
description: Compose or refactor Flutter screens and reusable widgets using the repository's existing App* design system, semantic colors and typography, accessible interactions, constraint-aware layout, and responsibility-based decomposition. Use for UI implementation and widget structure; use responsive-layout for deliberate multi-size adaptation and fix-layout-issues for concrete constraint failures.
---

# Compose Flutter UI Widgets

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or component keys, following the owning production structure and using `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

Inspect the design system, nearby screens, asset pipeline, localization accessor, state-management pattern, and responsive conventions before implementation. Read:

- `references/feature-folder-structure.md` for placement and decomposition.
- `references/responsive-screenutil.md` for constraint-aware sizing and conditional legacy scaling.
- `references/widget-performance.md` for rebuild and lifecycle guidance.

## Consume the design system

- Prefer application-facing `App*` components and semantic tokens.
- Use nested semantic APIs such as `appColors.surface.card`, `appColors.text.primary`, and `appTypography.title.medium` when the repository exposes them.
- For Figma UI, read and follow [exact typography and color mapping](../../rules/figma-flutter-tokens.md), including variants, defaults, missing mappings, and opacity.
- Resolve Figma typography names through the semantic API before styling a `Text`: Body Text 1/Regular → `typography.body.text1`, Body Text 4/Regular → `typography.body.text4`, and Body Text 5/Regular → `typography.body.text5`. Do not duplicate those tokens with widget-level `fontSize`, `height`, `fontWeight`, or `letterSpacing`; extend `AppTypography` centrally when the getter is missing.
- Before formatting a model value in a widget, use its existing type extension. If the conversion is deterministic, repeated, or part of an API/storage contract, create or extend a tested shared extension first; do not inline `padLeft`, date/time interpolation, enum wire values, or a private widget formatter.
- Keep closed UI choices as the canonical domain/shared enum. Do not convert an enum to `String` for display/state convenience or create a second presentation enum; use a localized display extension at the UI boundary.
- Use `context.appColors`, `AppTypography.of(context)`, and a local `final l10n = AppLocalizations.of(context)!` in reactive UI so the consuming context subscribes to theme/locale changes.
- For non-reactive BLoC, service, controller, or callback code without a `BuildContext`, import `core/i18n/l10n.dart` and use the existing global `l10n` getter after the navigator is mounted. Never use that root-context getter inside widget `build`/`didChangeDependencies`.
- Use local context for BLoC/Provider, MediaQuery, LayoutBuilder, text scale, view insets, Navigator/GoRouter, and subtree overrides.
- Do not introduce `AppTextStyles`, ScreenUtil, a fixed design canvas, or a second token hierarchy when the repository uses another convention.

## Compose by responsibility

- Keep pages focused on composition, route inputs, and provider/listener boundaries.
- Extract cohesive visual sections or reusable components when complexity or reuse warrants it.
- Pass feature data and callbacks explicitly into reusable presentation widgets.
- Keep business calculations out of widgets.
- Keep trivial private widgets near their only consumer when no explicit or established pattern requires a separate file. Public visibility alone does not require a new file.

### Preserve the component pattern

- Inspect the nearest sibling components and any user-provided target tree before
  implementation; use them as the file-organization contract.
- For a component with a root widget, a closed set such as an enum, extensions,
  and multiple visual pieces, keep the root file as the composition entry point
  and split the named responsibilities into the requested sibling files or
  `widgets/` folder.
- Do not collapse an explicit multi-file structure into one file, even when the
  resulting code would be shorter.
- Avoid speculative folders and one-file-per-trivial-helper decomposition when
  no ownership, reuse, testability, or repository-pattern boundary supports it.

## Build accessible, adaptive UI

- Use semantic controls and labels, sufficient tap targets, focus/keyboard behavior, and readable contrast.
- Test text scaling, long localization, keyboard/view insets, safe areas, orientation, and relevant device widths.
- Choose layout from parent constraints and content behavior rather than scaling every number from one artboard.
- Use lazy builders for large collections and preserve stable keys where identity matters.

## Verify

Format and analyze, then test primary states, interactions, accessibility semantics, text scaling, narrow/wide constraints, loading/empty/error states, and theme/localization variants. Add a preview only when the current Flutter/tooling setup supports it; keep widget tests authoritative.
