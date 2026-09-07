#!/usr/bin/env bash
# Applies IOS_BUNDLE_ID/APP_NAME from .env.setup to the iOS project:
# PRODUCT_BUNDLE_IDENTIFIER in the Runner target, and CFBundleDisplayName in
# Info.plist. Safe to re-run on its own:
#   bash scripts/bootstrap/ios_identity.sh
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"
# shellcheck source=load_env.sh
source "$SCRIPT_DIR/load_env.sh"

echo "==> Applying iOS identity"
PBXPROJ="ios/Runner.xcodeproj/project.pbxproj"
if [[ -f "$PBXPROJ" ]]; then
  IOS_MAIN_IDS=()
  while IFS= read -r identifier; do
    case "$identifier" in
      ""|*.RunnerTests|*.RunnerUITests|*.UITests|*.Tests) continue ;;
      *) IOS_MAIN_IDS+=("$identifier") ;;
    esac
  done < <(
    sed -nE \
      's/^[[:space:]]*PRODUCT_BUNDLE_IDENTIFIER[[:space:]]*=[[:space:]]*"?([^";]+)"?;.*/\1/p' \
      "$PBXPROJ" |
      sort -u
  )

  if [[ "${#IOS_MAIN_IDS[@]}" -eq 0 ]]; then
    die "Could not find the Runner bundle identifier in $PBXPROJ."
  elif [[ "${#IOS_MAIN_IDS[@]}" -gt 1 ]]; then
    die "Multiple non-test iOS bundle identifiers found in $PBXPROJ: ${IOS_MAIN_IDS[*]}. Update targets explicitly."
  fi

  CURRENT_IOS_ID="${IOS_MAIN_IDS[0]}"
  current_ios_regex="${CURRENT_IOS_ID//./\\.}"
  sed_inplace -E \
    "s|(PRODUCT_BUNDLE_IDENTIFIER[[:space:]]*=[[:space:]]*)\"?$current_ios_regex\"?;|\1$IOS_BUNDLE_ID;|g" \
    "$PBXPROJ"

  grep -Fq "PRODUCT_BUNDLE_IDENTIFIER = $IOS_BUNDLE_ID;" "$PBXPROJ" ||
    die "Could not update the iOS bundle identifier in $PBXPROJ."
else
  warn "$PBXPROJ not found; iOS bundle identifier was skipped."
fi

INFO_PLIST="ios/Runner/Info.plist"
if [[ -f "$INFO_PLIST" ]]; then
  if command -v plutil >/dev/null 2>&1; then
    if plutil -extract CFBundleDisplayName raw "$INFO_PLIST" >/dev/null 2>&1; then
      plutil -replace CFBundleDisplayName -string "$APP_NAME" "$INFO_PLIST"
    else
      plutil -insert CFBundleDisplayName -string "$APP_NAME" "$INFO_PLIST"
    fi
  else
    warn "'plutil' was not found; CFBundleDisplayName was skipped."
  fi
else
  warn "$INFO_PLIST not found; iOS display name was skipped."
fi
