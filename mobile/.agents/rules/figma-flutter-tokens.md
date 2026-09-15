# Figma → Flutter token fidelity

Apply when implementing or correcting Flutter UI from Figma. Figma token identity
and resolved properties are the source of truth; shorter code must preserve both.
This rule also applies when existing widget code uses a visually similar shortcut.

## Typography mapping

1. Resolve the text style name, variant, font family, weight, size, line height,
   letter spacing, and bound color for each text node (and each rich-text run).
2. Map `Bodytext N` / `Body Text N` to `context.textTheme.body.textN`.
   Use `.semibold` for 600, `.medium` for 500, and `.bold` for 700.
   Omit `.regular` only when the base style already resolves to 400.
3. Map `Font Normal` to `.fontNormal`. Omit `.fontSerif` when the base style
   already uses `Font Serif`. Verify defaults in `lib/core/theme/app_typography.dart`;
   do not infer defaults from the widget's appearance.
4. A matching base name is not proof of a matching variant. Preserve all resolved
   properties: 100% line height means Flutter `height: 1.0`; 140% means `height: 1.4`;
   0% letter spacing means zero. Font style `SemiBold` denotes weight 600, not italic.
   Handle vertical centering in layout; do not change line height to simulate it.
5. Reuse a matching semantic variant. If missing, add it in the handwritten
   typography layer and verify its consumers before using it. Do not duplicate
   `fontSize`, `fontWeight`, `height`, or `letterSpacing` in feature widgets or
   change a shared base token just to fit one variant. Do not manually edit generated tokens.

## Color mapping

- `Text/tx-darkblue-primary` → intended semantic API `context.appColors.text.darkblue.primary`.
- `Text/tx-secondary` → intended semantic API `context.appColors.text.secondary`.
- Resolve the actual Figma variable binding through the generated manifest and
  handwritten color adapter. Verify the accessor reaches that token in the relevant
  theme/mode; a similar name or matching hex in one mode is insufficient.
- If the intended accessor is missing or points at another token, fix/add the
  handwritten semantic mapping with affected-consumer checks before using it.
  Never put a nonexistent accessor into production code.
- Never substitute `onPrimary.withValues(alpha: 0.7)`, another approximate color,
  or raw hex for a bound secondary token. Apply extra opacity only when the node
  explicitly specifies it; do not apply alpha already encoded in the token twice.
- If supplied prose and a node's binding disagree, surface the discrepancy and
  resolve it before implementing that property. Do not silently swap color tokens.

## Reference case and concise code

For the supplied handoff example (`210:3044`):

| Figma style | Required resolved typography | Color |
| --- | --- | --- |
| Bodytext 3/Semibold | Serif, 600, 16px, height 1.0, spacing 0 | Text/tx-darkblue-primary |
| Bodytext 5/Description | Normal, 400, 12px, height 1.4, spacing 0 | Text/tx-secondary |

Use a single final `copyWith(color: ...)`. For repeated accesses within `build`,
local aliases keep the token names visible without adding another styling API:

```dart
final body = context.textTheme.body;
final textColors = context.appColors.text;
```

Target expression **after the missing color mapping has been implemented**:
`body.text3.semibold.copyWith(color: textColors.darkblue.primary)`.
For Description, use the semantic variant that supplies height 1.4, then
`.fontNormal.copyWith(color: textColors.secondary)`; omit a regular-weight setter
when the variant already supplies 400. Do not invent a variant accessor without
implementing it centrally first.

Current checkout caveats (recheck source when applying): `body.text5` has height
1.0, so `body.text5.fontNormal.copyWith(color: textColors.secondary)` alone does
**not** match Description at 140%. `text.darkblue.primary` does not yet exist;
`onPrimary` maps to `txDarkbluePrimary`, `muted` maps to `txSecondary`, and
`secondary` currently comes from `ColorScheme.onSurfaceVariant`. Trace the scheme
before claiming it represents `txSecondary`. `context.body` is not an existing API;
use `context.textTheme.body` or the local alias above.

## Verification

For UI work, record the source style/binding → Dart accessor → resolved values
in the Figma handoff. Verify family, weight, size, line height, letter spacing,
color and explicit opacity before screenshot comparison. Missing mappings are
unfinished work, not permission to approximate. Follow the existing UI testing
and visual-verification workflow; a screenshot alone does not prove token identity.

For maintenance of this rule, walk through: the two styles above; an existing
opacity shortcut under time pressure; a missing/mismatched accessor; and a non-UI
change that should not trigger Figma conversion. Report static walkthroughs as
such, not as agent trials or rendered UI verification.
