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
- mapping every requested section to its exact Figma nodes and Flutter files;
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
│   ├── figma_env.py
│   ├── requirements.txt
│   ├── fetch_figma_node.sh
│   ├── inventory_figma_components.py
│   ├── summarize_figma_node.py
│   ├── export_figma_assets.py
│   ├── convert_figma_tokens.py
│   └── compare_screenshots.py
├── tests/test_figma_tools.py
└── references/
    ├── section-handoff.md
    ├── token-conversion.md
    ├── component-reconstruction.md # dependency closure, semantics, naming, reuse
    ├── figma-properties.md      # how to read fills/effects/blend modes/text/auto-layout
    └── visual-verification.md   # how to normalize + interpret screenshot diffs
```

All scripts in `scripts/` are directly executable (`python3 scripts/x.py` /
`bash scripts/x.sh`) -- no copy/paste step needed.

## Convert supplied token folders

For token exports, read [token-conversion.md](references/token-conversion.md)
and [converter CLI](scripts/convert_figma_tokens.md). This local conversion does
not require a Figma token or API request. Keep this branch separate from node
implementation and preserve the existing theme at app composition.
Generate wiring under `lib/core/theme/generated/` and retain the handwritten
semantic layer in `lib/core/theme/`, following
`flutter-apply-architecture-best-practices`. Default generation scaffolds
missing color/theme adapters once; subsequent runs never overwrite them.

## Tooling prerequisites and checks

Use Python 3.10+ with dependencies from `scripts/requirements.txt` (Pillow and
PyYAML), Git and curl. Install in an isolated tooling environment, not app assets:

```bash
python3 -m venv /tmp/figma-tools-venv
source /tmp/figma-tools-venv/bin/activate
python -m pip install -r "$SKILL_DIR/scripts/requirements.txt"
python -m unittest discover -s "$SKILL_DIR/tests" -v
```

Resolve `SKILL_DIR` first. Use the same interpreter for scripts and tests. Token
conversion also needs the pinned Dart formatter and, for structural tokens,
`flutter_screenutil_plus` plus `ScreenUtilPlusInit` with the actual canvas.

## Mandatory rules

These are non-negotiable because getting them wrong either breaks the workflow
for the next run, leaks a credential, or violates design fidelity. Workflow
examples outside these rules are defaults that can be adapted with good reason.

1. Send authenticated API requests only to `https://api.figma.com`. Download
   exported assets from URLs returned by that API without forwarding the token.
2. Use this project's REST workflow rather than Figma MCP tools, localhost
   proxies, browser scraping, or undocumented endpoints.
3. Read `FIGMA_API_KEY` from `.env.dev` or fallback `~/.zshrc` at execution time -- don't cache it
   in a variable that outlives one script's scope.
4. Never print, hardcode, commit, or expose the token, including in error
   messages or logs.
5. Never declare the secret-bearing `.env.dev` under `flutter/assets` in
   `pubspec.yaml`; Git ignore does not prevent Flutter from bundling an asset.
6. Request only `file_content:read` scope unless a specific step genuinely
   needs more -- least privilege limits the blast radius if the token leaks.
7. Validate access by fetching the actual requested node, not `/v1/me` --
   `/v1/me` can succeed while the token still lacks access to this file.
8. Cache successful Figma responses for a coherent design snapshot. Record fetch
   time/version; refresh explicitly when the requested design changes and
   revalidate affected references and dependencies. Respect HTTP 429 retry guidance.
9. Inspect the Flutter repository's existing conventions before introducing
   new ones (see step 9) -- a skill-introduced pattern that fights the
   codebase creates cleanup work later.
10. Render the target Figma node as a PNG reference image (step 8) -- you need
   a real image to diff against, not just the JSON.
11. Run Flutter analysis and relevant tests (step 13) before reporting done.
12. Compare controlled, normalized screenshots before reporting completion
    (step 14), then open the 50/50 overlay and difference evidence. Producing
    files alone does not complete visual verification.
13. Never claim exact pixel identity without the actual measurement from
    `compare_screenshots.py`.
14. When a node exposes `boundVariables`, resolve its variable ids through the
    generated token manifest, then trace the handwritten semantic mapping to
    the application-facing Dart accessor. Do not expose generated Figma field
    names to feature UI or replace a real binding with hex/value matching.
15. Inventory the target subtree and fetch the complete local component/
    component-set dependency closure before implementation. A linked frame is
    an entry point, not proof that every definition has been inspected.
