# Mobile test-first and widget key contract

This project requires automated tests for mobile behavior changes. Read this policy before implementing UI, debugging a behavior regression, or writing widget/integration tests. It applies to Figma implementation as well. Analysis, previews, screenshots, goldens, and manual checks supplement behavioral tests; they do not replace them.

## Test before UI

1. Define the acceptance behavior, controlled fixtures, and feature key utility first.
2. Write widget tests for rendering, interactions, validation, loading/error/empty/success states and relevant layout regressions. Write or extend integration tests for the affected feature journey before implementing its UI. Component-only changes use focused widget tests and exercise the changed component in the owning journey rather than creating a duplicate journey for every widget. Add unit/BLoC/data tests first when logic changes.
3. Run the focused tests and record RED: an assertion must fail because the requested behavior is absent or broken. Missing imports, compilation errors, credentials, device failures, and timeouts from broken infrastructure are not behavioral RED. Minimal declarations/key constants or an inert widget shell may establish a runnable harness; do not implement the behavior to obtain RED.
4. Implement the smallest behavior that passes, with keys on every widget targeted by tests. Re-run focused tests to GREEN, then refactor and verify affected suites.
5. Report actual commands and outcomes for RED and GREEN. Do not delete pre-existing/user code to stage RED; when implementation already exists, reproduce the bug or verify the regression test with a safe, temporary reversal of only your fix.

Tests are required work, not an optional deliverable requiring separate permission. An unavailable emulator/device does not prohibit authoring integration tests: write the journey first, run available widget tests, and record the exact integration command and missing prerequisite. Implement after meaningful widget RED, but keep integration execution explicitly unverified until a device/CI run succeeds. Never turn an infrastructure failure into a passing or skipped acceptance result.

## One key utility per feature

The canonical path is `lib/presentation/<feature_name>/keys/<feature_name>_key.dart`, for example `lib/presentation/login/keys/login_key.dart`. Keep all of that feature's widget test keys in this single production utility file. Both widgets and tests import it. Do not create an application-wide catalog, test-only duplicate strings, or separate key files per screen within one feature.

```dart
// lib/presentation/login/keys/login_key.dart
import 'package:flutter/foundation.dart';

abstract final class LoginKey {
  static const emailField = ValueKey<String>('login.emailField');
  static const submitButton = ValueKey<String>('login.submitButton');
  static const errorMessage = ValueKey<String>('login.errorMessage');
  static const accountList = ValueKey<String>('login.accountList');

  static ValueKey<String> accountItem(String accountId) =>
      ValueKey<String>('login.accountItem.$accountId');
}
```

- Use `find.byKey(FeatureKey.member)` for every Flutter widget lookup in widget and integration tests, including scrolling targets and outcome assertions. Do not use text, type, icon, predicate, index, or descendant chains as alternative selectors. Select by key, then assert text, enabled state, semantics, or other public behavior on that selected widget.
- Put the key on the actual actionable/asserted widget: the field for `enterText`, button for tapping, text for copy assertions, scrollable for scrolling. A keyed ancestor does not identify all of its children.
- Keys must stay stable across localization, theme, rebuilds, and layout changes. Use semantic names and stable item IDs, never translated text, list positions, random values, `UniqueKey`, secrets, or personally identifying data.
- Ensure each target is unambiguous in the mounted tree. Distinguish repeated instances by stable role/ID; do not reuse a static key across repeated visible rows or hide collisions with `.first`/`.at()`.
- Shared widgets accept `super.key` and, when internal controls need independent targeting, explicit key parameters. The owning feature supplies these keys without shared components importing feature utilities. Do not attach the same key to both the outer custom widget and its inner control.
- Reserve `GlobalKey` for actual state/navigation/form access, not test selectors. Flutter keys do not replace accessibility labels or semantics; verify accessibility separately using the keyed element.
- Native system dialogs are outside Flutter's widget tree. Use the existing native testing tool's selectors for those surfaces and keep Flutter lookups key-based.

## Verification commands

Run from the Flutter package root using its pinned SDK launcher. Resolve placeholders to actual paths/device IDs, and include the project's real flavor and compile-time defines when required:

```bash
flutter test test/presentation/<feature_name>/<focused_test>_test.dart
flutter test test/presentation/<feature_name>/
flutter analyze
flutter test
flutter test integration_test/<feature_name>/<journey>_test.dart -d <device-id>
```

Devices and builds for device runs, `flutter run`, and installs:

- Reuse an existing simulator, emulator or connected device. List them with `flutter devices` / `xcrun simctl list devices available`, and boot a shutdown one when needed. Never create a new simulator or emulator (`xcrun simctl create`, `avdmanager create avd`, Xcode/Android Studio device creation) for testing.
- Keep one build per target. Rebuild into the default build output and install over the existing app (same bundle/application ID and flavor), so each build replaces the previous one. Do not keep extra copies of build artifacts, alternative output directories, renamed or duplicated bundles, or parallel installs of the same app.
- Do not start a second build for the same device while one is running; wait for it or stop it first.

Test directories otherwise mirror actual production ownership; do not migrate unrelated tests just to follow an illustrative path. `flutter test` alone does not establish that device integration tests passed. Use deterministic external fakes, bounded pumping, and cleanup. For lazy lists, pass a keyed scrollable explicitly to scrolling helpers. Check both behavior and unique key matches, not merely existence of a keyed container.

## References

Flutter documents [key-based finders](https://docs.flutter.dev/cookbook/testing/widget/finders) and [integration testing](https://docs.flutter.dev/testing/integration-tests). Requiring keys for all Flutter selectors and the feature utility path are project conventions, stricter than Flutter's general examples.
