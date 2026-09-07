---
name: figma-mcp
description: >
  Use when converting a Figma design into Flutter code from a Figma URL or node.
  Trigger for requests such as "implement this Figma screen", "convert this Figma
  design to Flutter", "match this UI to Figma", "pixel-perfect this screen", or any
  request requiring Flutter UI implementation from a Figma design/handoff. Uses the
  official Figma REST API through curl. Does not use Figma MCP tools or localhost
  services.
---

# Figma REST to Flutter

## Goal

Convert a Figma node into production-quality Flutter code while:

- using Figma as the visual source of truth;
- following the repository's existing architecture and design system;
- exporting only required assets;
- validating the implementation with controlled screenshots;
- reporting visual differences honestly.

Do not claim an implementation is pixel-perfect based only on visual inspection --
see `references/visual-verification.md` for how to measure and report this instead.

## Structure

```text
figma-mcp/
├── SKILL.md
├── scripts/
│   ├── parse_figma_url.py
│   ├── fetch_figma_node.sh
│   ├── inventory_figma_components.py
│   ├── summarize_figma_node.py
│   ├── export_figma_assets.py
│   ├── convert_figma_tokens.py
│   └── compare_screenshots.py
└── references/
    ├── component-reconstruction.md # dependency closure, semantics, naming, reuse
    ├── figma-properties.md      # how to read fills/effects/blend modes/text/auto-layout
    └── visual-verification.md   # how to normalize + interpret screenshot diffs
```

All scripts in `scripts/` are directly executable (`python3 scripts/x.py` /
`bash scripts/x.sh`) -- no copy/paste step needed.

## Convert a supplied token folder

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

Read `scripts/convert_figma_tokens.md` for mode/collection selection and the
supported values. The script recursively discovers `*.json`, emits
mode-specific color primitives plus shared structural primitives under
`lib/core/design_system/tokens/generated/`, and creates deterministic
`AppColors`/`AppTheme` files under
`lib/core/design_system/theme/generated/`. It may generate this semantic theme
layer because the directory names explicitly define `light` and `dark`, and the
mapping preserves exported group/property names without inventing Material
roles. Keep component tokens, component themes, `AppTypography`, and `App*`
widgets handwritten outside `generated/`. Never expose raw tokens to feature UI
or declare the token input folders as Flutter assets. Treat every file under
either `generated/` directory as replaceable output carrying the Freezed-style
`GENERATED CODE - DO NOT MODIFY BY HAND` preamble.

Also generate
`tool/figma_tokens/generated/figma_token_manifest.json`. It maps each exported
`com.figma.variableId`/Figma Variables API id to its token path and public Dart
accessor. This manifest is tooling metadata, not a Flutter asset.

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

At app composition, wire the available variants through
`MaterialApp.theme`/`darkTheme` and the application's chosen `themeMode`. Keep
that composition handwritten; the converter owns token/theme definitions, not
application startup behavior.

## Mandatory rules

These are non-negotiable because getting them wrong either breaks the workflow
for the next run or leaks a credential -- everything else in this skill is a
default you can deviate from with good reason.

1. Use only `https://api.figma.com`. The Figma MCP server caches its token at
   session startup and will 403 after rotation; other endpoints aren't
   guaranteed to have the same auth/rate-limit behavior.
2. Do not use Figma MCP tools, localhost proxies, browser scraping, or
   undocumented endpoints, for the same reason.
3. Read `FIGMA_API_KEY` from the env file at execution time -- don't cache it
   in a variable that outlives one script's scope.
4. Never print, hardcode, commit, or expose the token, including in error
   messages or logs.
5. Never declare the secret-bearing `.env.dev` under `flutter/assets` in
   `pubspec.yaml`; Git ignore does not prevent Flutter from bundling an asset.
6. Request only `file_content:read` scope unless a specific step genuinely
   needs more -- least privilege limits the blast radius if the token leaks.
7. Validate access by fetching the actual requested node, not `/v1/me` --
   `/v1/me` can succeed while the token still lacks access to this file.
8. Cache successful Figma responses in the workspace instead of re-fetching --
   the API is rate-limited (429) and the design doesn't change mid-task.
9. Inspect the Flutter repository's existing conventions before introducing
   new ones (see step 9) -- a skill-introduced pattern that fights the
   codebase creates cleanup work later.
10. Render the target Figma node as a PNG reference image (step 8) -- you need
   a real image to diff against, not just the JSON.
11. Run Flutter analysis and relevant tests (step 13) before reporting done.
12. Compare controlled, normalized screenshots before reporting completion
    (step 14) -- visual inspection alone misses small but real diffs.
