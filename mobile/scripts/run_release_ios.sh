#!/usr/bin/env bash

#
# Run a release build on the iPhone 14 Pro Max "Hoàng" against the dev
# backend.
#
# BASE_URL is compiled in via --dart-define and read by
# lib/core/config/app_config.dart — the same value the "DEBUG - DEV"
# configuration in .vscode/launch.json passes.
#
# The device is addressed by its UDID rather than its name: a name can be
# changed on the phone, and its accented letters do not always match
# byte-for-byte between tools.
#
# Usage:
#
#   bash scripts/run_release_ios.sh
#
# Disable terminal colors:
#
#   NO_COLOR=1 bash scripts/run_release_ios.sh
#

set -Eeuo pipefail

SCRIPT_DIR="$(
  cd "$(dirname "${BASH_SOURCE[0]}")/bootstrap" &&
    pwd
)"

# shellcheck source=bootstrap/lib.sh
source "$SCRIPT_DIR/lib.sh"

BASE_URL='https://api-lifelight-dev.geniport.com/api/v1'
DEVICE_NAME='Hoàng'
DEVICE_ID='00008120-001E618E02C0C01E'

print_help() {
  cat <<'EOF'
Usage:
  bash scripts/run_release_ios.sh

Builds the app in release mode with
  --dart-define=BASE_URL=https://api-lifelight-dev.geniport.com/api/v1
and installs and launches it on the iPhone 14 Pro Max "Hoàng"
(UDID 00008120-001E618E02C0C01E).

The phone must be connected (cable, or the same network with wireless
debugging), unlocked, and in Developer Mode.

Options:
  -h, --help
      Show this help.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      print_help
      exit 0
      ;;

    *)
      error "Unknown argument: $1"
      printf '\n'
      print_help
      exit 1
      ;;
  esac
done

[[ "$(uname -s)" == "Darwin" ]] ||
  die "iOS builds can only run on macOS."

require_command xcodebuild

printf '\n%s%s' "$COLOR_BOLD" "$COLOR_MAGENTA"
printf '========================================\n'
printf '  iOS Release Run\n'
printf '========================================\n'
printf '%s' "$COLOR_RESET"

info "BASE_URL: $BASE_URL"
info "Device: $DEVICE_NAME ($DEVICE_ID)"

step "Building and launching release build"

"${FLUTTER[@]}" run \
  --release \
  -d "$DEVICE_ID" \
  "--dart-define=BASE_URL=$BASE_URL"
