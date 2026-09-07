---
name: flutter-apply-architecture-best-practices
description: Define or review cross-feature Flutter architecture using feature-first Clean Architecture, technical core versus shared business boundaries, domain invariants, responsibility-based state ownership, dependency lifetimes, GoRouter composition, App* design-system layers, and production-mirroring tests. Use for structural decisions, new feature boundaries, major refactors, or architecture reviews; use specialized skills for isolated routing, data, UI, state, localization, DI, or test tasks.
---

# Flutter Architecture

Use this skill for structural decisions that cross files or layers. Preserve the repository's established packages and naming unless the user explicitly requests a migration.

## Inspect before designing

1. Read repository instructions and the nearest representative feature.
2. Inspect routing, DI, error handling, state management, localization, serialization, and design-system conventions.
3. Confirm the Flutter SDK and installed package versions from project files; target Flutter 3.44.x unless the repository pins another version.
4. Make the smallest coherent structural change. Do not create empty layers or speculative abstractions.
5. Never edit generated files manually; run the owning generator.

## Enforce dependency direction

Use feature-first Clean Architecture:

```text
presentation -> domain <- data
```

- Keep `domain` independent of Flutter, transport formats, storage implementations, and plugins.
- Let `data` implement domain contracts and translate external data and failures.
- Let `presentation` depend on domain-facing abstractions, not concrete data sources.
- Wire implementations only at composition roots such as app DI and route builders.
- Prefer focused interfaces at real boundaries; do not wrap every class in an interface.

Use this default structure, adapting it to existing code:

```text
lib/
├── app/
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── di/
│   └── router/
│       ├── app_router.dart
│       ├── routes.dart
│       ├── redirect.dart
│       └── route_groups/
├── core/                    # domain-agnostic technical capabilities
│   ├── design_system/
│   ├── errors/
│   ├── localization/
│   ├── navigation/
│   ├── network/
│   └── storage/
├── shared/                  # stable business concepts reused by features
│   ├── domain/
│   ├── data/
│   └── presentation/
└── features/
    └── profile/
        ├── domain/
        │   ├── entities/
        │   ├── value_objects/
        │   ├── repositories/
        │   └── use_cases/
        ├── data/
        │   ├── data_sources/
        │   ├── models/
        │   └── repositories/
        └── presentation/
            ├── bloc/
            ├── pages/
            └── widgets/
```

Create only directories the feature needs.

## Separate technical core from shared business code

- Put domain-agnostic infrastructure in `core/`: networking, storage primitives, analytics, navigation keys, generic failures, localization infrastructure, and the design system.
- Put genuinely cross-feature business concepts in `shared/`.
- Keep code inside its owning feature until a real second consumer exists.
- Never use `core`, `shared`, `common`, or `utils` as dumping grounds.

## Model business rules explicitly

- Use immutable entities for business identity and behavior.
- Use value objects when a primitive has meaning or invariants, such as a validated identifier, email address, date range, coordinates, money, or time-zone identifier.
- Enforce invariants at construction so invalid states cannot enter the domain.
- Return the project's typed `Result`, `Either`, or failure type from fallible domain boundaries.
- Do not leak HTTP, database, platform, or plugin exceptions into domain or presentation code.
- Define repository contracts around business operations, not endpoint names or database tables.

Create a use case only when it adds meaningful behavior: enforcing a rule, composing repositories, owning a transaction, coordinating a multi-step workflow, or providing reusable orchestration. Let a BLoC call a narrow repository contract directly for simple CRUD or pass-through reads.

## Keep mapping beside models

Let DTOs mirror wire formats and persistence models mirror storage formats. Do not expose either outside `data`.

Do not create a dedicated `mappers/` folder by default. Prefer a mapping extension in the DTO file when short or in an adjacent model-specific file under `data/models/` when longer:

```dart
extension UserDtoMapping on UserDto {
  User toEntity() => User(id: UserId(id), name: name);
}
```

Extract a mapper object only when mapping needs injected dependencies, substantial policy, or independently testable behavior. Never make `domain` import a DTO.

## Define BLoC boundaries by responsibility

- Create BLoCs or Cubits around cohesive state ownership and workflows, not mechanically one per screen.
- Share one controller across screens when they are stages of one flow with shared transient state.
- Split controllers when responsibilities have different lifetimes, dependencies, event rates, or failure behavior.
- Keep ephemeral widget state local when it is not business state.
- Inject dependencies through constructors; never resolve services inside event handlers.
- Model states so contradictory combinations are impossible or difficult.
- Apply `BlocSelector`, `buildWhen`, or `listenWhen` only when the selected scope or measured behavior warrants them.

