---
name: flutter-configure-routing
description: Maintain an existing Flutter GoRouter configuration by adding or changing routes, redirects, shells, parameters, transitions, deep links, and route-scoped dependencies. Use when GoRouter and MaterialApp.router are already present; use flutter-setup-declarative-routing for first-time setup or Navigator migration.
---

# Configure Existing GoRouter

Read `references/routing.md` before changing route structure, redirects, shells, or dependency scope.

## Workflow

1. Inspect the current router, centralized paths/names, route groups, redirect inputs, shell hierarchy, and nearby route tests.
2. Preserve URL and back-stack contracts unless the user explicitly requests a breaking change.
3. Add the route to the cohesive existing group. Create a group only when it improves a router that is already growing.
4. Parse path/query parameters at the route boundary and handle invalid values deliberately.
5. Provide route-owned BLoCs or controllers in the route builder; use a flow/shell boundary for shared child-route state.
6. Use `AppNavigator.rootKey` from the neutral `core/navigation` module for the root router and only use it as a `parentNavigatorKey` when presenting above nested navigation.
7. Update redirects, deep-link handling, analytics observers, and tests affected by the change.
8. Format, analyze, and run focused router/widget tests.

Do not import `app_router.dart` from `core`, use root context for local navigation or Provider access, place every route in one monolithic file, or introduce a route registry without demonstrated need.
