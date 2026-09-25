#!/usr/bin/env bash
# Captures journal screens and diffs each against its Figma reference.
#
#   bash mobile/tool/fidelity/compare_journal.sh            # every group
#   bash mobile/tool/fidelity/compare_journal.sh pin        # PIN screens only
#   bash mobile/tool/fidelity/compare_journal.sh list       # list/calendar only
#
# Reads the cached Figma snapshot in .ui-workspace/journal-flow-g/ (gitignored,
# regenerate with the figma-mcp skill if it is missing) and writes captures and
# diffs alongside it.
#
# Each screen renders in its own `flutter test` process: the SVG decode keeps
# scheduling frames, so capturing several in one process hangs the binding.
# Budget roughly a minute per screen.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
WS="$ROOT/.ui-workspace/journal-flow-g"
SCRIPTS="$ROOT/mobile/.agents/skills/figma-mcp/scripts"
GROUP="${1:-all}"

# group | screen key | Figma node id (audit §1.1 / §1.2) | harness | define
SCREENS=(
  "pin|setPin|860_9050|test/visual/journal_pin_render.dart|pinScreen"
  "pin|confirmPin|860_9124|test/visual/journal_pin_render.dart|pinScreen"
  "pin|enterPin|860_8765|test/visual/journal_pin_render.dart|pinScreen"
  "pin|locked|325_3072|test/visual/journal_pin_render.dart|pinScreen"
  "pin|forgotPin|331_9715|test/visual/journal_pin_render.dart|pinScreen"
  "list|list|332_9769|test/visual/journal_list_render.dart|listScreen"
  "list|listEmpty|363_11819|test/visual/journal_list_render.dart|listScreen"
  "list|calendarEmpty|363_12018|test/visual/journal_list_render.dart|listScreen"
  "list|calendar|341_10344|test/visual/journal_list_render.dart|listScreen"
)

mkdir -p "$WS/app_screenshots" "$WS/diff"

for entry in "${SCREENS[@]}"; do
  IFS='|' read -r group screen node harness define <<<"$entry"
  [ "$GROUP" = "all" ] || [ "$GROUP" = "$group" ] || continue

  if [ ! -f "$ROOT/mobile/$harness" ]; then
    echo "=== $screen ($node) === SKIPPED — $harness not present yet"
    continue
  fi

  echo "=== $screen ($node) ==="
  rm -f "$WS/app_screenshots/$node.png"
  (cd "$ROOT/mobile" && flutter test "$harness" \
    --dart-define="$define=$screen" >/dev/null 2>&1)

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
    data = json.loads(raw[raw.index('{'):])
except ValueError:
    print('  ' + raw.strip().replace(chr(10), chr(10) + '  '))
    sys.exit(0)
print(f\"  changed: {data['changed_pixel_percentage']:.2f}%  \"
      f\"mean_delta: {data['mean_absolute_channel_difference']:.2f}\")
"
done

echo
echo "Overlays for visual inspection: $WS/diff/<screen>/overlay.png"
