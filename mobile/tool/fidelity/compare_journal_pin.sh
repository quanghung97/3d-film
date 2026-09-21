#!/usr/bin/env bash
# Captures each journal PIN screen and diffs it against its Figma reference.
#
#   bash mobile/tool/fidelity/compare_journal_pin.sh
#
# Reads the cached Figma snapshot in .ui-workspace/journal-flow-g/ (gitignored,
# regenerate with the figma-mcp skill if it is missing) and writes captures and
# diffs alongside it.
#
# Each screen renders in its own `flutter test` process: the SVG decode keeps
# scheduling frames, so capturing several in one process hangs the binding.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
WS="$ROOT/.ui-workspace/journal-flow-g"
SCRIPTS="$ROOT/mobile/.agents/skills/figma-mcp/scripts"

# screen key -> Figma node id (audit §1.1)
SCREENS=(
  "setPin:860_9050"
  "confirmPin:860_9124"
  "enterPin:860_8765"
  "locked:325_3072"
  "forgotPin:331_9715"
)

mkdir -p "$WS/app_screenshots" "$WS/diff"

for entry in "${SCREENS[@]}"; do
  screen="${entry%%:*}"
  node="${entry##*:}"

  echo "=== $screen ($node) ==="
  (cd "$ROOT/mobile" && flutter test test/visual/journal_pin_render.dart \
    --dart-define=pinScreen="$screen" >/dev/null 2>&1)

  if [ ! -f "$WS/app_screenshots/$node.png" ]; then
    echo "  CAPTURE FAILED — no PNG written"
    continue
  fi

  python3 "$SCRIPTS/compare_screenshots.py" \
    --reference "$WS/figma_screenshots/$node.png" \
    --actual "$WS/app_screenshots/$node.png" \
    --output-dir "$WS/diff/$screen" \
    --channel-tolerance 8 2>&1 | python3 -c "
import json, sys
raw = sys.stdin.read()
try:
    start = raw.index('{')
    data = json.loads(raw[start:])
except ValueError:
    print('  ' + raw.strip().replace(chr(10), chr(10) + '  '))
    sys.exit(0)
print(f\"  changed: {data['changed_pixel_percentage']:.2f}%  \"
      f\"mean_delta: {data['mean_absolute_channel_difference']:.2f}  \"
      f\"bbox: {data['raw_difference_bounding_box']}\")
"
done

echo
echo "Overlays for visual inspection: $WS/diff/<screen>/overlay.png"
