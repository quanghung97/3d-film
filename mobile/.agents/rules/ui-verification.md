# UI skill coverage and visual verification

Use for implementing or changing Flutter UI. Reuse this checklist within the task;
read linked skills once, and load their references only for the affected concern.
For Figma work, keep the evidence in the existing implementation report. For other
UI work, a compact checklist in the task notes is sufficient; no new plan required.

## Before coding: cover every concern

Record each row as `apply — skill + source path` or `not applicable — reason`.
A skill name alone is not evidence: open the applicable skill and inspect the
actual existing API/component. Re-evaluate only rows affected by a scope change.

| Concern | When to load | Skill and required decision |
|---|---|---|
| Composition, style, color, typography, assets | Any UI implementation or visual edit | [flutter-compose-ui-widgets](../skills/flutter-compose-ui-widgets/SKILL.md) and [flutter-apply-code-conventions](../skills/flutter-apply-code-conventions/SKILL.md): map to existing App* widgets, semantic colors, typography, spacing/radii and generated assets; identify missing mappings rather than inventing local tokens |
| Screen/file ownership | New screen/component or changed section/model/enum/extension responsibilities | [feature-folder-structure-rule](../skills/feature-folder-structure-rule/SKILL.md): inspect sibling tree; screen-only widgets beside screen, feature-shared in shared/widgets, cross-feature in common/widgets; retain established entrypoint/API and key owner |
| Responsive sizing and layout | Added/changed dimensions, spacing, padding, radii, typography metrics, animated geometry, constraints, safe area or keyboard/text-scale behavior | [responsive-screenutil-rule](../skills/responsive-screenutil-rule/SKILL.md) + [flutter-build-responsive-layout](../skills/flutter-build-responsive-layout/SKILL.md): App* tokens or matching .w/.h/.r/.sp APIs, no double scaling, explicit raw exceptions, local constraints, metric subscriptions and same-mounted resize checks. For a concrete constraint bug also use [flutter-fix-layout-issues](../skills/flutter-fix-layout-issues/SKILL.md). Pure color/copy changes may retain unchanged verified geometry |
| BLoC/state | Screen consumes or changes state, events, async actions, listeners/builders, or provider lifetime, even if no BLoC file changes | [flutter-write-bloc-state](../skills/flutter-write-bloc-state/SKILL.md): identify state owner, render states, one-shot effects, lifetime, and duplicate/stale action handling. Static presentational widgets may mark this inapplicable |
| Localization | Adding/changing visible copy, semantics, formatting, locale behavior, or composing a new screen containing text | [flutter-setup-localization](../skills/flutter-setup-localization/SKILL.md): reuse keys, local reactive context, placeholders/plurals, and long-text behavior. Unchanged copy in an isolated visual edit needs a source check, not regeneration |
| Navigation/DI | Changed actions, route inputs, navigation, or provider wiring | [flutter-configure-routing](../skills/flutter-configure-routing/SKILL.md) and/or [flutter-wire-injectable-di](../skills/flutter-wire-injectable-di/SKILL.md), as applicable |
| Behavior tests | Changed UI states/interactions | [testing policy](testing.md), [flutter-add-widget-test](../skills/flutter-add-widget-test/SKILL.md), and [flutter-add-integration-test](../skills/flutter-add-integration-test/SKILL.md); retain the existing test-first requirements |
| Figma fidelity | UI is implemented or corrected against Figma | [figma-mcp](../skills/figma-mcp/SKILL.md): source/state mapping and controlled capture, overlay inspection, metrics, and correction loop |

Check the final diff against this same matrix. Confirm actual token accessors,
localized copy/semantics, layout behavior, and state wiring; do not merely tick
"skill loaded". Visual agreement does not prove architecture or behavior.

For sizing, list the changed design values and their token/scaling choice (include
animation endpoints); separately identify measured values and intentional unscaled
exceptions. A reference-size screenshot or no overflow cannot waive ScreenUtil.
For structure, name the owning screen/widget paths and actual shared consumers;
`single-use` alone cannot justify burying a cohesive section inside a page.
Do not mark layout inapplicable when adding numeric animation geometry.

For a presentation-only component edit (such as an icon color), retain the
[testing policy](testing.md): run focused existing widget coverage and exercise
the component in its owning journey as required. Do not create a duplicate
journey. Add/extend a regression test when the requested visual contract is not
covered; loading fewer workflow skills does not waive existing test requirements.

## Save visual evidence for every UI/layout change

Follow the root `.agents/rules/ui-workspace-evidence.md`, including for non-Figma
work and small visual edits. Save rendered screenshots under the parent workspace
root's `.ui-workspace/<feature-kebab-case>/app_screenshots/`, not `/tmp` alone or a
second workspace under `mobile/`. Use descriptive component/state/device/locale/mode/
timestamp names, inspect bounded captures, save the verification note in `reports/`,
and include the workspace path in the handoff. Missing or dialog-obscured captures
remain blocked visual evidence, not a verified result.

## Work quickly without weakening evidence

- Reuse a coherent cached Figma snapshot, resolved component/token mappings, and
  unchanged reference renders. Refresh when design/version or requested state changes.
- Use one report for skill coverage, source mapping, tests, and visual evidence.
- Establish the target viewport and fonts first. Verify one representative screen
  end-to-end before copying its layout to other states.
- Iterate with focused tests and captures of the affected state/section. Batch
  independent reads and exports; do not rebuild the app for every spacing edit
  when hot reload renders the actual updated state correctly.
- Run required final analysis/test checks once on the final relevant code. Reuse
  valid results; rerun affected checks after changes, and dependent screens when
  a shared theme/component/state contract changes.
- Recheck the entire target screen after section fixes. Include affected states
  and existing shared-component consumers; a crop alone cannot prove placement.
- Missing captures/tools remain blocked evidence. Continue independent checks,
  but do not replace comparison with "looks close" or mark visual fidelity verified.
