#!/usr/bin/env bash
# Applies the Google Sign-In iOS URL scheme from
# ios/Runner/GoogleService-Info.plist's REVERSED_CLIENT_ID to
# ios/Runner/Info.plist.
#
# `flutterfire configure` (the firebase.sh step) only downloads
# GoogleService-Info.plist / google-services.json and regenerates
# firebase_options.dart — it does not register the URL scheme google_sign_in
# needs on iOS, and a stale scheme (e.g. left over from an earlier Firebase
# project) causes:
#   "Your app is missing support for the following URL schemes: ..."
#
# No-op if ios/Runner/GoogleService-Info.plist doesn't exist (Firebase/iOS
# wasn't configured yet — run scripts/bootstrap/firebase.sh first).
#
# Safe to re-run on its own:
#
#   bash scripts/bootstrap/google_signin.sh

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

# shellcheck source=load_env.sh
source "$SCRIPT_DIR/load_env.sh"

GOOGLE_PLIST="ios/Runner/GoogleService-Info.plist"

if [[ ! -f "$GOOGLE_PLIST" ]]; then
  info "$GOOGLE_PLIST not found; skipping Google Sign-In URL scheme (run the firebase step first)"
  exit 0
fi

INFO_PLIST="ios/Runner/Info.plist"

if [[ ! -f "$INFO_PLIST" ]]; then
  warn "$INFO_PLIST not found; iOS Google Sign-In configuration was skipped."
  exit 0
fi

if ! command -v plutil >/dev/null 2>&1; then
  warn "'plutil' was not found; iOS Google Sign-In configuration was skipped."
  exit 0
fi

info "Applying Google Sign-In iOS URL scheme"

REVERSED_CLIENT_ID="$(
  plutil -extract REVERSED_CLIENT_ID raw "$GOOGLE_PLIST" 2>/dev/null || true
)"

[[ -n "$REVERSED_CLIENT_ID" ]] ||
  die "Could not read REVERSED_CLIENT_ID from $GOOGLE_PLIST."

# com.googleusercontent.apps.<REVERSED_CLIENT_ID> URL scheme
google_scheme_count="$(
  grep -Ec \
    '<string>com\.googleusercontent\.apps\.[^<]*</string>' \
    "$INFO_PLIST" ||
    true
)"

[[ "$google_scheme_count" -le 1 ]] ||
  die "Multiple com.googleusercontent.apps.* URL schemes found in $INFO_PLIST."

if [[ "$google_scheme_count" -eq 1 ]]; then
  sed_inplace -E \
    "s|<string>com\\.googleusercontent\\.apps\\.[^<]*</string>|<string>$(sed_escape_replacement "$REVERSED_CLIENT_ID")</string>|" \
    "$INFO_PLIST"
else
  if ! plutil \
    -extract CFBundleURLTypes \
    raw \
    "$INFO_PLIST" \
    >/dev/null 2>&1; then

    plutil \
      -insert CFBundleURLTypes \
      -json '[]' \
      "$INFO_PLIST"
  fi

  url_types_xml="$(
    plutil \
      -extract CFBundleURLTypes \
      xml1 \
      -o - \
      "$INFO_PLIST"
  )"

  url_type_count="$(
    printf '%s\n' "$url_types_xml" |
      grep -c '<dict>' ||
      true
  )"

  plutil \
    -insert "CFBundleURLTypes.$url_type_count" \
    -json '{}' \
    "$INFO_PLIST"

  plutil \
    -insert "CFBundleURLTypes.$url_type_count.CFBundleTypeRole" \
    -string Editor \
    "$INFO_PLIST"

  plutil \
    -insert "CFBundleURLTypes.$url_type_count.CFBundleURLSchemes" \
    -json '[]' \
    "$INFO_PLIST"

  plutil \
    -insert "CFBundleURLTypes.$url_type_count.CFBundleURLSchemes.0" \
    -string "$REVERSED_CLIENT_ID" \
    "$INFO_PLIST"
fi

grep -Fq "$REVERSED_CLIENT_ID" "$INFO_PLIST" ||
  die "Could not configure Google Sign-In URL scheme in $INFO_PLIST."

plutil -lint "$INFO_PLIST" >/dev/null