16. Treat generic or duplicate layer names as unresolved. Choose final Dart
    names from descriptions, properties, visible meaning, parent role, and
    repository vocabulary; never from node IDs, dimensions, or export order.
17. Maintain a section-level handoff report using
    `references/section-handoff.md`. Link each requested section and each reused
    or new component to its verified Figma source and implementation. A parent
    screen link alone is insufficient.

18. Follow [Figma → Flutter token fidelity](../../rules/figma-flutter-tokens.md)
    for every text style and color. Preserve exact variants and bindings; never
    approximate missing mappings with local overrides or guessed opacity.

## Workflow

### 1. Resolve repository paths

```bash
REPO_ROOT="$(git rev-parse --show-toplevel)"

FLUTTER_ROOT="$REPO_ROOT/mobile"

# Standalone mobile checkout (this repository).
if [ ! -f "$FLUTTER_ROOT/pubspec.yaml" ] && [ -f "$REPO_ROOT/pubspec.yaml" ]; then
  FLUTTER_ROOT="$REPO_ROOT"
fi

SKILL_DIR="<path this skill is installed at>"
```

Confirm that `$FLUTTER_ROOT/pubspec.yaml` exists before continuing. If a
different repository layout is intentionally used, resolve the actual Flutter
package root. Always pass the resolved `ENV_FILE` to request scripts, since their
default assumes a parent repository containing `mobile/`.

### 2. Parse the Figma URL

```bash
eval "$(python3 "$SKILL_DIR/scripts/parse_figma_url.py" "$FIGMA_URL")"
```

Supports `/design/`, `/file/`, `/proto/`, and `/board/` URLs, and converts the
dash-separated node id from the browser (`523-2573`) to the colon form the
REST API expects (`523:2573`). If the URL has no `node-id`, ask the user which
node to target instead of guessing.

### 3. Resolve the token

Both fetch and export use `scripts/figma_env.py`. Resolve credentials at execution
time in this order:

1. `FIGMA_API_KEY` in `.env.dev` next to the mobile package's `pubspec.yaml`
   (`<repo-root>/.env.dev` for this standalone checkout).
2. If that file or key is absent/empty, a literal `FIGMA_API_KEY` assignment in
   `~/.zshrc`, such as `export FIGMA_API_KEY="..."`.

```bash
ENV_FILE="${FIGMA_ENV_FILE:-$FLUTTER_ROOT/.env.dev}"
```

`--env-file` selects the first candidate; fallback still applies if it has no key.
Read only the assignment; do not source `.zshrc` or execute shell expressions.
Unexported literal assignments, quotes, a trailing semicolon and comments work.
Duplicate/malformed assignments fail with no token value in diagnostics.

A secret-bearing project env file must be untracked, Git-ignored and absent from
Flutter assets. A rejected env guard must not silently fall back to `.zshrc`.
The shell file is outside project credential storage and does not need project
Git ignore; it must not be bundled either. Never copy its key into the repository.
If neither source has a key, ask the user to add it to one of those locations.
Never print, paste, cache or commit the token. Report only the selected source path.

If the request returns 403, report the selected source and request correction of
its token/access scope (`file_content:read`); do not retry the same token or
silently switch to another credential after an authentication failure.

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
EXCLUDE_FILE="$(git rev-parse --git-path info/exclude)"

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

Read `references/section-handoff.md` and start
`$WORKSPACE/reports/implementation_report.md`. Map every requested section to
verified node IDs from the fetched JSON. If a section spans multiple nodes or
states, record them separately. Resolve unclear scope before coding that section;
continue with other sections whose source is known.

```bash
python3 "$SKILL_DIR/scripts/inventory_figma_components.py" \
  --input "$WORKSPACE/figma_json/node.json" \
  --root-node-id "$NODE_ID" \
  --output "$WORKSPACE/reports/component_inventory.md" \
  --node-ids-output "$WORKSPACE/reports/component_ids-01.txt"
```

If the report contains unknown-source dependencies, resolve their metadata; an
empty ID file does not establish completion. If the ID file is non-empty, fetch that local batch with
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
Record the component source links, reuse/new decision, variant mapping, and
planned Dart paths in the implementation report before composing the section.

### 7. Summarize the node

