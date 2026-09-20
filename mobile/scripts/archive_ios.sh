#!/usr/bin/env bash

#
# Build a release iOS archive + IPA with a caller-supplied BASE_URL.
#
# BASE_URL is compiled in via --dart-define and read by
# lib/core/config/app_config.dart. It is baked into the binary, so a build
# cannot be re-pointed at another backend afterwards.
#
# Usage:
#
#    https://api.example.com/api/v1
#
# Options:
#
#   --build-number <n>   Override the build number (CFBundleVersion).
#                        App Store Connect rejects a duplicate build number.
#
#   --no-open            Do not open the archive in Xcode Organizer.
#
#   -h, --help           Show this help.
#
# Disable terminal colors:
#
#   NO_COLOR=1 bash scripts/archive_ios.sh https://api.example.com/api/v1
#

set -Eeuo pipefail

SCRIPT_DIR="$(
  cd "$(dirname "${BASH_SOURCE[0]}")/bootstrap" &&
    pwd
)"

# shellcheck source=bootstrap/lib.shbash scripts/archive_ios.sh
source "$SCRIPT_DIR/lib.sh"

# ---------------------------------------------------------------------------
# Arguments
# ---------------------------------------------------------------------------

BASE_URL=''
BUILD_NUMBER=''
OPEN_XCODE=1

print_help() {
  cat <<'EOF'
Usage:
  bash scripts/archive_ios.sh <BASE_URL> [options]

Arguments:
  BASE_URL
      API base URL compiled into the build via --dart-define,
      for example https://api.example.com/api/v1

Options:
  --build-number <n>
      Override the build number (CFBundleVersion). App Store Connect
      rejects a build number that was already uploaded.

  --no-open
      Do not open the archive in Xcode Organizer when the build finishes.

  -h, --help
      Show this help.

Examples:

  bash scripts/archive_ios.sh https://api.example.com/api/v1

  bash scripts/archive_ios.sh https://api.example.com/api/v1 --build-number 7

  NO_COLOR=1 bash scripts/archive_ios.sh https://api.example.com/api/v1 --no-open
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build-number|--build_number)
      [[ $# -ge 2 ]] || die "--build-number requires a value."
      BUILD_NUMBER=$2
      shift 2
      ;;

    --no-open|--no_open)
      OPEN_XCODE=0
      shift
      ;;

    -h|--help)
      print_help
      exit 0
      ;;

    -*)
      error "Unknown option: $1"
      printf '\n'
      print_help
      exit 1
      ;;

    *)
      [[ -z "$BASE_URL" ]] ||
        die "BASE_URL was already set to '$BASE_URL'; unexpected argument: $1"

      BASE_URL=$1
      shift
      ;;
  esac
done

# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------

if [[ -z "$BASE_URL" ]]; then
  error "BASE_URL is required."
  printf '\n'
  print_help
  exit 1
fi

reject_line_breaks BASE_URL

case "$BASE_URL" in
  https://*)
    ;;
  http://*)
    warn "BASE_URL uses http://. iOS App Transport Security blocks cleartext requests unless an ATS exception is configured."
    ;;
  *)
    die "BASE_URL must start with http:// or https:// (got '$BASE_URL')."
    ;;
esac

if [[ -n "$BUILD_NUMBER" ]]; then
  [[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]] ||
    die "--build-number must be a positive integer (got '$BUILD_NUMBER')."
fi

[[ "$(uname -s)" == "Darwin" ]] ||
  die "iOS archives can only be built on macOS."

require_command xcodebuild

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------

banner_archive() {
  printf '\n%s%s' "$COLOR_BOLD" "$COLOR_MAGENTA"
  printf '========================================\n'
  printf '  iOS Archive\n'
  printf '========================================\n'
  printf '%s' "$COLOR_RESET"
}

banner_archive

info "BASE_URL: $BASE_URL"

BUILD_ARGS=(
  build ipa
  --release
  "--dart-define=BASE_URL=$BASE_URL"
)

if [[ -n "$BUILD_NUMBER" ]]; then
  info "Build number: $BUILD_NUMBER"
  BUILD_ARGS+=(--build-number "$BUILD_NUMBER")
fi

step "Building release archive"

"${FLUTTER[@]}" "${BUILD_ARGS[@]}"

# ---------------------------------------------------------------------------
# Result
# ---------------------------------------------------------------------------

ARCHIVE_PATH="$ROOT_DIR/build/ios/archive/Runner.xcarchive"
IPA_DIR="$ROOT_DIR/build/ios/ipa"

[[ -d "$ARCHIVE_PATH" ]] ||
  die "Build reported success but $ARCHIVE_PATH does not exist."

success "Archive: $ARCHIVE_PATH"

if [[ -d "$IPA_DIR" ]]; then
  detail "IPA: $IPA_DIR"
fi

if [[ "$OPEN_XCODE" -eq 1 ]]; then
  step "Opening Xcode Organizer"

  if open -a Xcode "$ARCHIVE_PATH"; then
    success "Archive opened; use Distribute App to upload"
  else
    warn "Could not open Xcode. Open $ARCHIVE_PATH manually, or drag the IPA into Transporter."
  fi
fi

printf '\n'

if [[ "${HAD_WARNINGS:-0}" -eq 1 ]]; then
  printf '%s%s⚠ Archive completed with warnings%s\n' \
    "$COLOR_BOLD" \
    "$COLOR_YELLOW" \
    "$COLOR_RESET"
else
  printf '%s%s✓ Archive complete%s\n' \
    "$COLOR_BOLD" \
    "$COLOR_GREEN" \
    "$COLOR_RESET"
fi
