# Figma Properties Reference

Use this checklist when inspecting `GET /v1/files/:file_key/nodes`.

## Node identity

```text
id
name
type
visible
componentId
componentProperties
componentPropertyReferences
```

## Geometry

```text
absoluteBoundingBox
absoluteRenderBounds
rotation
preserveRatio
constraints
clipsContent
overflowDirection
```

`absoluteBoundingBox` is geometry. `absoluteRenderBounds` may include shadows, blur,
and strokes.

## Auto Layout

```text
layoutMode
layoutWrap
primaryAxisAlignItems
counterAxisAlignItems
primaryAxisSizingMode
counterAxisSizingMode
layoutSizingHorizontal
layoutSizingVertical
itemSpacing
counterAxisSpacing
paddingLeft
paddingRight
paddingTop
paddingBottom
minWidth
maxWidth
minHeight
maxHeight
```

Map Auto Layout semantics to Flutter instead of copying absolute coordinates.

## Paints

Inspect every entry in:

```text
fills
strokes
background
```

Paint fields may include:

```text
type
visible
opacity
color
gradientStops
gradientHandlePositions
scaleMode
imageRef
imageTransform
rotation
filters
blendMode
```

Effective appearance can depend on color alpha, paint opacity, node opacity, parent
opacity, blend mode, masks, and overlapping fills.

## Gradients

Preserve all stop positions, alpha values, direction, node bounds, and separate
gradient layers.

## Strokes

```text
strokeWeight
individualStrokeWeights
strokeAlign
dashPattern
strokeCap
strokeJoin
```

Document approximations for unsupported inside/outside alignment or per-side behavior.

## Corners

```text
cornerRadius
rectangleCornerRadii
```

Do not replace per-corner radii with one radius unless values are equal.

## Effects

```text
effects
```

Common effect types:

```text
DROP_SHADOW
INNER_SHADOW
LAYER_BLUR
BACKGROUND_BLUR
```

Do not treat background blur as a normal shadow.

## Masks and clipping

```text
isMask
maskType
clipsContent
```

Potential Flutter mappings include `ClipRect`, `ClipRRect`, `ClipPath`,
`ShaderMask`, `CustomClipper`, and layered `Stack` widgets.

## Text

```text
characters
style
characterStyleOverrides
styleOverrideTable
textAutoResize
textAlignHorizontal
textAlignVertical
textTruncation
maxLines
```

Style fields:

```text
fontFamily
fontPostScriptName
fontWeight
fontSize
lineHeightPx
lineHeightPercent
letterSpacing
textCase
textDecoration
italic
```

Rich text overrides may require `TextSpan`.

## Variables and styles

```text
styles
boundVariables
```

Resolve every alias id in node, text style, fill, stroke, background, and effect
`boundVariables` through
`tool/figma_tokens/generated/figma_token_manifest.json`. Prefer the manifest's
public `dartAccessor` over the raw value, for example
`appColors.text.txBaseWhite`. An unresolved id means the token exports and
design response are out of sync; regenerate or correct the export instead of
guessing. Use resolved node values only when variable metadata is unavailable,
and do not invent token names by comparing hex values.

## Image fills

Inspect:

```text
imageRef
scaleMode
imageTransform
rotation
filters
```

The source image alone may not reproduce crop, mask, rotation, overlays, or filters.

## Spacing classification

Distinguish:

```text
Explicit Auto Layout padding
Explicit Auto Layout item spacing
Constraint-derived spacing
Relative geometry inferred from coordinates
Optical adjustment
```

Figma does not always provide a native margin property.

## Responsive interpretation

A Figma frame is a design snapshot, not automatically a responsive specification.

Classify values as fixed, flexible, proportional, constrained, content-driven,
safe-area-aware, or text-scale-aware.

## Frequently missed properties

```text
opacity
blendMode
clipsContent
rectangleCornerRadii
individualStrokeWeights
strokeAlign
characterStyleOverrides
styleOverrideTable
textTruncation
maxLines
layoutWrap
counterAxisSpacing
absoluteRenderBounds
boundVariables
componentProperties
```
