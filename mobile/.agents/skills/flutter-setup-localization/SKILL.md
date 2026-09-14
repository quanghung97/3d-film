---
name: flutter-setup-localization
description: Use when initializing or updating Flutter localization, ARB messages, generated localization imports, locale switching, placeholders, plurals, or localized widget behavior in the mobile project.
---

# Set Up Flutter Localization

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

## Choose the affected mode

- Consuming existing localized messages in a new/changed screen: inspect the
  current accessor, key/placeholder contracts, semantics and reactive locale
  behavior. Reuse existing generated sources; run focused widget/locale checks.
  Setup, dependency changes and generation below do not apply when ARB,
  localization configuration and generated inputs are unchanged.
- Adding/changing ARB messages, placeholders, locales or generation configuration:
  follow the applicable authoring/generation steps below and verify generated
  consumers. Configure the application only when its wiring actually changes.

## Inspect first

1. Read the pinned Flutter version, `pubspec.yaml`, existing `l10n.yaml`, ARB files, generated imports, locale state, and app/router composition.
2. Preserve an existing localization framework unless the user requests migration.
3. For Flutter 3.44.x gen_l10n, generate source into the application tree. Do not use `synthetic-package: true` or import `package:flutter_gen/gen_l10n/...`.

## Add dependencies and generation

Ensure the project includes:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: any

flutter:
  generate: true
```

Respect repository dependency policy and pinned versions; do not change unrelated constraints.

Create or update `l10n.yaml` at the Flutter package root:

```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-dir: lib/l10n/generated
nullable-getter: false
```

Adapt filenames and class names to existing conventions. Omit options the project does not need. Never add `synthetic-package`.

Generate explicitly:

```bash
flutter gen-l10n
```

Use the repository's FVM/version-manager prefix when present. Never edit generated localization Dart manually.

## Configure the application

Import generated source from the app package path:

```dart
import 'package:app_name/l10n/generated/app_localizations.dart';
```

Configure the router-enabled app with generated delegates/locales:

```dart
MaterialApp.router(
  routerConfig: appRouter,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
);
```

Use explicit global delegates only when the generated class or installed Flutter version does not provide the convenience lists.

## Author ARB content

- Keep a template ARB and one file per supported locale.
- Add every new key to all maintained locales or follow the repository's documented untranslated-message workflow.
- Add descriptions for ambiguous copy and placeholders.
- Use ICU placeholders, plurals, and selects instead of string interpolation or language-code conditionals.
- Keep keys stable and semantic; do not encode visible English text into key names.
- Do not localize wire values, log messages, analytics identifiers, or protocol codes.

Example:

```json
{
  "greeting": "Hello {name}",
  "@greeting": {
    "description": "Greeting shown on the profile header",
    "placeholders": {
      "name": {"type": "String"}
    }
  },
  "itemCount": "{count, plural, =0{No items} =1{1 item} other{{count} items}}",
  "@itemCount": {
    "placeholders": {
      "count": {"type": "num"}
    }
  }
}
```

## Access localized values

Use `AppLocalizations.of(context)` from the consuming widget's local context in `build` or `didChangeDependencies`. Match nullability to the generated class (`!` is needed with the current default nullable getter; omit it when `nullable-getter: false` is configured).

The existing global `l10n` getter in `core/i18n/l10n.dart` uses
`rootNavigatorKey.currentCtx` and is the context-free API for BLoC, services,
controllers, and callbacks without a `BuildContext`. It is valid only after the
navigator is mounted. In reactive UI, use a local alias instead:

```dart
final l10n = AppLocalizations.of(context)!;
```

The root lookup is not a reactive subscription for the consuming widget:
[inherited lookups register the context used for the lookup](https://api.flutter.dev/flutter/widgets/BuildContext/dependOnInheritedWidgetOfExactType.html).
Use local context for UI, subtree overrides, tests, and runtime locale changes.
Keep domain/data state locale-independent and translate semantic outcomes in
presentation. Do not create additional global root-context accessors or read
`l10n` before the navigator is mounted.

## Locale changes

- Store the selected locale in the repository's established app-level state and persistence mechanism.
- Pass `locale` to `MaterialApp.router`; do not rebuild an unrelated subtree manually.
- Support system locale fallback deliberately.
- Keep region/script variants when the product distinguishes them.

## Test and verify

- When ARB/configuration/generation inputs change, run `flutter gen-l10n`; otherwise reuse current generated output. Format handwritten changes and analyze.
- Test app startup for every supported locale.
- Test placeholders, plurals/selects, locale fallback, long translations, right-to-left layout when supported, and runtime locale switching.
- Search for obsolete `flutter_gen/gen_l10n` imports and `synthetic-package` configuration.
- Confirm generated output is handled according to repository source-control policy.
