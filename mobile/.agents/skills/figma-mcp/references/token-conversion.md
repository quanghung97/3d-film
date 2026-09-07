# Convert a supplied token folder

When the user supplies Figma Variables, Tokens Studio, or DTCG JSON exports,
convert them without calling the Figma API. Put every JSON file, regardless of
its filename, in the matching named-theme folder:

```text
<flutter-root>/tool/figma_tokens/
├── input_light/
└── input_dark/
```

Then run from the repository:

```bash
python3 "$SKILL_DIR/scripts/convert_figma_tokens.py"
```

Read `../scripts/convert_figma_tokens.md` for mode/collection selection and the
supported values. The script recursively discovers `*.json`, emits
mode-specific color primitives plus shared structural primitives under
`lib/core/design_system/tokens/generated/`, and creates deterministic
`AppColors`/`AppTheme` files under
`lib/core/theme/generated/`. It may generate this deterministic theme
layer because the directory names explicitly define `light` and `dark`, and the
mapping preserves exported group/property names without inventing Material
roles. Keep the handwritten semantic `AppColors`/`AppTheme` adapters in
`lib/core/theme/`; the converter scaffolds those two files only when missing and
preserves existing customization. Features use names such as `text.primary`,
`surface.card`, and `action.primary`, not exported Figma field names.
Keep component tokens, component themes, `AppTypography`, and `App*`
widgets handwritten outside `generated/`. Never expose raw tokens to feature UI
or declare the token input folders as Flutter assets. Treat every file under
either `generated/` directory as replaceable output carrying the Freezed-style
`GENERATED CODE - DO NOT MODIFY BY HAND` preamble.

Also generate
`tool/figma_tokens/generated/figma_token_manifest.json`. It maps each exported
`com.figma.variableId`/Figma Variables API id to its token path and generated Dart
accessor. Trace that accessor through the handwritten semantic layer before
using it in feature UI. This manifest is tooling metadata, not a Flutter asset.

Preserve token hierarchy in generated APIs: for example,
`Background.bg-button-pressed` becomes
`AppTokenLightColors.background.bgButtonPressed` and maps to
`AppColors.light.background.bgButtonPressed`; the dark folder maps to the same
public field shape. Require light/dark color paths to match. Keep identical
non-color tokens shared, including singular `AppTokenRadius`; fail rather than
silently choosing one mode when structural values differ.
When the repository intentionally uses `flutter_screenutil_plus`, emit `.r` for
radius/scalar spacing, `.w` for horizontal values, `.h` for vertical values,
and `.sp` for typography. Require root `ScreenUtilPlusInit`; never guess its
design canvas from token JSON. Generate `AppTheme.light` and `AppTheme.dark`
only after both input folders contain JSON. If either folder is missing or
empty, fail before writing or deleting any current generated file. Register
generated `AppColors` as a `ThemeExtension`; do not infer `ColorScheme`,
typography, or component-theme roles from ambiguous token names.

At app composition, wire the handwritten `AppTheme` variants through
`MaterialApp.theme`/`darkTheme` and the application's chosen `themeMode`. Keep
that composition handwritten; the converter owns token/theme definitions, not
application startup behavior.
