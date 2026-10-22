# Lifelight Responsive Sizing

## Required package and source APIs

Lifelight uses `flutter_screenutil_plus` (verify installed version in
`pubspec.lock`), initialized in `lib/app/app.dart` against 390×844 with
`minTextAdapt: true` and `autoRebuild: false`. This is an existing required
convention, not optional legacy compatibility. Read the local
[ScreenUtil skill](../../responsive-screenutil-rule/SKILL.md) for the sizing gate.
Do not add `flutter_screenutil`, guess a different canvas, or nest initialization
inside a feature.

Use actual `AppSpacing`, `AppRadius`, and `AppTypography` APIs. There is no
`AppTextStyles` facade here. Tokens already containing `.r`/`.sp` are consumed
without another conversion.

## Design units versus measured units

| Input | Treatment |
|---|---|
| Shared spacing or padding | `AppSpacing.*` directly (already `.r`) |
| Shared radius | `AppRadius.*` / `context.radius.*` directly (already `.r`) |
| Custom horizontal design dimension | `24.w` / `context.w(24)` |
| Custom vertical design dimension | `52.h` / `context.h(52)` |
| Custom square, icon or symmetric padding | `24.r` / `context.r(24)` |
| Font size | Semantic `context.textTheme` variant; missing variants use `.sp` centrally |
| Parent constraints / safe-area / keyboard pixels | Already logical layout units; never `.w`/`.h`/`.r` again |
| Ratios / fractions / opacity / counts / durations | Unitless or non-spatial; do not scale |

For animation, convert endpoint dimensions consistently before interpolation.
For example, a width morph from 6 to24 uses scaled horizontal endpoints, not
`6 + 18 * progress` raw design pixels. Do not apply another scale to the final
interpolated value. An aspect ratio such as390/504 stays unitless, while a
fixed design-space height cap uses `.h`.

Other valid unscaled exceptions include zero, infinity, the full-circle radius,
and intentional hairlines. Document any additional fixed logical-pixel exception
at its use site; `pixel-perfect at390×844` alone is not a justification.

## Constraints still own structure

- Use `LayoutBuilder` for available parent space and `MediaQuery` locally for
  text scale, padding, view insets, and platform accessibility settings.
- Use bounded flex, Wrap, grids, slivers, aspect ratios and max-width containers
  according to content. Use ScreenUtil for design dimensions within that layout.
- Avoid double-scaling viewport measurements or scaling an entire phone canvas
  into a tablet. Define reflow, bounded width or scrolling when content needs it.
- Do not disable system text scale to force a Figma line wrap.

## Rebuild when metrics change

The app currently sets `autoRebuild: false`. Numeric `.w`/`.h`/`.r` getters read
scales but do not register a widget dependency. For metric-sensitive consumers,
use the installed context-aware APIs (`context.w/h/r/sp(value)` or
`ScreenUtilPlus.of(context)`) and local constraints/MediaQuery as appropriate.
Do not invent a `ScreenUtilPlusScope(builder: ...)` API; inspect the installed
package when uncertain. Verify a resize of the same mounted subtree, not only
separate launches at different sizes.

## Validate actual compliance

Review added/changed dimensions and scaling exceptions in the final diff. Then
test narrow phone, reference phone, large text, short/landscape, tablet/wide,
long locales, keyboard and safe areas where applicable. Check both layout and
state after metric changes; zero RenderFlex errors does not prove responsive
sizing was applied. Save/inspect affected rendered UI under the root
`.ui-workspace/` according to the UI evidence rule.
