# Visual Verification

Visual comparison is reliable only when rendering conditions are controlled.

## Required inputs

- Figma reference render;
- Flutter app screenshot;
- screenshot environment record;
- normalized reference;
- normalized app screenshot;
- diff artifacts;
- metrics report.

## Record the environment

```yaml
platform: ios
device: iPhone 17 Pro
orientation: portrait
logical_viewport: "402x874"
device_pixel_ratio: 3.0
locale: en
text_scale: 1.0
theme: dark
brightness: dark
screen_state: populated
safe_area: included
status_bar: included
keyboard: hidden
animations: settled
scroll_position: top
figma_render_scale: 2
```

Use actual values.

## Deterministic state

Use fixed mock data, date/time, locale, text scale, theme, images, and scroll
position. Avoid live network data, random values, and active animations.

## Figma reference

Render the target node through `GET /v1/images/:file_key`, preferably as PNG at
scale 2. Preserve the original and do not convert it to lossy WebP.

## Flutter screenshot

For iOS Simulator:

```bash
xcrun simctl io booted screenshot app.png
```

Verify the device, route, app state, keyboard, debug overlays, animation state,
system bars, locale, and theme before capture.

## Canvas alignment

The normalized Figma and Flutter images must have the same dimensions.

Document cropping and resizing. Never stretch images non-uniformly.

## Safe area

Decide whether Figma includes the status bar, home indicator, top safe area, and
bottom safe area. Align Flutter to the same convention before tuning internal layout.

## Diff outputs

Generate:

```text
absolute_difference.png
enhanced_difference.png
overlay.png
threshold_mask.png
metrics.json
```

## Tolerance

A small per-channel tolerance, such as 8, may filter minor rasterization noise.

Do not increase tolerance to hide incorrect geometry or colors.

## Metrics

Track:

```text
changed pixel count
changed pixel percentage
mean absolute channel difference
maximum channel difference
raw difference bounding box
tolerance difference bounding box
```

Iteration checkpoint (not acceptance for a 100% fidelity request):

```text
Changed pixels <= 1%
Zero unexplained layout displacement
No clipping or missing content
```

Compare each requested section/state as well as its parent screen, following
`section-handoff.md`. For an exact-match request, run again with
`--channel-tolerance 0` in a separate output directory. Only zero raw changed
pixels supports pixel identity for the recorded capture conditions. Tolerance
metrics and documented differences do not establish 100% identity.

## Exclusions

Justified exclusions may include dynamic status-bar time, native text rasterization,
intentionally dynamic content, and native control rendering. Document every
exclusion.

Do not exclude design content to satisfy exact-match acceptance. Any exclusion
must limit the scope of the reported result explicitly.

## Fix order

1. viewport;
2. safe area;
3. parent dimensions;
4. major position;
5. alignment;
6. padding and spacing;
7. typography;
8. colors and opacity;
9. borders and radii;
10. gradients and shadows;
11. assets;
12. minor rasterization.

## Completion language

Avoid:

```text
This is 100% pixel-perfect.
```

Prefer:

```text
Verified against the Figma reference using a channel tolerance of 8. Remaining
differences are limited to documented text anti-aliasing.
```
