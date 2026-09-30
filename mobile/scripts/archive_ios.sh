#!/usr/bin/env bash

#
# Build a release iOS archive + IPA for a fixed deployment environment.
#
# BASE_URL is compiled in via --dart-define and read by
# lib/core/config/app_config.dart. It is baked into the binary, so a build
# cannot be re-pointed at another backend afterwards.
#
# Usage:
#
#    local | dev | prod
#
# Options:
#
#   --build-number <n>   Override the automatic build number and sync it to
#                        pubspec.yaml (CFBundleVersion).
#
#   --no-open            Do not open the archive in Xcode Organizer.
#
#   -h, --help           Show this help.
#
# Disable terminal colors:
#
#   NO_COLOR=1 bash scripts/archive_ios.sh dev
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

ENVIRONMENT=''
BASE_URL=''
BUILD_NUMBER=''
OPEN_XCODE=1

print_help() {
  cat <<'EOF'
Usage:
  bash scripts/archive_ios.sh <ENVIRONMENT> [options]

Arguments:
  ENVIRONMENT
      Deployment environment. Supported values: local, dev, prod.
      The corresponding API base URL is compiled into the build via
      --dart-define=BASE_URL.

Options:
  --build-number <n>
      Override the automatic build number and sync it to pubspec.yaml.
      Without this option, the build number is incremented by 1 from the
      current pubspec.yaml version.

  --no-open
      Do not open the archive in Xcode Organizer when the build finishes.

  -h, --help
      Show this help.

Examples:

  bash scripts/archive_ios.sh local

  bash scripts/archive_ios.sh dev --build-number 7

  NO_COLOR=1 bash scripts/archive_ios.sh prod --no-open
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
      [[ -z "$ENVIRONMENT" ]] ||
        die "ENVIRONMENT was already set to '$ENVIRONMENT'; unexpected argument: $1"

      ENVIRONMENT=$1
      shift
      ;;
  esac
done

# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------

if [[ -z "$ENVIRONMENT" ]]; then
  error "ENVIRONMENT is required."
  printf '\n'
  print_help
  exit 1
fi

case "$ENVIRONMENT" in
  local)
    BASE_URL='https://negotiate-destitute-suffice.ngrok-free.dev/api/v1'
    ;;
  dev)
    BASE_URL='https://api-lifelight-dev.geniport.com/api/v1'
    ;;
  prod)
    BASE_URL='https://api-lifelight-dev.geniport.com/api/v1'
    ;;
  *)
    die "ENVIRONMENT must be one of: local, dev, prod (got '$ENVIRONMENT')."
    ;;
esac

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

PUBSPEC_PATH="$ROOT_DIR/pubspec.yaml"
PUBSPEC_BUILD_NUMBER="$(
  sed -nE \
    's/^version:[[:space:]]*[0-9]+\.[0-9]+\.[0-9]+\+([0-9]+)[[:space:]]*$/\1/p' \
    "$PUBSPEC_PATH"
)"
[[ "$PUBSPEC_BUILD_NUMBER" =~ ^[0-9]+$ ]] ||
  die "Could not read the build number from $PUBSPEC_PATH. Expected version: x.y.z+n."

if [[ -z "$BUILD_NUMBER" ]]; then
  BUILD_NUMBER=$((10#$PUBSPEC_BUILD_NUMBER + 1))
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
info "Build number: $BUILD_NUMBER"

BUILD_ARGS=(
  build ipa
  --release
  "--dart-define=BASE_URL=$BASE_URL"
  --build-number "$BUILD_NUMBER"
)

step "Building release archive"

"${FLUTTER[@]}" "${BUILD_ARGS[@]}"

# ---------------------------------------------------------------------------
# Result
# ---------------------------------------------------------------------------

ARCHIVE_PATH="$ROOT_DIR/build/ios/archive/Runner.xcarchive"
IPA_DIR="$ROOT_DIR/build/ios/ipa"

[[ -d "$ARCHIVE_PATH" ]] ||
  die "Build reported success but $ARCHIVE_PATH does not exist."

sed_inplace -E \
  "s|^version: ([0-9]+\.[0-9]+\.[0-9]+)\+[0-9]+([[:space:]]*)$|version: \1+$BUILD_NUMBER\2|" \
  "$PUBSPEC_PATH"

UPDATED_BUILD_NUMBER="$(
  sed -nE \
    's/^version:[[:space:]]*[0-9]+\.[0-9]+\.[0-9]+\+([0-9]+)[[:space:]]*$/\1/p' \
    "$PUBSPEC_PATH"
)"
[[ "$UPDATED_BUILD_NUMBER" == "$BUILD_NUMBER" ]] ||
  die "Could not update the build number in $PUBSPEC_PATH."

success "Updated pubspec.yaml build number to $BUILD_NUMBER"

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
