# GoRouter Maintenance Reference

## Ownership

- Reuse the existing `rootNavigatorKey` from `lib/app/router/app_router.dart`. A neutral `core/navigation` module is a possible explicit refactor, not a currently available `AppNavigator` API.
- Keep final `GoRouter` construction in `app/router/app_router.dart`.
- Keep paths and names in one stable route-contract file.
- Split declarations into cohesive route groups as complexity grows; do not require one file or one file per route.
- Keep feature imports in route-group files so technical `core` never imports the router.

## Navigation and parameters

- Choose `go` for replacing the represented location and `push` for stacking a new page.
- Use local `BuildContext` for navigation because shells and nested navigators are scope-sensitive.
- Parse strings into validated IDs, enums, and value objects at the route boundary.
- Prefer identifiers in URLs; load business objects through the feature.
- Define an explicit not-found or invalid-parameter experience.

## Redirects

- Keep redirect decisions deterministic and side-effect free where practical.
- Model loading/unknown auth state separately from signed-in and signed-out state.
- Preserve intended destinations when appropriate.
- Avoid redirect loops by documenting allowed destinations for each guard state.
- Test each state/location matrix directly.

## Shells and lifetimes

- Use a shell only for persistent UI or nested navigation.
- Provide one-route state inside that route builder.
- Provide multi-route flow state above the child routes or at the shell boundary.
- Provide app-long state once at app composition.
- Let the provider that creates an object dispose it; use `.value` only for an externally owned instance.

## Review checklist

- [ ] Root navigator key identity is preserved; any explicitly scoped extraction updates all consumers.
- [ ] No `core` module imports `app_router.dart`.
- [ ] Paths and names remain stable or migration is explicit.
- [ ] Route parameters are validated.
- [ ] Redirects cannot loop and have focused tests.
- [ ] State lifetime matches route, flow, or app ownership.
- [ ] Local context handles navigation and scope-sensitive access.
- [ ] Route composition is grouped only to the degree that improves clarity.
