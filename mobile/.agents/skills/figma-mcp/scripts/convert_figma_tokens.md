# Convert Light/Dark Token Folders to Flutter

## Standard flow

Place Figma Variables, Tokens Studio, or DTCG JSON exports in the folder that
defines their application brightness:

```text
<flutter-root>/tool/figma_tokens/
├── input_light/
│   └── **/*.json
└── input_dark/
    └── **/*.json
```

File names do not matter. Each folder is recursively merged and sorted.
From the Flutter package directory (`mobile/` in the multi-repo workspace),
set up the tooling environment once:

```bash
python3 -m venv /tmp/figma-tools-venv
/tmp/figma-tools-venv/bin/python -m pip install -r .agents/skills/figma-mcp/scripts/requirements.txt
```

Activate it in each new terminal before running the converter:

```bash
source /tmp/figma-tools-venv/bin/activate
python3 .agents/skills/figma-mcp/scripts/convert_figma_tokens.py
```

`Error: Install scripts/requirements.txt in your tooling Python environment.`
means the running interpreter cannot import PyYAML, which reads `pubspec.yaml`.
Use the environment above for both installation and execution; installing into
another Python does not fix this error. Recreate the environment if `/tmp` is
cleared. Edit this skill in `.agents/skills/`; `.claude/skills/` is a generated
mirror.

The converter also needs the Dart SDK executable for formatting. Shell aliases
such as `alias dart='fvm dart'` are not visible to Python subprocesses. If using
FVM, add the selected SDK's `bin` directory to `PATH` before running; for a
checkout with `.fvm/flutter_sdk`:

```bash
export PATH="$PWD/.fvm/flutter_sdk/bin:$PATH"
```

Both folders must contain at least one JSON file. If either folder is missing or
empty, the converter fails before writing or deleting any current generated
file. The script auto-detects `<repo-root>/mobile` when it is the Flutter
package, otherwise it uses `<repo-root>`.

## Generated architecture

```text
lib/core/
├── design_system/tokens/generated/
│   ├── app_token_light_colors.g.dart
│   ├── app_token_dark_colors.g.dart
│   ├── app_token_spacing.g.dart
│   ├── app_token_radius.g.dart
│   ├── app_token_font_families.g.dart
│   └── ...
└── theme/
    ├── app_colors.dart       # editable semantic layer, created only if missing
    ├── app_theme.dart        # editable app composition, created only if missing
    ├── app_typography.dart   # app-owned typography
    └── generated/
        ├── app_colors.g.dart
        └── app_theme.g.dart

tool/figma_tokens/generated/
└── figma_token_manifest.json
```

Colors are mode-specific. Structural tokens such as radius, spacing, font
families, typography, shadows, and durations remain shared and retain APIs such
as `AppTokenRadius.buttonRadiusLarge`. When both inputs exist, their non-color
paths and values must match; the converter fails instead of silently selecting
one theme.

Light and dark color paths must also have the same shape. Values may differ.
The generated mapping preserves the exported hierarchy:

```text
Background.bg-button-pressed
  -> AppTokenLightColors.background.bgButtonPressed
  -> AppColors.light.background.bgButtonPressed

Background.bg-button-pressed
  -> AppTokenDarkColors.background.bgButtonPressed
  -> AppColors.dark.background.bgButtonPressed
```

Generated `AppColors` preserves the exported paths, and generated `AppTheme`
registers its light/dark variants. These are inputs to the handwritten semantic
layer, not feature APIs. Import them with aliases only inside `core/theme`.
Following `flutter-apply-architecture-best-practices`, expose purpose-based
application names such as `context.appColors.text.primary`,
`context.appColors.surface.card`, and `context.appColors.action.primary`.

With default output paths, the converter creates `app_colors.dart` and
`app_theme.dart` only if absent. These are editable Material-semantic starters:
review and add explicit token mappings before using them for a product design.
Existing files are preserved byte-for-byte on every run. Typography,
spacing/radius scales, component states, and product-specific mappings remain
handwritten; they are not inferred from ambiguous exported names.

The tooling-only manifest maps exported Figma variable ids to generated
accessors (the variable name `appColors` below denotes the generated extension).
Resolve these through the handwritten mapping before feature implementation:

