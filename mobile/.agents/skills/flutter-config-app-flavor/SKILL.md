---
name: flutter-config-app-flavor
description: Add or maintain Flutter app flavors and environment-specific public configuration across Dart, Android, iOS, and CI while keeping secrets out of the application bundle. Use when creating dev/staging/prod-style variants, entry points, bundle/application identifiers, build configurations, or environment selection; do not use flavors as secret storage.
---

# Configure Flutter App Flavors

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

## Inspect before changing native projects

1. Read repository instructions, Flutter entry points, current `--dart-define` usage, native flavors/schemes, CI commands, signing, Firebase files, and environment loaders.
2. Enumerate existing variants and their application IDs, bundle IDs, display names, icons, services, and public endpoints.
3. Preserve current names and identifiers. Do not invent app identity, environments, or product policy.
4. Prefer the smallest mechanism that meets the request; do not add a flavor matrix when compile-time defines are sufficient.

## Separate public configuration from secrets

Treat values included in a Flutter build as public. Base URLs, feature defaults, analytics environment names, and non-secret identifiers may be compile-time configuration.

Never bundle API secrets, private keys, service-account credentials, personal access tokens, signing material, or privileged backend credentials. Do not declare `.env`, `.env.dev`, or `.env.<flavor>` directly under Flutter `assets:` when it can contain secrets.

The Figma workflow uses `<repo-root>/mobile/.env.dev` for `FIGMA_API_KEY`. Keep that file Git-ignored and tooling-only; never expose it to Dart or bundle it in the app.

Use CI secret storage, local ignored files consumed only by build tooling, native secure configuration, or a backend as appropriate. If the app needs a value at runtime, assume users can extract it from the binary.

## Choose a configuration mechanism

- Use `--dart-define` or `--dart-define-from-file` for compile-time public Dart configuration.
- Use separate Dart entry points only when bootstrap behavior or dependency wiring materially differs.
- Use Android product flavors and iOS schemes/configurations when application identity, signing, native resources, services, or store distribution differ.
- Use runtime remote config for server-controlled behavior, not embedded secrets.

Model configuration as an immutable typed object and validate required values at startup with safe error messages that never print secrets.

```dart
enum AppEnvironment { development, staging, production }

final class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  final AppEnvironment environment;
  final Uri apiBaseUrl;
}
```

## Update Android and iOS carefully

- On Android, reuse the existing Gradle style and define only needed flavor dimensions, suffixes, resources, service files, and signing selection.
- On iOS, keep schemes shared when CI needs them and map schemes to explicit build configurations and xcconfig files.
- Do not hand-edit generated Flutter files.
- Avoid broad native project rewrites; verify every target/configuration mapping after changes.
- Keep production signing and store identifiers unchanged unless explicitly authorized.

## Keep services aligned

Select environment-specific Firebase, deep-link, analytics, crash-reporting, push, and entitlement configuration through supported native/build mechanisms. Disable verbose or sensitive logging according to explicit environment policy, not assumed flavor names.

## Verify

For each affected variant:

- build with the documented command;
- confirm display name, ID, icon, endpoint, deep links, service files, and signing selection;
- confirm missing config fails clearly;
- inspect assets/build inputs to ensure no secret-bearing env file is bundled;
- update CI and developer commands without hardcoding machine-specific paths.
