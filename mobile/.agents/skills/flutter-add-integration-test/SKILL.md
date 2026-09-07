---
name: flutter-add-integration-test
description: Add or revise Flutter integration_test coverage for a critical journey spanning multiple screens, routing, persistence, platform boundaries, or dependency composition on a device or emulator. Use for end-to-end app behavior, deterministic test bootstrapping, selective external fakes, stable UI contracts, and native-interaction decisions; use widget tests for isolated component behavior.
---

# Add a Flutter Integration Test

## Choose integration scope deliberately

Use `integration_test` for a small set of high-value journeys that cross meaningful boundaries. Do not duplicate every widget, BLoC, repository, or API test. Prefer a widget test when the behavior fits in an isolated harness.

Inspect the pinned Flutter version, existing integration entry points, app bootstrap, flavors, DI overrides, native services, CI devices, and test conventions before changing dependencies.

## Configure only required dependencies

Add `integration_test` from the Flutter SDK only if absent:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
```

Reuse existing `test`, `mocktail`, `mockito`, `bloc_test`, Patrol, or other libraries. Do not add them with `any` constraints by default. Do not call `enableFlutterDriverExtension()` for normal `integration_test`; use legacy driver wiring only when an existing CI/performance workflow explicitly requires it.

## Mirror production structure

Keep journey tests and helpers discoverable by feature:

```text
integration_test/
├── features/
│   └── checkout/
│       └── checkout_journey_test.dart
├── helpers/
└── app_smoke_test.dart
```

Keep feature-specific fixtures/fakes beside the feature's tests. Promote helpers to shared test support only after genuine reuse. Match the repository's existing test organization when it differs.

## Bootstrap deterministically

- Initialize `IntegrationTestWidgetsFlutterBinding` once per test file or existing suite convention.
- Reuse the real app composition when the test is meant to validate it.
- Provide an explicit test configuration/environment that cannot silently contact production systems.
- Override only external or nondeterministic boundaries involved in the journey: network, clock, randomness, push, payments, permissions, location, storage, MethodChannel, or SDKs.
- Do not force every internal class behind a new interface solely for integration testing. Introduce a boundary only when substitution is architecturally meaningful.
- Reset test-owned state between cases without resetting unrelated global state unpredictably.

Prefer deterministic fakes for journey scenarios and mocks only when verifying an interaction is itself important. Never mock domain value objects or duplicate lower-level business assertions.

## Use stable UI contracts sparingly

Prefer accessible text/semantics and stable widget roles. Add production `ValueKey`s when dynamic or localized elements cannot be found reliably.

- Name keys by stable user-facing semantics, not file/class/layout details.
- Use domain IDs for dynamic items when available; avoid indices.
- Define raw key strings once and reuse them from tests.
- Do not create one giant application-wide key catalog.

## Pump and wait predictably

- Prefer `pump()` or a known duration.
- Use `pumpAndSettle()` only when the app is expected to reach zero scheduled frames.
- For streams, polling, or persistent animations, pump in bounded increments until an explicit condition or timeout.
- Never use arbitrary sleeps.
- Scroll a keyed/known scrollable until the target is visible before interacting.

## Handle native behavior

Fake platform behavior when the journey tests Flutter orchestration rather than the operating-system UI. Use a native-capable tool already present in the repository only when the requirement is to interact with permission dialogs, platform pickers, WebViews, biometrics, or other native surfaces. Keep such tests separate because they are slower and more environment-sensitive.

## Write the journey

1. State the user-visible outcome in the test name.
2. Arrange explicit scenario data and test configuration.
3. Launch the app through the test bootstrap.
4. Interact through visible/semantic UI contracts.
5. Assert route, persisted, rendered, or externally observable outcomes.
6. Cover the critical failure/retry path only when it materially protects the journey.

Example skeleton:

```dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('user completes the primary flow', (tester) async {
    await pumpTestApplication(
      tester,
      scenario: TestScenario.ready(),
    );

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await pumpUntilFound(tester, find.text('Done'));

    expect(find.text('Done'), findsOneWidget);
  });
}
```

Localize or key selectors when visible text varies; do not hardcode credentials or secrets in fixtures.

## Run and stabilize

Use the repository's documented device/CI commands, commonly:

```bash
flutter test integration_test -d <device-id>
```

Run the single journey repeatedly, then the suite. Verify isolation, no production calls, bounded waits, meaningful failure output, and cleanup. Record platform prerequisites in existing repository documentation/configuration rather than adding extra documents to the skill.
