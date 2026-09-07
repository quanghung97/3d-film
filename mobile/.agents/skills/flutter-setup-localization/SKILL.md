---
name: flutter-setup-localization
description: Initialize or modernize Flutter localization for Flutter 3.44.x using flutter_localizations, intl, ARB files, source-tree gen_l10n output, MaterialApp delegates, locale-aware placeholders, plurals, and tests. Use when adding l10n, replacing obsolete synthetic package imports, or exposing the project's app-global l10n getter through the neutral root navigator context.
---

# Set Up Flutter Localization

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

Prefer the repository's established accessor. For app-global localization that cannot vary below the root navigator, a global getter may use neutral navigation infrastructure:

```dart
AppLocalizations get l10n =>
    AppLocalizations.of(AppNavigator.context);
```

Use local `BuildContext` when a subtree overrides locale/localizations, in tests with a local app wrapper, or whenever scope matters. Never use root context in domain/data code, before navigator mount, or as a service locator.

## Locale changes

- Store the selected locale in the repository's established app-level state and persistence mechanism.
- Pass `locale` to `MaterialApp.router`; do not rebuild an unrelated subtree manually.
- Support system locale fallback deliberately.
- Keep region/script variants when the product distinguishes them.

## Test and verify

- Run `flutter gen-l10n`, format handwritten code, and analyze.
- Test app startup for every supported locale.
- Test placeholders, plurals/selects, locale fallback, long translations, right-to-left layout when supported, and runtime locale switching.
- Search for obsolete `flutter_gen/gen_l10n` imports and `synthetic-package` configuration.
- Confirm generated output is handled according to repository source-control policy.
