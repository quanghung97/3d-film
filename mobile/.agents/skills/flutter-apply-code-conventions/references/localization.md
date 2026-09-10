# Localization Convention Reference

- Reuse the repository's generated localization class and ARB location; do not introduce a second mechanism.
- On Flutter 3.44.x gen_l10n, import generated source from the application package, not `package:flutter_gen/gen_l10n/...`.
- Do not use `synthetic-package: true`.
- Localize visible copy, semantic/accessibility labels, validation messages, dialogs, and empty/error states.
- Keep protocol values, JSON keys, logs, analytics identifiers, and debug-only diagnostics unlocalized.
- Use ICU placeholders, plurals, and selects rather than Dart interpolation or locale-code ternaries.
- Update all maintained locale files or the repository's untranslated-message workflow.

In reactive UI, use a local alias from the consuming widget context, following generated nullability:

```dart
final l10n = AppLocalizations.of(context)!;
```

For BLoC, services, controllers, and callbacks without a `BuildContext`, import
`core/i18n/l10n.dart` and use the existing global `l10n` getter. It resolves
through `rootNavigatorKey.currentCtx` and is valid only after the navigator is
mounted. Do not use it inside `build`/`didChangeDependencies`: root-context
lookups do not subscribe the consuming widget to locale changes, subtree
overrides, or widget-test localization.

## Review checklist

- [ ] User-facing strings use the established generated accessor.
- [ ] Placeholders/plurals/selects are represented in ARB.
- [ ] No obsolete synthetic-package import/config remains.
- [ ] Non-user-facing protocol strings remain literals.
- [ ] Reactive localized UI subscribes through its own local context.
