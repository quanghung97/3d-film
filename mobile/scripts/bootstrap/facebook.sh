#!/usr/bin/env bash
# Applies FACEBOOK_APP_ID from .env.setup to Android and iOS.
#
# Android:
# - Manages @string/facebook_app_id.
# - Manages Facebook SDK ApplicationId Manifest meta-data.
#
# iOS:
# - Manages FacebookAppID.
# - Manages FacebookDisplayName.
# - Manages the fb<APP_ID> URL scheme.
#
# Safe to re-run on its own:
#
#   bash scripts/bootstrap/facebook.sh

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

# shellcheck source=load_env.sh
source "$SCRIPT_DIR/load_env.sh"

if [[ -z "${FACEBOOK_APP_ID:-}" ]]; then
  info "FACEBOOK_APP_ID is empty; skipping Facebook configuration"
  exit 0
fi

info "Applying Facebook App ID"

# ---------------------------------------------------------------------------
# Android strings.xml
# ---------------------------------------------------------------------------

ANDROID_STRINGS="android/app/src/main/res/values/strings.xml"

mkdir -p "$(dirname "$ANDROID_STRINGS")"

if [[ ! -f "$ANDROID_STRINGS" ]]; then
  cat >"$ANDROID_STRINGS" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="facebook_app_id">$FACEBOOK_APP_ID</string>
</resources>
EOF
else
  facebook_string_name_count="$(
    grep -Ec \
      'name="facebook_app_id"' \
      "$ANDROID_STRINGS" ||
      true
  )"

  facebook_string_line_count="$(
    grep -Ec \
      '^[[:space:]]*<string[^>]*name="facebook_app_id"[^>]*>[^<]*</string>[[:space:]]*$' \
      "$ANDROID_STRINGS" ||
      true
  )"

  [[ "$facebook_string_name_count" -le 1 ]] ||
    die "Multiple facebook_app_id resources found in $ANDROID_STRINGS."

  [[ "$facebook_string_name_count" -eq "$facebook_string_line_count" ]] ||
    die "facebook_app_id in $ANDROID_STRINGS must be a single-line <string> resource."

  if [[ "$facebook_string_name_count" -eq 1 ]]; then
    sed_inplace -E \
      "s|^([[:space:]]*)<string[^>]*name=\"facebook_app_id\"[^>]*>[^<]*</string>[[:space:]]*$|\1<string name=\"facebook_app_id\">$FACEBOOK_APP_ID</string>|" \
      "$ANDROID_STRINGS"
  else
    resources_end_count="$(
      grep -Ec \
        '^[[:space:]]*</resources>[[:space:]]*$' \
        "$ANDROID_STRINGS" ||
        true
    )"

    [[ "$resources_end_count" -eq 1 ]] ||
      die "Expected exactly one </resources> in $ANDROID_STRINGS."

    strings_temp_file="$(
      mktemp "${TMPDIR:-/tmp}/facebook-strings.XXXXXX"
    )"

    awk \
      -v app_id="$FACEBOOK_APP_ID" \
      '
        /^[[:space:]]*<\/resources>[[:space:]]*$/ {
          printf "    <string name=\"facebook_app_id\">%s</string>\n", app_id
        }

        { print }
      ' \
      "$ANDROID_STRINGS" \
      >"$strings_temp_file"

    mv "$strings_temp_file" "$ANDROID_STRINGS"
  fi
fi

# ---------------------------------------------------------------------------
# Android Manifest
# ---------------------------------------------------------------------------

ANDROID_MANIFEST="android/app/src/main/AndroidManifest.xml"