## Align state lifetime with routes

Create feature BLoCs at the route or flow boundary that owns them:

```dart
GoRoute(
  path: Routes.profile,
  builder: (context, state) => BlocProvider(
    create: (_) => dependencies<ProfileBloc>()
      ..add(const ProfileEvent.started()),
    child: const ProfilePage(),
  ),
)
```

- Use route scope for one-route state.
- Use a shell or flow wrapper for state shared across related routes.
- Use app scope only for state that truly lives for the whole app.
- Let the provider that creates an instance dispose it.
- Use `BlocProvider.value` only for an existing instance owned elsewhere.
- Do not create route-owned BLoCs inside page `build()` methods.

## Keep GoRouter dependencies acyclic

Put the root navigator key in a neutral module:

```dart
// lib/core/navigation/app_navigator.dart
abstract final class AppNavigator {
  static final rootKey = GlobalKey<NavigatorState>();

  static BuildContext get context {
    final value = rootKey.currentContext;
    assert(value != null, 'Root navigator is not mounted.');
    return value!;
  }
}
```

Configure `GoRouter(navigatorKey: AppNavigator.rootKey, ...)`. Use `parentNavigatorKey: AppNavigator.rootKey` only for routes intentionally displayed above a nested navigator.

Never let `core` import `app_router.dart`. Let the router and global inherited-value accessors both depend on `core/navigation/app_navigator.dart`.

Keep router composition centralized, then split declarations into cohesive route groups as it grows. Keep paths/names centralized, redirects testable, and feature imports in route-group files.

## Use global inherited getters narrowly

Resolve app-global theme and localization values from the root navigator context when the application intentionally exposes these APIs:

```dart
AppColors get appColors =>
    Theme.of(AppNavigator.context).extension<AppColors>()!;

AppTypography get appTypography =>
    Theme.of(AppNavigator.context).extension<AppTypography>()!;

AppLocalizations get l10n =>
    AppLocalizations.of(AppNavigator.context)!;
```

Use these getters only for inherited values guaranteed to be app-global and identical below the root navigator. Use the widget's local `BuildContext` for:

- BLoC, Provider, and feature-local inherited state;
- `MediaQuery`, `LayoutBuilder`, orientation, text scaling, and view insets;
- `Navigator`, GoRouter navigation, dialogs, sheets, and nested navigators;
- subtree theme or localization overrides.

Never use `AppNavigator.context` from domain/data code, before mount, in background isolates, or as a general service locator.

## Layer the App* design system

Expose application-facing APIs with `App*` names such as `AppColors`, `AppTypography`, `AppTheme`, `AppButton`, and `AppCard`.

```text
design source
    -> generated primitive tokens
    -> handwritten semantic theme
    -> component tokens and App* widgets
    -> feature UI
```

- Keep raw palette, spacing, radius, typography scale, and similar primitives deterministic and codegen-friendly.
- Name semantic colors by purpose and group them: `appColors.text.primary`, `appColors.surface.card`, `appColors.border.subtle`, `appColors.action.primary`.
- Group typography semantically: `appTypography.title.medium`, `appTypography.body.regular`, `appTypography.label.small`.
- Keep component states and aliases in component tokens rather than expanding global semantic colors indefinitely.
- Generate primitive tokens by default. A generator may also emit deterministic
  `ThemeExtension` and `ThemeData` wiring when the input contract explicitly
  separates complete named light/dark modes and preserves semantic paths. Never
  infer Material roles, typography roles, or component behavior from ambiguous
  source names.
- Do not expose raw hex values, Figma paths, or arbitrary type sizes to feature UI.

## Mirror production in tests

Place tests where the corresponding production file is easy to find:

```text
test/
├── core/
├── shared/
└── features/
    └── profile/
        ├── domain/
        ├── data/
        └── presentation/
```

- Test value-object invariants and pure domain rules without Flutter imports.
- Test repository mapping, source selection, caching, and failure translation.
- Test BLoC event-to-state behavior and relevant concurrency.
- Test widget rendering and interaction with controlled dependencies.
- Test redirects, deep links, shell behavior, and provider lifetime when routing changes materially.
- Add integration tests for a small set of critical journeys.

Keep fixtures and helpers near their owning tests until genuinely reused.

## Finish

Confirm dependency direction, ownership, invariants, mapping location, state lifetime, router acyclicity, global-versus-local context access, semantic design-system use, generated-file integrity, and production-mirroring tests. Format, analyze, run generators when needed, and execute the narrowest relevant tests before broader verification.
