#!/usr/bin/env bash
# Loads and validates .env.setup. Source this (after lib.sh) — do not
# execute directly. Requires lib.sh's die()/reject_line_breaks() and
# ROOT_DIR (already cd'd into) to be in scope.
#
# Expected format of .env.setup is Bash syntax, for example:
#   APP_NAME="My App"
#   ANDROID_APPLICATION_ID=com.company.myapp
#   IOS_BUNDLE_ID=com.company.myapp
#   BASE_API_URL=https://api.example.com
#   GOOGLE_SERVER_CLIENT_ID=
#   FACEBOOK_APP_ID=
#   FIREBASE_PROJECT_ID=
#   FIREBASE_PROJECT_NAME=
#   FIREBASE_CREATE_IF_MISSING=
#   APP_ICON_PATH=
#   SPLASH_IMAGE_PATH=
#   SPLASH_ANDROID12_IMAGE_PATH=
#   SPLASH_ANDROID12_COLOR=

ENV_SETUP_FILE="${ENV_SETUP_FILE:-.env.setup}"

[[ -f "$ENV_SETUP_FILE" ]] ||
  die "$ENV_SETUP_FILE not found. Copy .env.setup.example, fill it in, then re-run."

if LC_ALL=C grep -q $'\r' "$ENV_SETUP_FILE"; then
  die "$ENV_SETUP_FILE uses CRLF line endings. Convert it to LF before running."
fi

# .env.setup is deliberately sourced as Bash. Do not put untrusted shell code in it.
# shellcheck disable=SC1090
set -a
source "$ENV_SETUP_FILE"
set +a

require_value APP_NAME
require_value ANDROID_APPLICATION_ID
require_value IOS_BUNDLE_ID

for variable in \
  APP_NAME \
  ANDROID_APPLICATION_ID \
  IOS_BUNDLE_ID \
  BASE_API_URL \
  GOOGLE_SERVER_CLIENT_ID \
  FACEBOOK_APP_ID \
  FIREBASE_PROJECT_ID \
  FIREBASE_PROJECT_NAME \
  FIREBASE_CREATE_IF_MISSING \
  APP_ICON_PATH \
  SPLASH_IMAGE_PATH \
  SPLASH_ANDROID12_IMAGE_PATH \
  SPLASH_ANDROID12_COLOR; do
  reject_line_breaks "$variable"
done

ANDROID_ID_PATTERN='^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$'
IOS_ID_PATTERN='^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$'
[[ "$ANDROID_APPLICATION_ID" =~ $ANDROID_ID_PATTERN ]] ||
  die "Invalid ANDROID_APPLICATION_ID: $ANDROID_APPLICATION_ID"
[[ "$IOS_BUNDLE_ID" =~ $IOS_ID_PATTERN ]] ||
  die "Invalid IOS_BUNDLE_ID: $IOS_BUNDLE_ID"

if [[ -n "${FACEBOOK_APP_ID:-}" ]]; then
  [[ "$FACEBOOK_APP_ID" =~ ^[0-9]+$ ]] ||
    die "Invalid FACEBOOK_APP_ID: $FACEBOOK_APP_ID (expected digits only)"
fi

if [[ -n "${SPLASH_ANDROID12_COLOR:-}" ]]; then
  [[ "$SPLASH_ANDROID12_COLOR" =~ ^\#[0-9A-Fa-f]{6}$ ]] ||
    die "Invalid SPLASH_ANDROID12_COLOR: $SPLASH_ANDROID12_COLOR (expected e.g. #030842)"
fi

FIREBASE_CREATE_IF_MISSING="${FIREBASE_CREATE_IF_MISSING:-true}"
case "$FIREBASE_CREATE_IF_MISSING" in
  true | false) ;;
  *) die "Invalid FIREBASE_CREATE_IF_MISSING: $FIREBASE_CREATE_IF_MISSING (expected true or false)" ;;
esac
