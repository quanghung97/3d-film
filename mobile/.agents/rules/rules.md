# Flutter Global Rules

Use this only as generic Flutter fallback guidance.
Project-specific `AGENTS.md` and skills override this file.

## Priority

1. User request
2. Root `AGENTS.md`
3. Subrepo `AGENTS.md`
4. Relevant skill `SKILL.md`
5. Existing code patterns
6. This generic Flutter guide

## Rules

- Make surgical changes only.
- For Figma-to-Flutter UI, follow [exact token mapping](figma-flutter-tokens.md); preserve typography variants and bound colors without guessed opacity.
- Prefer existing project architecture, packages, tokens, routing, DI, state management, logging, and localization.
- Do not add dependencies unless required and approved.
- Do not introduce a new state management, routing, styling, networking, or DI convention.
- Do not manually edit generated files: `*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`.
- Add an adjacent Dart doc comment (`///`) to every field in a handwritten
  request or response model. The comment must explain the field's meaning in
  the contract, not merely repeat its Dart name. Include wire-key mapping,
  nullability/default semantics, units, or allowed values when they are not
  obvious from the declaration.
- Use `dart format` and project-approved analyze/test commands.
- Apply [responsive-screenutil-rule](../skills/responsive-screenutil-rule/SKILL.md)
  for changed UI dimensions/spacing/animated geometry: use scaled App* tokens or
  the matching flutter_screenutil_plus API; do not double-scale measured values.
- Apply [feature-folder-structure-rule](../skills/feature-folder-structure-rule/SKILL.md)
  for screen/section ownership. A loaded skill or no-overflow test is not proof
  of compliance; review the actual changed expressions and file tree.
- Keep widgets small and composable.
- Avoid expensive work in `build()`.
- Use lazy builders for long lists.
- Use `const` where useful.
- Prefer null-safe code; avoid `!` unless truly guaranteed.
- Outside request/response field documentation, use comments only for
  non-obvious decisions.
