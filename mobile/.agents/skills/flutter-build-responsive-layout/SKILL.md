---
name: flutter-build-responsive-layout
description: Design or revise Flutter layouts that deliberately adapt across constrained phones, tablets, desktop/web windows, orientation, text scaling, keyboard insets, safe areas, and foldable display features. Use for multi-size behavior and breakpoint decisions; use flutter-fix-layout-issues for a specific overflow or unbounded-constraint failure.
---

# Build Responsive Flutter Layouts

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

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

Do not use root navigator context for responsive data. Do not scale every dimension from a single reference canvas. If ScreenUtil is already present, keep compatibility where needed but make structural decisions from constraints.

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

Run format/analyze/tests and check for overflow logs. Confirm navigation, scroll position, state, accessibility order, and input focus remain correct when crossing layout modes.
