---
name: responsive-screenutil-rule
description: Apply Lifelight's mandatory flutter_screenutil_plus sizing contract when adding or changing Flutter dimensions, spacing, padding, radii, fonts, responsive geometry, or animated size values. Use with flutter-build-responsive-layout for constraints and multi-size behavior; inspect the actual ScreenUtil initialization and avoid double-scaling tokens or measured values.
---

# Lifelight ScreenUtil Sizing

This is the repository-specific contract, not optional legacy compatibility. Read
[repository context](../../rules/repository-context.md) and
[the sizing reference](../flutter-compose-ui-widgets/references/responsive-screenutil.md)
before changing layout. Reuse already-read content within the task.

## Apply before editing

1. Verify `flutter_screenutil_plus` in `pubspec.yaml`/`pubspec.lock` and
   `ScreenUtilPlusInit` in `lib/app/app.dart`. The current application uses the
   390×844 design canvas, `minTextAdapt: true`, and `autoRebuild: false`.
   Do not install another ScreenUtil package or initialize it inside a screen.
2. Inspect `AppSpacing`, `AppRadius`, `AppTypography`, and the nearest component.
   These APIs already scale their values. `AppTextStyles` is not this app's API.
3. Classify each added/changed dimension as a design-space value, an already
   scaled token, measured layout data, or an explicit unscaled exception.
   Check both animation endpoints and all intermediate geometry.
4. Use `flutter-build-responsive-layout` for constraints, scrolling, safe areas,
   text scaling, and narrow/short/wide behavior. ScreenUtil sizing and adaptive
   structure are complementary, not alternative approaches.

## Required sizing

| Value | Required implementation |
|---|---|
| Shared spacing/padding | Existing `AppSpacing.*` directly; no additional `.r` |
| Shared radius | Existing `AppRadius.*` or `context.radius.*` directly |
| Width / horizontal offset from design | `.w` or `context.w(value)` |
| Height / vertical offset from design | `.h` or `context.h(value)` |
| Square/icon/symmetric custom padding/radius | `.r` or `context.r(value)` |
| Typography | Existing semantic `context.textTheme` / `AppTypography`; add a missing variant centrally with `.sp` font sizing |
| Animation endpoints | Convert design-space endpoints with the same sizing strategy before interpolation; never mix raw design pixels and scaled values |

Import `package:flutter_screenutil_plus/flutter_screenutil_plus.dart` when
using its extensions. Remove `const` only where a responsive getter makes the
expression nonconstant. Never apply a second scale to App* tokens or measured
parent sizes. Keep system text scaling enabled.

Raw values are allowed for ratios, counts, opacity, animation timing/curves,
zero, infinity, full-circle radius, intentionally fixed hairlines, and actual
`LayoutBuilder`/`MediaQuery` measurements. A raw positive layout constant such as
`24`, `6`, or `504` is not justified merely by matching Figma at one viewport.
Document any other exception at the use site with its design/technical reason.

With the current `autoRebuild: false` setup, verify the consumer actually
subscribes to metric changes: use context-aware sizing/`ScreenUtilPlus.of(context)`
where needed, and local `LayoutBuilder`/`MediaQuery` for structural changes.
Numeric `.w`/`.h`/`.r` reads alone do not establish an inherited dependency.
Test resizing the same mounted screen; separate initial-size tests are not enough.

## Verification gate

Before claiming completion, inspect the changed layout code, not just test output:

- Every design-space literal uses the matching scaled API or an explicit exception.
- Already scaled tokens, constraints, and safe-area/keyboard measurements are not
  scaled again; line-height multipliers remain unitless.
- Width/height decisions fit local constraints and scrolling; scaling does not
  replace a bounded layout or hide clipping.
- Focused keyed widget tests cover narrow phone, reference phone, short/wide,
  large text, and supported locales; cover same-mounted resizing when relevant.
- Exercise the owning integration journey and save/inspect rendered evidence per
  [UI verification](../../rules/ui-verification.md).

In the task's existing notes/report, record the sizing decision and changed-file
references. A loaded skill, screenshot at 390×844, or absence of overflow alone
is not proof of compliance. A docs-only edit does not trigger app UI tests.