13. Never claim exact pixel identity without the actual measurement from
    `compare_screenshots.py`.
14. When a node exposes `boundVariables`, resolve its variable ids through the
    generated token manifest and use the mapped public Dart accessor. Do not
    replace a real binding with hex/value matching.
15. Inventory the target subtree and fetch the complete local component/
    component-set dependency closure before implementation. A linked frame is
    an entry point, not proof that every definition has been inspected.
16. Treat generic or duplicate layer names as unresolved. Choose final Dart
    names from descriptions, properties, visible meaning, parent role, and
    repository vocabulary; never from node IDs, dimensions, or export order.

## Workflow

### 1. Resolve repository paths

```bash
REPO_ROOT="$(git rev-parse --show-toplevel)"

FLUTTER_ROOT="$REPO_ROOT/mobile"

SKILL_DIR="<path this skill is installed at>"
```

Confirm that `$FLUTTER_ROOT/pubspec.yaml` exists before continuing. If a
different repository layout is intentionally used, resolve the actual Flutter
package root and pass an explicit `FIGMA_ENV_FILE` in step 3.

### 2. Parse the Figma URL

```bash
eval "$(python3 "$SKILL_DIR/scripts/parse_figma_url.py" "$FIGMA_URL")"
```

Supports `/design/`, `/file/`, `/proto/`, and `/board/` URLs, and converts the
dash-separated node id from the browser (`523-2573`) to the colon form the
REST API expects (`523:2573`). If the URL has no `node-id`, ask the user which
node to target instead of guessing.

### 3. Resolve the token

Read the token from `.env.dev` in the repository's `mobile` package:

```text
<repo-root>/mobile/.env.dev
```

Resolve it once for the current command scope:

```bash
ENV_FILE="${FIGMA_ENV_FILE:-$FLUTTER_ROOT/.env.dev}"
```

The file must contain:

```dotenv
FIGMA_API_KEY=figd_xxxxxxxxx
```

Before any Figma request:

- If `mobile/.env.dev` does not exist, stop and ask the user to create it and
  add `FIGMA_API_KEY=<personal-access-token>`.
- If `.env.dev` exists but `FIGMA_API_KEY` is missing or empty, stop and ask the
  user to add it. Never invent a placeholder token and continue.
- Require `.env.dev` to be ignored by Git. Ask the user to add it to
  `.gitignore` if needed.
- Require the secret-bearing `.env.dev` to stay out of `pubspec.yaml` assets and
  application bundles. If the app currently loads `.env.dev` at runtime, ask
  the user to separate non-secret runtime configuration from the local tooling
  secret before adding `FIGMA_API_KEY`.
- Never print or paste the token into the conversation, commands, reports, or
  committed files.

Allow `FIGMA_ENV_FILE` only as an explicit override for an unusual repository
layout. Do not prefer it over the standard `.env.dev` location.

If a request fails with 403, stop and ask the user to replace the value in
`.env.dev` with a valid Figma Personal Access Token that has the minimum required
file-content read scope and access to the requested file. Do not retry the same
token repeatedly.

### 4. Determine the feature name and prepare the workspace

Infer `FEATURE` from the git branch name, the conversation, or the Figma
frame/page name -- ask the user only if none of those give a clear answer.
Don't reuse a feature name from a previous task.

```bash
FEATURE="<inferred-feature-name>"
WORKSPACE="$REPO_ROOT/.ui-workspace/$FEATURE"

mkdir -p \
  "$WORKSPACE/figma_json" \
  "$WORKSPACE/figma_screenshots" \
  "$WORKSPACE/figma_images" \
  "$WORKSPACE/app_screenshots" \
  "$WORKSPACE/diff" \
  "$WORKSPACE/reports"
```

Support Git worktrees (the exclude file lives under the real `.git` dir, not
necessarily `$REPO_ROOT/.git`):

```bash
GIT_DIR="$(git rev-parse --git-dir)"
EXCLUDE_FILE="$GIT_DIR/info/exclude"

mkdir -p "$(dirname "$EXCLUDE_FILE")"
touch "$EXCLUDE_FILE"

grep -qxF ".ui-workspace/" "$EXCLUDE_FILE" ||
  printf '%s\n' ".ui-workspace/" >> "$EXCLUDE_FILE"
```

### 5. Fetch the target node

