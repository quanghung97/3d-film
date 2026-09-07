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
- Prefer existing project architecture, packages, tokens, routing, DI, state management, logging, and localization.
- Do not add dependencies unless required and approved.
- Do not introduce a new state management, routing, styling, networking, or DI convention.
- Do not manually edit generated files: `*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`.
- Use `dart format` and project-approved analyze/test commands.
- Keep widgets small and composable.
- Avoid expensive work in `build()`.
- Use lazy builders for long lists.
- Use `const` where useful.
- Prefer null-safe code; avoid `!` unless truly guaranteed.
- Use comments only for non-obvious decisions.