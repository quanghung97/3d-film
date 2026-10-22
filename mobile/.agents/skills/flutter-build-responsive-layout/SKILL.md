---
name: flutter-build-responsive-layout
description: Design or revise Lifelight Flutter layout dimensions and adaptation across phones, tablets, orientation, text scaling, keyboard insets and safe areas. Always pair applicable layout changes with the local responsive-screenutil-rule sizing contract; use flutter-fix-layout-issues for a specific overflow or unbounded-constraint failure.
---

# Build Responsive Flutter Layouts

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

## Required companion sizing contract

Read and apply [responsive-screenutil-rule](../responsive-screenutil-rule/SKILL.md)
for every changed design-space dimension, including animated endpoints.
Lifelight already uses `flutter_screenutil_plus`; it is mandatory here, not a
fallback. Constraints decide structure; ScreenUtil/App* tokens size the design
values inside that structure. Do not substitute one for the other.

## Inspect and define behavior

1. Inspect the current design system, supported platforms, navigation chrome, neighboring responsive patterns, and target content states.
2. Define behavior for narrow, normal, and wide constraints based on when content no longer fits or becomes hard to use.
3. Centralize breakpoints only when reused; derive them from content rather than copying device categories blindly.

## Use the right source of truth

- Use `LayoutBuilder` for parent constraints and component-level adaptation.
- Use local `MediaQuery` for viewport size, padding, view insets, orientation, text scaling, and display features.
- Use `SafeArea` or explicit padding when system intrusions matter.
- Use `Expanded`/`Flexible` inside bounded flex layouts, `Wrap` for reflow, grids for repeated content, and slivers for coordinated scrolling.
- Constrain readable content width on wide windows; do not stretch every control edge to edge.
- Preserve platform resize behavior and keyboard accessibility.

Do not use root navigator context for responsive data. Use `AppSpacing` and
`AppRadius` directly, `.w`/`.h`/`.r` for custom design dimensions, and semantic
`AppTypography` variants for already-scaled text. Never rescale measured
constraints/insets, ratios, or already-scaled tokens. Raw positive design-space
layout literals require a documented exception, not a one-viewport Figma claim.
Inspect `ScreenUtilPlusInit` and metric subscriptions; verify same-mounted
resizing as well as initial sizes. See the companion skill for exact APIs.

## Test meaningful scenarios

Test at least:

- a narrow supported phone width;
- a representative phone width;
- landscape or short-height constraints;
- tablet/wide window;
- large text scaling;
- longest supported localization strings;
- keyboard open and view insets;
- safe-area cutouts;
- fold/hinge features when supported.

Use widget tests with explicit surface sizes for deterministic layout assertions. Inspect semantics and focus order for layouts that rearrange content.

## Finish

Review changed dimensions and scaling exceptions against the ScreenUtil contract,
then run format/analyze/tests and check for overflow logs. Confirm navigation,
scroll position, state, accessibility order, and input focus remain correct when
crossing layout modes. Save and inspect affected rendered UI per
[UI verification](../../rules/ui-verification.md). Passing no-overflow tests
alone does not establish responsive compliance.