```bash
bash "$SKILL_DIR/scripts/fetch_figma_node.sh" \
  --file-key "$FILE_KEY" \
  --node-id "$NODE_ID" \
  --output "$WORKSPACE/figma_json/node.json" \
  --env-file "$ENV_FILE"
```

Handles HTTP 400/403/404/429 with an actionable message and never prints the
token. If it succeeds once, reuse `node.json` for the rest of the task rather
than re-fetching (see mandatory rule 7).

### 6. Resolve component dependencies and names

```bash
python3 "$SKILL_DIR/scripts/inventory_figma_components.py" \
  --input "$WORKSPACE/figma_json/node.json" \
  --root-node-id "$NODE_ID" \
  --output "$WORKSPACE/reports/component_inventory.md" \
  --node-ids-output "$WORKSPACE/reports/component_ids-01.txt"
```

If the ID file is non-empty, fetch that local batch with
`fetch_figma_node.sh --node-ids-file`, save it as `components-01.json`, then
rerun the inventory with both `--input` files. Repeat with numbered cached
responses until the next ID file is empty. Inspect component-set variants,
instance properties, overrides, nested instances, and instance swaps. Never use
the current file key to fetch a remote library definition.

Read `references/component-reconstruction.md`. Before writing Flutter, assign
each significant node a reviewed semantic Dart name and disposition: existing
App* widget, new shared component, feature-local widget, asset, or ignored
system chrome. Generic names (`Frame`, `image 23`) and duplicate names
(`bottom-nav` wrapper plus instance) must be resolved from actual evidence.

### 7. Summarize the node

```bash
python3 "$SKILL_DIR/scripts/summarize_figma_node.py" \
  --input "$WORKSPACE/figma_json/node.json" \
  --node-id "$NODE_ID" \
  --token-manifest "$FLUTTER_ROOT/tool/figma_tokens/generated/figma_token_manifest.json" \
  --output "$WORKSPACE/reports/design_summary.md"
```

Use the summary for navigation and the full node JSON as the canonical
source of truth. When a property's meaning isn't obvious (gradients,
effects, blend modes, auto-layout, rich text), read
`references/figma-properties.md` before guessing.

If the manifest exists, every reported binding must resolve to its generated
public API, such as `appColors.text.txBaseWhite`. Treat an unresolved id as a
token-export mismatch and fix/regenerate the manifest before implementing the
property. If the design contains no binding metadata, use the resolved value as
an explicitly documented fallback; never invent a token name from a similar
hex value.

### 8. Render the Figma reference

```bash
python3 "$SKILL_DIR/scripts/export_figma_assets.py" \
  --file-key "$FILE_KEY" \
  --node-id "$NODE_ID" \
  --format png \
  --scale 2 \
  --env-file "$ENV_FILE" \
  --output-dir "$WORKSPACE/figma_screenshots" \
  --name reference
```

Do not convert this comparison reference to WebP -- it's a working artifact
for diffing, not a shipped asset.

### 9. Inspect Flutter conventions

Inspect before writing any code:

- theme and design tokens;
- typography and font registration;
- responsive sizing approach;
- asset generation;
- localization;
- state management;
- routing;
- previews and tests;
- similar existing widgets.

Do not introduce ScreenUtil, flutter_gen, Widgetbook, a new routing or state
management approach, or new design-token classes unless the repository
already uses them -- match what's there.

### 10. Map Figma to Flutter

Prefer semantic layouts:

- `Row`, `Column`, `Flex`, `Wrap`;
- `Stack` and `Positioned` for genuine overlap only;
- `Padding`, `SizedBox`, `Expanded`, `Flexible`;
- `LayoutBuilder`, `AspectRatio`, `ConstrainedBox`.

Classify each dimension as fixed, content-driven, constrained, proportional,
safe-area-dependent, or typography-scaled -- this determines whether it
should be a literal number, `Expanded`, a percentage-based layout, or
`MediaQuery`-derived.

Do not append `.r`, `.sp`, `.w`, or `.h` mechanically -- only where the
existing codebase's responsive sizing convention actually calls for it.

For fills, strokes, effects, blend modes, opacity, and text/auto-layout
properties, use `references/figma-properties.md` as the mapping reference
rather than guessing from the raw JSON field names.

### 11. Asset decisions

- Use Flutter primitives for simple shapes, dividers, gradients, shadows,
  and existing icons.
- Use SVG for simple, compatible vector assets.
- Use raster images for photos, image fills, blur-heavy artwork, complex
  masks, and unsupported SVG effects.
- Do not export normal UI text as an image.
- Do not force every PNG to WebP -- preserve PNG where exact alpha,
  screenshots, goldens, icons, splash assets, or a platform requirement
  needs it.