if [[ -f "$ANDROID_MANIFEST" ]]; then
  facebook_meta_count="$(
    grep -Fc \
      'android:name="com.facebook.sdk.ApplicationId"' \
      "$ANDROID_MANIFEST" ||
      true
  )"

  [[ "$facebook_meta_count" -le 1 ]] ||
    die "Multiple Facebook ApplicationId meta-data entries found in $ANDROID_MANIFEST."

  if [[ "$facebook_meta_count" -eq 1 ]]; then
    manifest_temp_file="$(
      mktemp "${TMPDIR:-/tmp}/facebook-manifest.XXXXXX"
    )"

    awk '
      function write_meta_data() {
        if (meta_data ~ /android:name="com.facebook.sdk.ApplicationId"/) {
          print "        <meta-data"
          print "            android:name=\"com.facebook.sdk.ApplicationId\""
          print "            android:value=\"@string/facebook_app_id\" />"
        } else {
          printf "%s", meta_data
        }

        meta_data = ""
        in_meta_data = 0
      }

      !in_meta_data && /<meta-data([[:space:]]|>|$)/ {
        in_meta_data = 1
        meta_data = $0 ORS

        if (/\/>/) {
          write_meta_data()
        }

        next
      }

      in_meta_data {
        meta_data = meta_data $0 ORS

        if (/\/>/) {
          write_meta_data()
        }

        next
      }

      { print }

      END {
        if (in_meta_data) {
          exit 2
        }
      }
    ' \
      "$ANDROID_MANIFEST" \
      >"$manifest_temp_file" ||
      die "Could not rewrite Facebook ApplicationId in $ANDROID_MANIFEST."

    mv "$manifest_temp_file" "$ANDROID_MANIFEST"
  else
    application_end_count="$(
      grep -Ec \
        '^[[:space:]]*</application>[[:space:]]*$' \
        "$ANDROID_MANIFEST" ||
        true
    )"

    [[ "$application_end_count" -eq 1 ]] ||
      die "Expected exactly one </application> in $ANDROID_MANIFEST."

    manifest_temp_file="$(
      mktemp "${TMPDIR:-/tmp}/facebook-manifest.XXXXXX"
    )"

    awk '
      /^[[:space:]]*<\/application>[[:space:]]*$/ {
        print "        <meta-data"
        print "            android:name=\"com.facebook.sdk.ApplicationId\""
        print "            android:value=\"@string/facebook_app_id\" />"
      }

      { print }
    ' \
      "$ANDROID_MANIFEST" \
      >"$manifest_temp_file"

    mv "$manifest_temp_file" "$ANDROID_MANIFEST"
  fi

  grep -Fq \
    'android:value="@string/facebook_app_id"' \
    "$ANDROID_MANIFEST" ||
    die "Could not configure Facebook ApplicationId in $ANDROID_MANIFEST."
else
  warn "$ANDROID_MANIFEST not found; Android Facebook configuration was skipped."
fi

# ---------------------------------------------------------------------------
# iOS Info.plist
# ---------------------------------------------------------------------------

INFO_PLIST="ios/Runner/Info.plist"

if [[ ! -f "$INFO_PLIST" ]]; then
  warn "$INFO_PLIST not found; iOS Facebook configuration was skipped."
elif ! command -v plutil >/dev/null 2>&1; then
  warn "'plutil' was not found; iOS Facebook configuration was skipped."
else
  # FacebookAppID
  if plutil \
    -extract FacebookAppID \
    raw \
    "$INFO_PLIST" \
    >/dev/null 2>&1; then

    plutil \
      -replace FacebookAppID \
      -string "$FACEBOOK_APP_ID" \
      "$INFO_PLIST"
  else
    plutil \
      -insert FacebookAppID \
      -string "$FACEBOOK_APP_ID" \
      "$INFO_PLIST"
  fi

  # FacebookDisplayName
  if plutil \
    -extract FacebookDisplayName \
    raw \
    "$INFO_PLIST" \
    >/dev/null 2>&1; then

    plutil \
      -replace FacebookDisplayName \
      -string "$APP_NAME" \
      "$INFO_PLIST"
  else
    plutil \
      -insert FacebookDisplayName \
      -string "$APP_NAME" \
      "$INFO_PLIST"
  fi

  # fb<APP_ID> URL scheme
  facebook_scheme_count="$(
    grep -Ec \
      '<string>fb[0-9]+</string>' \
      "$INFO_PLIST" ||
      true
  )"

  [[ "$facebook_scheme_count" -le 1 ]] ||
    die "Multiple fb<APP_ID> URL schemes found in $INFO_PLIST."

  if [[ "$facebook_scheme_count" -eq 1 ]]; then
    sed_inplace -E \
      "s|<string>fb[0-9]+</string>|<string>fb$FACEBOOK_APP_ID</string>|" \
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
      -insert "CFBundleURLTypes.$url_type_count.CFBundleURLName" \
      -string facebook \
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
      -string "fb$FACEBOOK_APP_ID" \
      "$INFO_PLIST"
  fi

  plutil -lint "$INFO_PLIST" >/dev/null
fi