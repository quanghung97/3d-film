---
name: flutter-setup-declarative-routing
description: Install or migrate a Flutter application to MaterialApp.router with GoRouter, including a neutral root navigator key, initial route composition, deep-link-ready paths, redirects, shells, and route-scoped dependency ownership. Use for first-time declarative routing setup or migration from Navigator 1.0; use flutter-configure-routing to maintain an existing GoRouter configuration.
---

# Set Up Declarative Routing

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

## Inspect first

1. Read repository instructions and locate every app entry point, existing navigator key, route table, deep-link configuration, state-management provider, and navigation call.
2. Confirm the installed `go_router` and Flutter versions from project files. Use APIs supported by those versions; do not assume the newest package API.
3. Preserve existing path contracts and navigation behavior during migration.
4. Do not add `go_router` if the repository already standardizes on another router unless the user requests migration.

## Establish neutral navigation infrastructure

Place the root key outside the router and design system:

```dart
// lib/core/navigation/app_navigator.dart
import 'package:flutter/material.dart';

abstract final class AppNavigator {
  static final rootKey = GlobalKey<NavigatorState>();

}
```

This keeps navigation infrastructure independent of feature-heavy router files. The example is for initial setup or an authorized extraction; the existing repository key must be reused during migration. Do not use this global context for reactive inherited-value lookups in widgets.

## Configure MaterialApp.router

Create the router at the app composition boundary and keep route paths/names centralized:

```dart
final GoRouter appRouter = GoRouter(
  navigatorKey: AppNavigator.rootKey,
  initialLocation: Routes.home,
  routes: <RouteBase>[
    ...authRoutes,
    homeShellRoute,
  ],
);

MaterialApp.router(routerConfig: appRouter);
```

- Prefer `builder` unless a transition or platform behavior requires `pageBuilder`.
- Use stable, URL-safe paths and typed parsing at route boundaries.
- Use route names only when they improve navigation clarity; keep names and paths centralized.
- Use `ShellRoute` or `StatefulShellRoute` only when nested navigation or persistent chrome requires it.
- Add `parentNavigatorKey: AppNavigator.rootKey` only for content intentionally presented above a shell.

## Own dependencies at navigation boundaries

Provide feature state at the route or flow that owns it:

```dart
GoRoute(
  path: Routes.profile,
  builder: (context, state) => BlocProvider(
    create: (_) => dependencies<ProfileBloc>(),
    child: const ProfilePage(),
  ),
)
```

Use route scope for a single route, shell/flow scope for state shared by child routes, and app scope only for truly app-long state. Never use a global navigator context to read route-scoped BLoCs or Providers.

## Implement redirects safely

- Keep redirect decisions pure where practical.
- Read authentication or onboarding readiness from an explicit router dependency or refresh mechanism, not arbitrary widget contexts.
- Prevent loops by defining public, gated, and transitional locations clearly.
- Preserve the requested destination when login should return the user to it.
- Test signed-out, signed-in, loading, invalid-location, and deep-link cases.

## Migrate navigation calls

- Replace imperative route construction with `context.go`, `context.push`, named equivalents, or router APIs according to desired stack behavior.
- Use the local widget context for navigation, dialogs, sheets, and nested navigator behavior.
- Map route arguments into validated domain/value types at the boundary.
- Avoid large domain objects in URL parameters; use stable identifiers and load state in the owning feature.

## Compose for growth

Start small. Split route declarations into `route_groups/` only when the router becomes hard to navigate. Keep `app_router.dart` responsible for final composition and router-level dependencies; keep feature imports in cohesive group files.

## Verify

Run formatting and analysis, then test:

- cold start and initial location;
- back behavior and replacement versus push semantics;
- deep links and unknown routes;
- redirect transitions and loop prevention;
- shell tab history where applicable;
- route-scoped dependency creation and disposal.