### 12. Implement

- preserve existing architecture;
- reuse shared widgets and matching tokens;
- use `const` where valid;
- support localization and realistic (non-placeholder) text;
- account for safe areas;
- avoid clipping and overflow;
- avoid unrelated refactors;
- do not hardcode dynamic business data.
- implement reviewed reusable leaf components before composing their screen;
- preserve component-set variants as typed parameters/state instead of one
  widget class per visual variant.

### 13. Analyze and test

```bash
cd "$FLUTTER_ROOT"
flutter analyze
flutter test
```

Use the repository's configured Flutter launcher (for example `fvm flutter`)
when one exists. Run targeted tests for the touched widget/feature first when
available, then the full suite.

### 14. Capture and compare

Capture the simulator:

```bash
xcrun simctl io booted screenshot "$WORKSPACE/app_screenshots/app.png"
```

Before comparing, normalize both images to the same canvas (crop OS chrome,
match pixel density) -- see `references/visual-verification.md` for exactly
how, and for how to read the resulting diff. `compare_screenshots.py`
intentionally refuses to run on mismatched image sizes rather than silently
resizing.

```bash
python3 "$SKILL_DIR/scripts/compare_screenshots.py" \
  --reference "$WORKSPACE/figma_screenshots/reference_normalized.png" \
  --actual "$WORKSPACE/app_screenshots/app_normalized.png" \
  --output-dir "$WORKSPACE/diff" \
  --channel-tolerance 8
```

Fix differences in this order (cheap, high-impact fixes first):

1. viewport and safe area;
2. parent layout and major positioning;
3. dimensions and alignment;
4. padding and gaps;
5. typography;
6. colors and opacity;
7. borders and radii;
8. gradients and shadows;
9. assets;
10. minor rasterization.

## Completion criteria

- local component/component-set dependency closure is complete;
- every significant generic/duplicate layer has a reviewed semantic Dart name
  and reuse disposition backed by evidence;
- no unexplained layout displacement;
- no missing content, clipping, or overflow;
- typography, colors, opacity, borders, and radii match;
- `flutter analyze` and relevant tests pass;
- screenshot capture conditions are documented (device/simulator, OS
  chrome cropped, scale used);
- remaining visual differences are explained, not hidden.

Suggested starting target:

```text
Changed pixels <= 1% after a small anti-aliasing tolerance
Zero unexplained layout displacement
```

Prefer completion wording like:

```text
Verified against the Figma render using a documented visual-diff tolerance
(N% changed pixels at tolerance T). [Any remaining known difference and why.]
```

rather than an unqualified "pixel-perfect."

## Common mistakes

| Mistake | Fix |
|---|---|
| Using `mcp__figma__*` tools | Use the REST API via the scripts in this skill -- MCP caches a stale token and 403s |
| `mobile/.env.dev` or `FIGMA_API_KEY` is missing | Stop and ask the user to add it; do not invent or expose a token |
| Secret-bearing `mobile/.env.dev` is listed as a Flutter asset | Stop and separate public runtime config from the local Figma secret; never bundle the token |
| Repository uses a nonstandard Flutter package location | Resolve its `pubspec.yaml` and set `FIGMA_ENV_FILE` explicitly |
| Hardcoding or logging the token | Read it fresh from the env file each run; never echo it |
| Using a `node-id` with a dash in an API call | `parse_figma_url.py` converts it automatically -- don't hand-edit URLs |
| Re-fetching the same node repeatedly | Reuse the cached `node.json` in the workspace |
| Coding only from the parent frame/render | Inventory descendants, fetch local component definitions/sets to closure, then implement |
| Copying `Frame`, `image 23`, or duplicate `bottom-nav` into Dart names | Resolve semantic role from description, properties, content, parent context, and node type |
| Treating a wrapper and same-named instance as one node | Inspect types, bounds, children, `componentId`, properties, and overrides separately |
| Reusing `FEATURE` from a previous task | Re-infer it from the current branch/conversation each time |
| Resizing mismatched screenshots to force a comparison | Normalize per `references/visual-verification.md`; don't let the script silently resize |
| Claiming "pixel-perfect" without running `compare_screenshots.py` | Always report the measured percentage and tolerance |
| Skipping `const` constructors | Add `const` wherever valid |
| Converting every exported PNG to WebP without exception | Keep PNG where alpha/platform requirements need it |
| Introducing ScreenUtil/new token classes into a repo that doesn't use them | Match existing repo conventions (step 9) |
