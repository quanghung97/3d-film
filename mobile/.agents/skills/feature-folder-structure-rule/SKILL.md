---
name: feature-folder-structure-rule
description: Apply Lifelight's screen-owned Flutter file structure when adding screens, extracting visual sections, adding models or enums, or changing component responsibilities. Inspect the nearest screen, keep screen-specific widgets beside their screen, use feature-shared and cross-feature locations deliberately, and mirror production ownership in tests.
---

# Lifelight Screen Ownership

Read [repository context](../../rules/repository-context.md) and
[the structure reference](../flutter-compose-ui-widgets/references/feature-folder-structure.md).
Use this alongside `flutter-compose-ui-widgets`; load
`flutter-apply-architecture-best-practices` only for cross-feature/layer changes.

## Before writing files

Inspect the nearest representative screen and the requested target tree. Record
where the page, screen-only widgets, shared widgets, data/enums/extensions, state,
keys, and tests belong. Do not create empty folders for absent responsibilities.

For new screens:

```text
lib/presentation/<feature>/
├── <screen_name>/
│   ├── <screen_name>_page.dart
│   ├── <screen_name>_<role>.dart       # model/enum/extension when needed
│   └── widgets/
│       └── <screen_name>_<section>.dart
├── shared/widgets/                   # used by 2+ screens in this feature
└── keys/<feature>_key.dart            # existing feature key owner
```

- Screen-specific visual sections belong in that screen's `widgets/`, not a
  feature-wide `widgets/` bucket. Existing step folders such as
  `onboarding/address/widgets/` already establish screen ownership.
- Existing `_screen.dart` or onboarding-step entrypoints may retain their public
  filename/API; do not rename all consumers solely to change a suffix.
  If a touched legacy screen is flat, move its affected screen-only sections
  into a screen-owned folder and update imports/tests as a coherent change.
  Preserve unrelated screens and shared widgets.
- Feature-shared widgets need at least two actual screen consumers and go in
  `<feature>/shared/widgets/`; cross-feature widgets go in `lib/common/widgets/`.
  Keep established shared import surfaces compatible when moving ownership.
- A root screen file composes the screen and state/route boundaries. A cohesive
  artwork, copy, footer, form, or loading section with its own layout belongs in
  `widgets/`, even if it has one caller. Distinct reusable/testable models,
  enums, and extensions get focused named files rather than being buried in the page.
- A trivial private helper with no separate layout or ownership can remain local.
  Do not turn every expression into a new file, create speculative layers, move
  domain/data types into presentation, or add an app-wide key catalog.
- Keep the existing feature key utility rather than creating duplicate strings
  after a move. Tests mirror the actual owning production paths.

## Verify

Review the final file tree and imports against these ownership decisions. Run
format/analyze and affected widget/integration checks after runtime moves. A
screenshot does not verify file structure, and `minimum code` is not permission
to flatten a screen with multiple cohesive responsibilities. Skill-only wording
changes use [skill verification](../../rules/skill-verification.md), not an
unrelated application rebuild.