```json
{
  "VariableID:155:1525": {
    "tokenPath": "Text.tx-base-white",
    "dartAccessor": "appColors.text.txBaseWhite"
  }
}
```

The converter reads ids from `$extensions.com.figma.variableId` and native
Figma Variables API exports. Do not add the manifest to Flutter assets.

Wire the handwritten `core/theme/app_theme.dart` at app composition:

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: themeMode,
)
```

The converter does not infer `ColorScheme` fields, `TextTheme`, or component
themes from ambiguous names. Add such mappings only when the token contract
explicitly names those roles.

## Generated-file ownership

Every generated Dart file starts with:

```dart
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// Generated by convert_figma_tokens.py. Edit the JSON source and rerun instead.
// ignore_for_file: type=lint
```

Never edit generated files manually. Change JSON and rerun. Obsolete
`app_token_*.g.dart` files are removed only after their generated marker is
verified, handwritten collisions are never overwritten, and generated Dart is
formatted automatically with the project's resolved Dart SDK.

The input folders are tooling data, not Flutter assets. Never place them under
`flutter/assets`.

## Responsive dimensions

Use singular `AppTokenRadius`. With `flutter_screenutil_plus`:

- radius and scalar/generic spacing -> `.r`;
- horizontal, width, left, or right -> `.w`;
- vertical, height, top, or bottom -> `.h`;
- typography font size/letter spacing -> `.sp`;
- shadow X/Y -> `.w`/`.h`, blur/spread -> `.r`.

Responsive values are runtime getters:

```dart
abstract final class AppTokenRadius {
  static double get buttonRadiusLarge => 12.0.r;
}
```

Require `flutter_screenutil_plus` in `pubspec.yaml` and initialize
`ScreenUtilPlusInit` once at app composition using the real design canvas. Do
not invent a design size from token JSON.

## Supported formats and values

- Tokens Studio legacy `value`/`type`;
- DTCG `$value`/`$type`;
- Figma Variables API `variables`, `variableCollections`, and `valuesByMode`;
- sRGB colors, dimensions, strings/font families, booleans, typography, and
  drop shadows;
- DTCG path aliases and Figma variable aliases.

Unsupported values, duplicate paths, collisions, circular/unresolved aliases,
and non-sRGB color spaces fail explicitly. Use `--skip-unsupported` only after
reviewing every warning.

## Optional overrides

```bash
python3 .agents/skills/figma-mcp/scripts/convert_figma_tokens.py \
  --light-input-dir path/to/light-json \
  --dark-input-dir path/to/dark-json \
  --output-dir path/to/generated-tokens \
  --theme-output-dir path/to/generated-theme \
  --manifest-output path/to/figma_token_manifest.json
```

Paths are relative to the detected Flutter root unless absolute. Multi-mode API
exports select Light/Dark by folder, separately for each collection. Single-mode
collections keep their sole/default mode. Ambiguous names fail instead of taking
the same default for both folders. Use `--light-mode` and `--dark-mode` for custom
mode names/IDs, and repeatable `--collection` to filter API exports. `--mode` is
only for legacy direct mode.

Legacy direct mode remains available for a one-off combined file and does not
generate `ThemeData`:

```bash
python3 .agents/skills/figma-mcp/scripts/convert_figma_tokens.py \
  --input path/to/one.json \
  --input path/to/another.json \
  --output /tmp/app_tokens.g.dart
```

## Failure and output guarantees

Preflight checks all output ownership, ScreenUtil requirements and destination
collisions before replacements. All staged Dart is formatted first. Ordinary
commit I/O failures restore changed files; replacement is atomic per file, not
across the whole set. An OS/process crash during commit can require rerunning.
Existing handwritten files are never overwritten, including in direct mode.
Custom token/theme folders get relative imports derived from those folders.
Direct structural output requires `--flutter-root` for dependency/init checks.

`--theme-output-dir` changes only generated output. Custom output mode does not
create public adapters or clean up the default legacy folder.

For default output, migrate imports from
`core/design_system/theme/generated/` to `core/theme/generated/` once. The
converter refuses migration while Dart imports still reference either legacy
file. After all validation and formatting succeed, it removes only the two old
converter-owned `app_colors.g.dart` / `app_theme.g.dart` files. Handwritten
collisions fail before replacement. Other files are preserved.
