---
name: flutter-fix-layout-issues
description: Diagnose and fix concrete Flutter constraint failures such as RenderFlex overflow, unbounded viewport or flex constraints, clipped content, keyboard overflow, or incorrect nested scrolling. Use when a reproducible runtime/layout error exists; inspect constraint flow before choosing Expanded, Flexible, scrolling, sizing, or sliver changes.
---

# Fix Flutter Layout Issues

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

Apply [responsive-screenutil-rule](../responsive-screenutil-rule/SKILL.md) when
changing dimensions, together with
[flutter-build-responsive-layout](../flutter-build-responsive-layout/SKILL.md).
A constraint fix does not waive required ScreenUtil sizing or justify
replacing responsive tokens with raw design pixels.

## Reproduce before editing

1. Capture the exact exception, render-object message, device/window size, text scale, orientation, keyboard state, and widget path.
2. Inspect the smallest relevant widget tree and identify which parent gives which constraints and which child chooses an incompatible size.
3. Write and run a focused failing widget regression test before the fix. Add or update the affected integration journey before changing UI behavior, following the mobile testing policy.
4. Preserve intended scroll ownership and responsive behavior.

## Diagnose by constraint flow

- A flex overflow means children require more main-axis space than the bounded flex received. Decide whether content should shrink, wrap, reflow, scroll, or be redesigned.
- An unbounded flex error means `Expanded`/tight flex is under an unbounded main axis. Remove tight flex, provide a real bound, or restructure scroll ownership.
- A vertical viewport with unbounded height usually indicates nested scrolling without a defined owner. Prefer one scrollable, slivers, or a bounded inner viewport.
- Keyboard overflow requires local `MediaQuery.viewInsets`, scaffold resize policy, and scroll/focus behavior—not arbitrary fixed height reduction.
- Clipping may be intentional, but do not hide overflow errors with `ClipRect` or `OverflowBox` without understanding them.

Do not prescribe `Expanded` mechanically. It fixes only a bounded flex allocation problem and can cause failures inside scrollables.

## Select the smallest correct fix

- Use `Flexible` when a flex child may use less than its allocated space.
- Use `Expanded` when it must fill remaining bounded space.
- Use `Wrap` or an adaptive row/column switch when siblings should reflow.
- Use `SingleChildScrollView` only for finite content; use lazy lists/slivers for large content.
- Use `ConstrainedBox`, `SizedBox`, or max-width containers when the design owns a meaningful bound.
- Remove conflicting nested scrollables or coordinate them with slivers.
- Keep responsive decisions based on local constraints.

## Verify regression coverage

Test the failing case plus normal phone, large text, long localized text, landscape/short height, keyboard open, and wide layout when relevant. Check scrolling, focus visibility, semantics, and no new overflow/unbounded exceptions. Run format, analyze, and focused widget tests.
