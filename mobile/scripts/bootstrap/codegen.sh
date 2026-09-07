#!/usr/bin/env bash
# Runs `flutter pub get` and (if declared) `build_runner build`. Safe to
# re-run on its own:
#   bash scripts/bootstrap/codegen.sh
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

echo "==> Running flutter pub get"
"${FLUTTER[@]}" pub get

if grep -Eq '^[[:space:]]*build_runner[[:space:]]*:' pubspec.yaml; then
  echo "==> Running code generation"
  "${DART[@]}" run build_runner build --delete-conflicting-outputs
else
  echo "==> Skipping code generation (build_runner is not declared)"
fi