```bash
MANIFEST="$FLUTTER_ROOT/tool/figma_tokens/generated/figma_token_manifest.json"
MANIFEST_ARGS=()
if [ -f "$MANIFEST" ]; then
  MANIFEST_ARGS+=(--token-manifest "$MANIFEST")
fi
python3 "$SKILL_DIR/scripts/summarize_figma_node.py" \
  --input "$WORKSPACE/figma_json/node.json" \
  --node-id "$NODE_ID" \
  ${MANIFEST_ARGS[@]+"${MANIFEST_ARGS[@]}"} \
  --output "$WORKSPACE/reports/design_summary.md"
```

Use the summary for navigation and the full node JSON as the canonical
source of truth. When a property's meaning isn't obvious (gradients,
effects, blend modes, auto-layout, rich text), read
`references/figma-properties.md` before guessing.

If the manifest is missing and the node has bindings, resolve/export those tokens
before implementation; inspect the report without a manifest only to diagnose.
A node without bindings can proceed with documented resolved values.
If the manifest exists, every reported binding must resolve to its generated
accessor and its handwritten application-facing mapping. Treat an unresolved id as a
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

Use [UI skill coverage](../../rules/ui-verification.md) before coding. Record
applicable skills and actual source APIs, or a reason for each inapplicable
concern, in the existing implementation report. In particular, consuming an
existing BLoC still activates state review; a new text-bearing screen activates
localization review. Reuse already-read skill content.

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

For this repository, apply
[responsive-screenutil-rule](../responsive-screenutil-rule/SKILL.md): custom
horizontal/vertical/symmetric design values use `.w`/`.h`/`.r`, typography uses
semantic AppTypography with `.sp` centrally, and already-scaled tokens/measured
constraints are not scaled again. A Figma reference dimension is not permission
to leave raw design pixels in layout or animation endpoints. Record intentional
unscaled exceptions. Apply
[feature-folder-structure-rule](../feature-folder-structure-rule/SKILL.md) to
screen-owned sections before composing them. Constraints and visual fidelity do
not waive either repository contract.

For fills, strokes, effects, blend modes, opacity, and text/auto-layout
properties, use `references/figma-properties.md` as the mapping reference
rather than guessing from the raw JSON field names.

### 11. Asset decisions

- Use Flutter primitives for simple shapes, dividers, gradients, shadows,
  and existing icons.
