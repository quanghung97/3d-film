#!/usr/bin/env bash

#
# Bootstrap a Flutter base project into a new Android/iOS application.
#
# By default, runs every step under scripts/bootstrap/ in order.
#
# Every step is standalone and idempotent, so if one step fails you can fix
# the issue and run only that step again.
#
# Usage:
#
#   cp .env.setup.example .env.setup
#   # Fill in .env.setup
#
#   bash scripts/bootstrap.sh
#
# Run a single step:
#
#   bash scripts/bootstrap.sh --android-identity
#   bash scripts/bootstrap.sh --ios-identity
#   bash scripts/bootstrap.sh --facebook
#   bash scripts/bootstrap.sh --write-dotenv
#   bash scripts/bootstrap.sh --firebase
#   bash scripts/bootstrap.sh --google-signin
#   bash scripts/bootstrap.sh --codegen
#   bash scripts/bootstrap.sh --icon-splash
#
# Underscore variants are also accepted:
#
#   bash scripts/bootstrap.sh --icon_splash
#
# Disable terminal colors:
#
#   NO_COLOR=1 bash scripts/bootstrap.sh
#
# Note:
# icon_splash.sh requires `flutter pub get` to have already run at least once,
# because it invokes flutter_launcher_icons and flutter_native_splash via
# `dart run`.
#

set -Eeuo pipefail

SCRIPT_DIR="$(
  cd "$(dirname "${BASH_SOURCE[0]}")/bootstrap" &&
    pwd
)"

# shellcheck source=bootstrap/lib.sh
source "$SCRIPT_DIR/lib.sh"

# shellcheck source=bootstrap/load_env.sh
source "$SCRIPT_DIR/load_env.sh"

# ---------------------------------------------------------------------------
# Shared warning collection
# ---------------------------------------------------------------------------

export BOOTSTRAP_WARNINGS_FILE

BOOTSTRAP_WARNINGS_FILE="$(
  mktemp "${TMPDIR:-/tmp}/flutter-bootstrap-warnings.XXXXXX"
)"

trap 'rm -f "$BOOTSTRAP_WARNINGS_FILE"' EXIT

# ---------------------------------------------------------------------------
# Step runner
# ---------------------------------------------------------------------------

run_step() {
  local script=$1
  local label=$2

  step "$label"

  if bash "$SCRIPT_DIR/$script.sh"; then
    success "$label completed"
  else
    error "$label failed"
    exit 1
  fi
}

run_all() {
  run_step "android_identity" "Android identity"
  run_step "ios_identity" "iOS identity"
  run_step "facebook" "Facebook configuration"
  run_step "write_dotenv" "Runtime .env"
  run_step "firebase" "Firebase configuration"
  run_step "google_signin" "Google Sign-In (iOS URL scheme)"
  run_step "codegen" "Flutter dependencies & code generation"
  run_step "icon_splash" "App icon & splash"
}

print_help() {
  cat <<'EOF'
Usage:
  bash scripts/bootstrap.sh [option]

Options:
  --android-identity
      Configure Android applicationId, namespace, app label and
      MainActivity package.

  --ios-identity
      Configure iOS PRODUCT_BUNDLE_IDENTIFIER and CFBundleDisplayName.

  --facebook
      Configure Facebook App ID for Android and iOS.

  --write-dotenv
      Generate runtime .env for flutter_dotenv.

  --firebase
      Configure Firebase / FlutterFire.

  --google-signin
      Apply the Google Sign-In iOS URL scheme from
      GoogleService-Info.plist's REVERSED_CLIENT_ID.

  --codegen
      Run flutter pub get and build_runner.

  --icon-splash
      Generate launcher icons and native splash.

  --all
      Run all bootstrap steps.

  -h, --help
      Show this help.

Underscore aliases are also supported:

  --android_identity
  --ios_identity
  --write_dotenv
  --google_signin
  --icon_splash

Examples:

  bash scripts/bootstrap.sh

  bash scripts/bootstrap.sh --icon-splash

  bash scripts/bootstrap.sh --firebase

  NO_COLOR=1 bash scripts/bootstrap.sh
EOF
}

# ---------------------------------------------------------------------------
# Bootstrap
# ---------------------------------------------------------------------------

banner

case "${1:-}" in
  "")
    run_all
    ;;

  --all)
    run_all
    ;;

  --android-identity|--android_identity)
    run_step "android_identity" "Android identity"
    ;;

  --ios-identity|--ios_identity)
    run_step "ios_identity" "iOS identity"
    ;;

  --facebook)
    run_step "facebook" "Facebook configuration"
    ;;

  --write-dotenv|--write_dotenv)
    run_step "write_dotenv" "Runtime .env"
    ;;

  --firebase)
    run_step "firebase" "Firebase configuration"
    ;;

  --google-signin|--google_signin)
    run_step "google_signin" "Google Sign-In (iOS URL scheme)"
    ;;

  --codegen)
    run_step "codegen" "Flutter dependencies & code generation"
    ;;

  --icon-splash|--icon_splash)
    run_step "icon_splash" "App icon & splash"
    ;;

  -h|--help)
    print_help
    exit 0
    ;;

  *)
    error "Unknown option: $1"
    printf '\n'
    print_help
    exit 1
    ;;
esac

# ---------------------------------------------------------------------------
# Final summary
# ---------------------------------------------------------------------------

printf '\n'

if [[ -s "$BOOTSTRAP_WARNINGS_FILE" ]]; then
  printf '%s%s⚠ Bootstrap completed with warnings%s\n' \
    "$COLOR_BOLD" \
    "$COLOR_YELLOW" \
    "$COLOR_RESET"

  while IFS= read -r warning; do
    printf '%s  •%s %s\n' \
      "$COLOR_YELLOW" \
      "$COLOR_RESET" \
      "$warning"
  done <"$BOOTSTRAP_WARNINGS_FILE"

  printf '\n'
  info "Review the warnings above and git diff."
else
  printf '%s%s✓ Bootstrap complete%s\n' \
    "$COLOR_BOLD" \
    "$COLOR_GREEN" \
    "$COLOR_RESET"

  detail "Review git diff before committing."
fi

cat <<'EOF'

Manual follow-ups:

  • Dart package rename in pubspec.yaml and package:mobile imports.
  • Remaining provider setup for Google/Facebook/Apple:
      credentials, capabilities, and provider consoles.
  • CI authentication:
      configure Firebase Application Default Credentials.

EOF