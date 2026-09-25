# Mobile Agent Instructions

Scope: this Flutter package, either at the checkout root or under `mobile/`.

Before planning or editing:
- Read `../AGENTS.md` when present, then this file. In a standalone checkout,
  this file is the entrypoint; do not stop because parent instructions are absent.

- Read `.agents/rules/rules.md` (Flutter/Dart coding rules — style, state
  management, routing, theming, testing) and follow it for all mobile code.
  Edit it only in canonical `.agents/rules/`; `.claude/rules/rules.md` is a
  generated mirror.

- Discover the available mobile skills, but do not read every skill by default.
  Select and read only the skill(s) relevant to the current task.
  Discover skills from the path used by the current harness:
  - Claude Code: `.claude/skills/` (synced mirror)
  - Codex: `.agents/skills/` (canonical)
  Read a skill's instructions only when its name/description indicates that it
  applies to the task, or when another instruction explicitly requires it.
  Do not load unrelated skills for general context, completeness, or precaution.
  Edit skills only in canonical `.agents/skills/`.

  **Figma routing:** When any request mentions Figma—including "implement this
  Figma screen", "convert this design to Flutter", "match this UI to Figma", or
  "pixel-perfect this screen"—load `figma-mcp` before implementation. This skill
  provides the framework for Figma-to-Flutter conversion, asset export, token
  mapping, and visual verification. Do not attempt Figma implementation without it.

- For delegated/subagent work, the prompt and final report must list this
  `AGENTS.md` file plus the mobile skills actually inspected/used, or explicitly
  state that no mobile skill applies.

- Do not accept mobile subagent work that omits this local instruction/local
  skill evidence.

- Inspect the mobile toolchain files before assuming framework, package manager,
  emulator, or build commands.

- Run commands from the directory containing this package's `pubspec.yaml`.

- Read `.agents/rules/repository-context.md` to distinguish current paths/APIs
  from target architecture examples in skills.

UI coverage contract:
- Before UI implementation or visual edits, use [.agents/rules/ui-verification.md](.agents/rules/ui-verification.md). Record each concern as applicable with source evidence, or inapplicable with a reason; this selects relevant skills without loading everything. Reuse the same coverage check during final diff review.
- Figma completion requires opening the generated 50/50 overlay and difference evidence, not merely producing screenshots or reporting a percentage.

Testing contract:
- Read `.agents/rules/testing.md` before mobile behavior work. Widget tests and integration journeys are required and written before UI implementation. Static analysis and screenshots supplement tests.
- Use `find.byKey` for Flutter widget lookups; define feature keys once in `lib/presentation/<feature_name>/keys/<feature_name>_key.dart` and attach them to the widgets under test.

Planning rules:
- Use `[MOBILE]` tasks for mobile work.
- If backend APIs, auth, env vars, generated clients, ports, or shared schemas are affected,
  use the parent planning flow and `api-contract-management` when available.
  In a standalone checkout where they are absent, record the affected contract,
  source evidence, compatibility and exact verification commands locally. Ask only
  for missing contract decisions that block implementation; do not invent an API.
- Include exact mobile test or build commands in every plan.
- For skill/tooling changes, use `.agents/rules/skill-verification.md`; run the
  affected tooling checks without requiring unrelated application builds.

Conventions:
- Follow the existing mobile framework and project layout.
- Do not introduce a new state, navigation, styling, or networking convention unless the task requires it.
- If no mobile toolchain files exist, state that mobile verification is unavailable.
