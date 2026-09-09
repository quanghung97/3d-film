# Localization Convention Reference

- Reuse the repository's generated localization class and ARB location; do not introduce a second mechanism.
- On Flutter 3.44.x gen_l10n, import generated source from the application package, not `package:flutter_gen/gen_l10n/...`.
- Do not use `synthetic-package: true`.
- Localize visible copy, semantic/accessibility labels, validation messages, dialogs, and empty/error states.
- Keep protocol values, JSON keys, logs, analytics identifiers, and debug-only diagnostics unlocalized.
- Use ICU placeholders, plurals, and selects rather than Dart interpolation or locale-code ternaries.
- Update all maintained locale files or the repository's untranslated-message workflow.

Use `AppLocalizations.of(context)` from the consuming widget in reactive UI, following generated nullability. Root-context getters do not subscribe that widget to locale changes; use local context for runtime switching, subtree overrides, and tests.

## Review checklist

- [ ] User-facing strings use the established generated accessor.
- [ ] Placeholders/plurals/selects are represented in ARB.
- [ ] No obsolete synthetic-package import/config remains.
- [ ] Non-user-facing protocol strings remain literals.
- [ ] Reactive localized UI subscribes through its own local context.
