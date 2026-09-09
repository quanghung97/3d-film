---
name: flutter-add-widget-test
description: Add or revise a Flutter widget test with WidgetTester for component rendering, interaction, accessibility, navigation effects, and controlled BLoC/Provider states. Use for behavior inside test/ that does not require a real device or multi-component journey; mirror the production feature path and prefer deterministic bounded pumping.
---

# Add a Flutter Widget Test

Read [the mobile testing contract](../../rules/testing.md) first. Write the test and verify behavioral RED before implementing or fixing the widget. For a feature UI journey, also write/extend integration coverage before its UI. Tests are mandatory; no separate permission is needed.

## Inspect and scope

1. Read the production widget, its inherited dependencies, neighboring tests, test harnesses, and established mocking/faking libraries.
2. Place the test under a path mirroring production, for example `lib/presentation/profile/widgets/avatar.dart` -> `test/presentation/profile/widgets/avatar_test.dart`.
3. Test user-visible behavior and semantics, not private widget structure.
4. Reuse existing test helpers; do not add a mocking package for one test without approval.

## Pump the widget correctly

Wrap the widget under test from the test harness rather than embedding `MaterialApp` inside production widgets:

```dart
await tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: widgetUnderTest),
  ),
);
```

Add only required theme, localization, router, MediaQuery, and Provider/BLoC wrappers. Keep dependencies deterministic with fakes or controlled blocs.

## Interact and advance time deliberately

- Use `pump()` for one scheduled frame.
- Use `pump(duration)` for a known timer or animation interval.
- Use `pumpAndSettle()` only when all animations are expected to settle; avoid it for infinite animations, polling, or uncontrolled streams.
- Prefer a bounded helper that pumps until a known condition with a timeout for asynchronous UI.
- Use `ensureVisible` or `scrollUntilVisible` before interacting with lazy content.
- Always use `find.byKey` with the feature utility from `lib/presentation/<feature_name>/keys/<feature_name>_key.dart`. Add the corresponding production keys as part of implementation. Select by key, then assert text/semantics; never fall back to text/type/index selectors.
- Pass an explicit keyed scrollable to `scrollUntilVisible`; materialize lazy content before asserting it.

## Cover meaningful behavior

Assert initial rendering, enabled/disabled states, input and callbacks, loading/content/empty/error states, one-shot feedback, focus/keyboard behavior, semantics, localization, text scaling, and critical narrow/wide constraints as applicable. For BLoC UI, control emitted states and assert rendering/intent dispatch rather than retesting repository logic.

## Assert keyed behavior

```dart
final submit = find.byKey(LoginKey.submitButton);
expect(submit, findsOneWidget);
await tester.tap(submit);
await tester.pump();
final error = find.byKey(LoginKey.errorMessage);
expect(error, findsOneWidget);
expect(tester.widget<Text>(error).data, expectedLocalizedError);
```

Import the same `LoginKey` utility used by production and arrange a deterministic validation scenario before this fragment. Key existence alone is not a behavior assertion.

## Verify

Run the single test file first, then the relevant feature suite. Format and analyze. Remove arbitrary sleeps, broad `pumpAndSettle` calls, fragile descendant chains, and assertions tied to implementation-only widget counts.