- Format priority for exported icons/images: **SVG first, then WebP, then
  PNG.** Export SVG when the node is a compatible vector (icons, simple
  illustrations, unsupported-alpha-free shapes). When the content must be
  raster (photos, image fills, blur-heavy artwork, complex masks, or SVG
  effects Flutter can't render), export PNG via `export_figma_assets.py`
  (the Figma REST API has no WebP render format) and convert that PNG to
  WebP with `cwebp` (e.g. `-q 100` for lossless-equivalent quality) before
  adding it to `assets/`. Ship the PNG only when WebP cannot represent the
  asset correctly or an existing exception applies (exact alpha precision,
  screenshots/goldens used for pixel diffing, launcher icon/splash assets
  required by `flutter_launcher_icons`/`flutter_native_splash`, or another
  concrete platform requirement) -- record which exception applies.
- Do not export normal UI text as an image.

### 12. Write tests, verify RED, then implement

Read [the mobile testing contract](../../rules/testing.md),
`flutter-add-widget-test`, and `flutter-add-integration-test` before UI work.
Map each section/state to behavioral widget tests and the affected integration
journey. Define keys in `lib/presentation/<feature_name>/keys/<feature_name>_key.dart`
and use `find.byKey` in tests. Write these tests before UI; run focused tests to
verify behavioral RED, then implement to GREEN. Missing device access does not
prevent writing integration tests; record the blocked run and obtain widget RED.
Attach keys to every targeted widget, including fields, actions, state feedback,
and scrollables. Screenshots, previews, and golden comparisons do not replace
widget/integration behavior tests.


- At each section's composition site, place
  `//* <Section Name> Section: <short description>` immediately before its
  widget entry. Use the section name from the handoff report and describe its
  purpose briefly. See `references/section-handoff.md` for the exact layout.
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
when one exists. Run targeted tests for the touched widget/feature during iteration, then the
required final full suite once on the final relevant code. Reuse still-valid
results; rerun affected checks after subsequent changes. Run the affected integration journey explicitly with
`flutter test integration_test/<feature_name>/<journey>_test.dart -d <device-id>`
plus the actual flavor/defines when needed; `flutter test` alone does not prove
device integration coverage. Record RED/GREEN commands and any blocked run.

### 14. Capture and compare

Verify every requested section/state using the report's source mapping. Capture
it in screen context and compare section crops as well, so a small incorrect
section cannot disappear inside a whole-screen percentage. Record crop bounds.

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
  --channel-tolerance 8 \
  --alpha 0.5
```

Open the normalized reference, actual screenshot, `overlay.png`, and
`threshold_mask.png` with the available image viewer. Inspect the overlay at
native resolution (and zoom/crop suspect areas): doubled edges reveal displacement,
baseline/line-wrap differences reveal typography issues. Read `metrics.json` too;
a low whole-screen changed-pixel percentage does not excuse a wrong small control.
Follow the correction loop in `references/visual-verification.md`. Record the
inspected artifact paths and observations, not just a claim that comparison ran.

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

- every requested section/state has verified Figma links, implementation paths,
  component mappings, and visual evidence in `implementation_report.md`;
- local component/component-set dependency closure is complete;
- every significant generic/duplicate layer has a reviewed semantic Dart name
  and reuse disposition backed by evidence;
- no unexplained layout displacement;
- no missing content, clipping, or overflow;
- typography, colors, opacity, borders, and radii match;
- exported icons/images follow the SVG -> WebP -> PNG priority, with any PNG
  choice tied to a documented exception (step 11);
- `flutter analyze` and relevant tests pass;
- screenshot capture conditions are documented (device/simulator, OS
  chrome cropped, scale used);
- the UI skill coverage matrix is checked against the final diff;
- overlay and difference artifacts were opened and inspected for each requested
  state and section, with findings and recapture evidence recorded;
- remaining visual differences are explained, not hidden.

The target is full fidelity for every requested section. The following is only
an iteration checkpoint, not acceptance of a request for 100% fidelity:

```text
Changed pixels <= 1% after a small anti-aliasing tolerance
Zero unexplained layout displacement
```

For exact pixel identity, also run the comparison with `--channel-tolerance 0`
in a separate output directory for each section/state. Require zero changed
pixels and no excluded design content; qualify the claim with the tested canvas
and environment. A tolerance-based pass is not 100% identity. Keep any remaining
differences or unavailable captures explicitly open in the report; do not mark
the exact-match target achieved. Link the report in the final handoff, with a
compact section/node/status table.

Prefer completion wording like:

```text
Verified against the Figma render using a documented visual-diff tolerance
(N% changed pixels at tolerance T). [Any remaining known difference and why.]
```

rather than an unqualified "pixel-perfect."

## Common mistakes

| Mistake | Fix |
|---|---|
| Using `mcp__figma__*` tools | Use the REST API via the scripts in this skill -- the project standardizes on REST |
| `.env.dev` or its key is missing/empty | Try the literal key in `~/.zshrc`; ask only if both sources lack a key |
| Secret-bearing `mobile/.env.dev` is listed as a Flutter asset | Stop and separate public runtime config from the local Figma secret; never bundle the token |
| Repository uses a nonstandard Flutter package location | Resolve its `pubspec.yaml` and set `FIGMA_ENV_FILE` explicitly |
| Hardcoding or logging the token | Read the selected source fresh each run; never echo it |
| Using a `node-id` with a dash in an API call | `parse_figma_url.py` converts it automatically -- don't hand-edit URLs |
| Re-fetching the same node repeatedly | Reuse the cached `node.json` in the workspace |
| Coding only from the parent frame/render | Inventory descendants, fetch local component definitions/sets to closure, then implement |
| Copying `Frame`, `image 23`, or duplicate `bottom-nav` into Dart names | Resolve semantic role from description, properties, content, parent context, and node type |
| Treating a wrapper and same-named instance as one node | Inspect types, bounds, children, `componentId`, properties, and overrides separately |
| Reusing `FEATURE` from a previous task | Re-infer it from the current branch/conversation each time |
| Resizing mismatched screenshots to force a comparison | Normalize per `references/visual-verification.md`; don't let the script silently resize |
| Claiming "pixel-perfect" without running `compare_screenshots.py` | Always report the measured percentage and tolerance |
| Skipping `const` constructors | Add `const` wherever valid |
| Exporting a raster asset as PNG by default | Use the SVG -> WebP -> PNG priority (step 11); PNG only for a documented exception |
| Exporting a compatible vector node as PNG/WebP | Export SVG first when the node is vector-compatible |
| Introducing ScreenUtil/new token classes into a repo that doesn't use them | Match existing repo conventions (step 9) |
