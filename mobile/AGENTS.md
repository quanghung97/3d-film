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

Mandatory UI sizing and structure:
- Before adding/changing Flutter layout, dimensions, spacing, radii, typography,
  or animated geometry, load the local `responsive-screenutil-rule` and
  `flutter-build-responsive-layout` skills. `flutter_screenutil_plus` is this
  project's required sizing convention, not optional legacy compatibility.
  Use App* tokens directly (already scaled), `.w` for horizontal design values,
  `.h` for vertical values, `.r` for square/symmetric values, and semantic
  AppTypography variants with `.sp` applied centrally. Never double-scale tokens,
  measured constraints, safe areas or keyboard insets. Document intentional raw
  layout exceptions; Figma's reference viewport is not an exception by itself.
- Before creating screens, extracting sections, or changing UI responsibilities,
  load the local `feature-folder-structure-rule` and
  `flutter-compose-ui-widgets` skills. Keep screen-only sections in that
  screen's `widgets/`, feature-shared UI in `shared/widgets/`, and cross-feature
  components in `lib/common/widgets/`. Preserve existing public entrypoint names
  unless a move is needed; do not flatten multiple cohesive sections into a page
  to save lines or migrate unrelated screens.
- Discover local canonical policies in `.agents/skills/`; on Claude Code invoke
  the synced local skills from `.claude/skills/`. If a same-name user skill has
  generic/stale examples, inspect the local canonical file explicitly and use
  the repository's actual APIs. Never edit generated mirrors to fix policy.
- Constraints, ScreenUtil scaling, and file ownership must all be satisfied.
  `LayoutBuilder`, matching Figma at 390×844, no overflow, or `skill loaded`
  does not excuse unscaled design literals or the wrong widget structure.

UI coverage contract:
- Before UI implementation or visual edits, use [.agents/rules/ui-verification.md](.agents/rules/ui-verification.md). Record each concern as applicable with source evidence, or inapplicable with a reason; this selects relevant skills without loading everything. Reuse the same coverage check during final diff review.
- Figma completion requires opening the generated 50/50 overlay and difference evidence, not merely producing screenshots or reporting a percentage.
- Before completion, record changed-file evidence for sizing choices/scaling
  exceptions and screen/widget ownership, alongside the applicable state,
  localization, navigation and testing checks. Reuse the same matrix for
  subagent review. Run same-mounted metric-change checks when responsive values
  depend on resize/orientation; different initial viewport tests alone are insufficient.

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
