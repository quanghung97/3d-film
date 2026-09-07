# Responsive Sizing Reference

## Start from constraints

- Use `LayoutBuilder` for parent-space decisions.
- Use local `MediaQuery` for viewport features, text scaling, padding, view insets, and platform accessibility settings.
- Use `Expanded`, `Flexible`, `Wrap`, grids, slivers, and constrained widths according to layout intent.
- Choose breakpoints where content stops working well, then centralize them when reused.
- Prefer max-width content containers on wide screens rather than uniformly scaling phone UI.

Do not assume a 390x844 canvas or scale every size with `.w`, `.h`, `.r`, or `.sp`.

## ScreenUtil compatibility

If the repository already uses ScreenUtil, preserve it surgically while favoring constraints for structural decisions. Do not introduce ScreenUtil solely for one screen. Keep text scaling accessible and avoid disabling system text scale to match a design.

## Validate

Test narrow phone, representative phone, large text, landscape, tablet/wide window, keyboard open, safe-area cutouts, and fold/hinge behavior when the product supports foldables.
