# Mobile repository context

This file distinguishes current implementation from illustrative architecture in skills. Recheck paths and installed versions when the checkout changes. Preserve existing conventions unless the task explicitly changes them.

## Current layout and APIs

| Concern | Current source and usage |
| --- | --- |
| Feature presentation | `lib/presentation/<feature>/`; new screens own a screen folder and screen-only `widgets/`; existing `_screen.dart`/step entrypoints may retain their API. Feature-shared UI belongs in `shared/widgets/`; follow the local feature-folder-structure-rule |
| Feature test keys | `lib/presentation/<feature>/keys/<feature>_key.dart`: one utility file/class per feature, shared by widgets and tests; see [testing policy](testing.md) |
| Domain contracts/entities | `lib/domain/<feature>/`; follow neighboring contract placement |
| Data | `lib/data/<feature>/apis/`, `datasources/`, `models/`, `repositories/` |
| Shared widgets | `lib/common/widgets/`, scaffold in `lib/common/scaffold/` |
| Theme | `lib/core/theme/`: `context.appColors`, `context.textTheme` / `AppTypography.of(context)`, already-scaled `AppSpacing`/`AppRadius`; no `AppTextStyles` API |
| Responsive sizing | `flutter_screenutil_plus`, root `ScreenUtilPlusInit` in `lib/app/app.dart`, 390×844, minTextAdapt true, autoRebuild false; apply local responsive-screenutil-rule plus constraints, metric subscription and resize tests |
| Generated assets | `lib/gen/`; inspect generated asset API before use |
| Localization | ARB and generated sources in `lib/l10n/`, config in `l10n.yaml`; use `AppLocalizations.of(context)!` in reactive widgets with current nullable getter |
| Router | `lib/app/router/app_router.dart`, `buildAppRouter`, existing `rootNavigatorKey`; paths in `routes.dart` |
| DI | `lib/app/di/injection.dart`, existing `sl` container |
| Tests | Mirror actual production paths under `test/`; device journeys under `integration_test/` |

`AppNavigator`, `lib/core/navigation/app_navigator.dart`, a global `appTypography`, and a `lib/features/` tree are not current APIs/paths. Do not introduce them merely because a skill example uses them. `AppTypography` is not a `ThemeExtension`; use its existing `.of(context)` constructor.

The global `l10n` helper currently imports the router and reads its root context. This is an existing dependency issue, not permission to refactor unrelated app code. For new reactive UI, use the consuming widget's local context so locale/theme changes register the right inherited dependency. Do not spread the core-to-router dependency.

Existing models sometimes contain instance mapping methods. Prefer colocated extensions for new mappings per the data skill; migrate existing methods only when the task warrants it and callers/tests are updated.

## Toolchain and dependencies

- Inspect `pubspec.yaml`, `pubspec.lock`, `.dart_tool/package_config.json`, and any version-manager config. The reviewed checkout resolves Flutter 3.44.2 / Dart 3.12.2; this is evidence, not a future upgrade instruction.
- The project uses Flutter BLoC, GoRouter, get_it/injectable, Freezed 3, json_serializable, Retrofit/Dio, and `flutter_screenutil_plus`. Do not copy APIs from `flutter_screenutil` without checking the installed package.
- Freezed factory declarations use `abstract class` or `sealed class` as appropriate. Never edit generated parts.
- `bloc_concurrency`, `bloc_test`, mocking libraries, and SDK `integration_test` must be checked in dependencies before importing. Missing test setup is work to establish, not a reason to skip required mobile tests.
- Prefer the repository's working SDK/version-manager command. If a shell alias fails, resolve the installed SDK from project metadata or the version manager and use its binary; do not install or upgrade another SDK silently.
- Run commands from the directory containing `pubspec.yaml`. Standard commands are `flutter analyze`, `flutter test`, `flutter test integration_test/<flow>_test.dart -d <device-id>`, `flutter gen-l10n`, and `dart run build_runner build --delete-conflicting-outputs`, using the verified SDK prefix.

Do not read secret-bearing env contents to discover structure or report credentials. Keep Figma tooling credentials out of Flutter assets and Dart defines.
