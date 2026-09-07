#!/usr/bin/env bash
#
# Bootstrap a Flutter base project into a new Android/iOS application.
# Runs every step under scripts/bootstrap/ in order. Each step is also a
# standalone, re-runnable script — if one step fails, fix the issue and
# re-run just that script (or re-run this file; every step is idempotent).
#
# Usage:
#   cp .env.setup.example .env.setup   # fill it in
#   bash scripts/bootstrap.sh
#
# Individual steps (all read .env.setup, all safe to re-run alone). Note
# icon_splash.sh needs `flutter pub get` to have already run at least once
# (codegen.sh, or a plain `flutter pub get`) since it invokes the
# flutter_launcher_icons/flutter_native_splash packages via `dart run`.
#   bash scripts/bootstrap/android_identity.sh   # applicationId/namespace, label, MainActivity package
#   bash scripts/bootstrap/ios_identity.sh       # PRODUCT_BUNDLE_IDENTIFIER, CFBundleDisplayName
#   bash scripts/bootstrap/facebook.sh           # Facebook App ID for Android + iOS
#   bash scripts/bootstrap/write_dotenv.sh       # writes the runtime .env (flutter_dotenv)
#   bash scripts/bootstrap/firebase.sh           # flutterfire configure (no-op if FIREBASE_PROJECT_ID is empty)
#   bash scripts/bootstrap/codegen.sh            # flutter pub get + build_runner
#   bash scripts/bootstrap/icon_splash.sh        # app icon + splash config, then generates both
#
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/bootstrap" && pwd)"
# shellcheck source=bootstrap/lib.sh
source "$SCRIPT_DIR/lib.sh"
# shellcheck source=bootstrap/load_env.sh
source "$SCRIPT_DIR/load_env.sh"

# Each step below runs as its own process (so a step can also be run
# standalone). Route their warn() calls into one shared file so this
# orchestrator can report "completed with warnings" once at the end.
export BOOTSTRAP_WARNINGS_FILE
BOOTSTRAP_WARNINGS_FILE="$(mktemp "${TMPDIR:-/tmp}/flutter-bootstrap-warnings.XXXXXX")"
trap 'rm -f "$BOOTSTRAP_WARNINGS_FILE"' EXIT

bash "$SCRIPT_DIR/android_identity.sh"
bash "$SCRIPT_DIR/ios_identity.sh"
bash "$SCRIPT_DIR/facebook.sh"
bash "$SCRIPT_DIR/write_dotenv.sh"
bash "$SCRIPT_DIR/firebase.sh"
bash "$SCRIPT_DIR/codegen.sh"
bash "$SCRIPT_DIR/icon_splash.sh"

printf '\nBootstrap complete'
if [[ -s "$BOOTSTRAP_WARNINGS_FILE" ]]; then
  printf ' with warnings:\n'
  sed 's/^/  - /' "$BOOTSTRAP_WARNINGS_FILE" >&2
  printf 'Review the warnings above and git diff.\n'
else
  printf '. Review git diff before committing.\n'
fi

cat <<'EOF'

Manual follow-ups:
- Dart package rename in pubspec.yaml and package:mobile imports.
- Remaining provider setup for Google/Facebook/Apple (credentials, capabilities, and provider consoles).
- CI authentication: configure Firebase Application Default Credentials.
EOF
