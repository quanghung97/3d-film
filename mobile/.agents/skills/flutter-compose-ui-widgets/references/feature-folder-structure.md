# Feature UI Ownership

Apply the local [feature-folder-structure-rule](../../feature-folder-structure-rule/SKILL.md).
The application remains layer-first (`presentation`, `domain`, `data`, `core`,
`common`, `shared`); screen-owned folders live inside the presentation feature.
Do not introduce `lib/features/` or migrate unrelated layers.

```text
lib/presentation/<feature>/
├── <screen_name>/
│   ├── <screen_name>_page.dart          # new screen entrypoint
│   ├── <screen_name>_<role>.dart        # model/enum/extension when needed
│   └── widgets/
│       └── <screen_name>_<section>.dart
├── shared/widgets/                    # actual reuse by 2+ screens
├── keys/<feature>_key.dart             # reuse the existing key owner
└── bloc/ or cubit/                     # screen/flow scope per actual ownership
```

- A page composes route inputs, providers/listeners and visual sections. Cohesive
  artwork, copy, footer, form and loading sections live in the screen's `widgets/`,
  not inside one long page file or a feature-wide bucket just because used once.
- Existing screen/step entrypoints can keep `_screen.dart` or established names.
  An explicit user target tree takes precedence. Do not rename working route APIs
  or move untouched screens only to match a suffix.
- Inspect sibling patterns before choosing paths. Existing onboarding step folders
  with their own `widgets/` already express screen ownership. When a touched legacy
  screen lacks that ownership, extract only its affected cohesive sections and
  update imports/tests together.
- Feature-shared UI goes in `<feature>/shared/widgets/`; cross-feature UI stays in
  `lib/common/widgets/`. Do not promote one-screen widgets to common or move
  existing shared consumers incidentally.
- Models/enums/extensions with a distinct role get named sibling files. Keep
  business calculations out of widgets and domain/data contracts in their layers.
- Trivial helpers without independent layout/responsibility may remain local.
  Do not create empty folder trees, speculative layers or one file per expression.
- Reusable widgets accept data/callbacks; composition connects feature state.
  Keep state at the route/flow boundary that owns its lifetime.

Mirror real production ownership under `test/`. Reuse the existing production
feature key utility and forward keys to actionable/asserted widgets as required
by [mobile testing policy](../../../rules/testing.md). Review file ownership and
imports explicitly; passing tests or screenshots do not prove structure compliance.
