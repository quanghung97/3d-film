---
name: flutter-add-widget-test
description: Add or revise a Flutter widget test with WidgetTester for component rendering, interaction, accessibility, navigation effects, and controlled BLoC/Provider states. Use for behavior inside test/ that does not require a real device or multi-component journey; mirror the production feature path and prefer deterministic bounded pumping.
---

# Add a Flutter Widget Test

## Inspect and scope

1. Read the production widget, its inherited dependencies, neighboring tests, test harnesses, and established mocking/faking libraries.
2. Place the test under a path mirroring production, for example `lib/features/profile/presentation/widgets/avatar.dart` -> `test/features/profile/presentation/widgets/avatar_test.dart`.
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
- Prefer semantic text, role/type, and stable keys in that order; add production keys only for durable test contracts that cannot be found robustly otherwise.

## Cover meaningful behavior

Assert initial rendering, enabled/disabled states, input and callbacks, loading/content/empty/error states, one-shot feedback, focus/keyboard behavior, semantics, localization, text scaling, and critical narrow/wide constraints as applicable. For BLoC UI, control emitted states and assert rendering/intent dispatch rather than retesting repository logic.

## Verify

Run the single test file first, then the relevant feature suite. Format and analyze. Remove arbitrary sleeps, broad `pumpAndSettle` calls, fragile descendant chains, and assertions tied to implementation-only widget counts.
