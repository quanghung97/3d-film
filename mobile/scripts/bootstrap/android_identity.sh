#!/usr/bin/env bash
# Applies ANDROID_APPLICATION_ID/APP_NAME from .env.setup to the Android
# project: build.gradle.kts namespace/applicationId, the Manifest label, and
# moves+renames MainActivity's package. Safe to re-run on its own:
#   bash scripts/bootstrap/android_identity.sh
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"
# shellcheck source=load_env.sh
source "$SCRIPT_DIR/load_env.sh"

echo "==> Applying Android identity"
ANDROID_GRADLE="android/app/build.gradle.kts"
if [[ -f "$ANDROID_GRADLE" ]]; then
  namespace_count="$(
    grep -Ec '^[[:space:]]*namespace[[:space:]]*=[[:space:]]*"[^"]+"' \
      "$ANDROID_GRADLE" || true
  )"
  application_id_count="$(
    grep -Ec '^[[:space:]]*applicationId[[:space:]]*=[[:space:]]*"[^"]+"' \
      "$ANDROID_GRADLE" || true
  )"

  [[ "$namespace_count" -eq 1 ]] ||
    die "Expected exactly one namespace in $ANDROID_GRADLE; found $namespace_count."
  [[ "$application_id_count" -eq 1 ]] ||
    die "Expected exactly one applicationId in $ANDROID_GRADLE; found $application_id_count."

  sed_inplace -E \
    -e "s|^([[:space:]]*namespace[[:space:]]*=[[:space:]]*)\"[^\"]+\"|\1\"$ANDROID_APPLICATION_ID\"|" \
    -e "s|^([[:space:]]*applicationId[[:space:]]*=[[:space:]]*)\"[^\"]+\"|\1\"$ANDROID_APPLICATION_ID\"|" \
    "$ANDROID_GRADLE"
else
  warn "$ANDROID_GRADLE not found; Android Gradle identity was skipped."
fi

ANDROID_MANIFEST="android/app/src/main/AndroidManifest.xml"
if [[ -f "$ANDROID_MANIFEST" ]]; then
  escaped_app_name="$(xml_escape_attribute "$APP_NAME")"
  sed_app_name="$(sed_escape_replacement "$escaped_app_name")"

  sed_inplace -E \
    "/<application/,/>/ s|android:label=\"[^\"]*\"|android:label=\"$sed_app_name\"|" \
    "$ANDROID_MANIFEST"

  grep -Fq "android:label=\"$escaped_app_name\"" "$ANDROID_MANIFEST" ||
    die "Could not update android:label in $ANDROID_MANIFEST."
else
  warn "$ANDROID_MANIFEST not found; Android app label was skipped."
fi

# Find the app entry point instead of assuming that it still lives under
# com/example/mobile. This keeps reruns safe after a previous bootstrap.
MAIN_ACTIVITY_FILES=()
while IFS= read -r -d '' activity_file; do
  MAIN_ACTIVITY_FILES+=("$activity_file")
done < <(
  find android/app/src/main \
    -type f \( -name MainActivity.kt -o -name MainActivity.java \) \
    -print0 2>/dev/null
)

if [[ "${#MAIN_ACTIVITY_FILES[@]}" -eq 0 ]]; then
  warn "MainActivity.kt/MainActivity.java not found; package move was skipped."
elif [[ "${#MAIN_ACTIVITY_FILES[@]}" -gt 1 ]]; then
  die "Multiple MainActivity files found; move the correct one manually."
else
  MAIN_ACTIVITY="${MAIN_ACTIVITY_FILES[0]}"
  case "$MAIN_ACTIVITY" in
    android/app/src/main/kotlin/*)
      SOURCE_ROOT="android/app/src/main/kotlin"
      ;;
    android/app/src/main/java/*)
      SOURCE_ROOT="android/app/src/main/java"
      ;;
    *)
      die "Unsupported MainActivity location: $MAIN_ACTIVITY"
      ;;
  esac

  MAIN_ACTIVITY_NAME="$(basename "$MAIN_ACTIVITY")"
  NEW_PKG_PATH="$SOURCE_ROOT/$(printf '%s' "$ANDROID_APPLICATION_ID" | tr '.' '/')"
  NEW_MAIN_ACTIVITY="$NEW_PKG_PATH/$MAIN_ACTIVITY_NAME"
  OLD_ACTIVITY_DIR="$(dirname "$MAIN_ACTIVITY")"

  if [[ "$MAIN_ACTIVITY" != "$NEW_MAIN_ACTIVITY" ]]; then
    [[ ! -e "$NEW_MAIN_ACTIVITY" ]] ||
      die "Refusing to overwrite existing file: $NEW_MAIN_ACTIVITY"
    mkdir -p "$NEW_PKG_PATH"

    if command -v git >/dev/null 2>&1 &&
      git ls-files --error-unmatch "$MAIN_ACTIVITY" >/dev/null 2>&1; then
      git mv "$MAIN_ACTIVITY" "$NEW_MAIN_ACTIVITY"
    else
      mv "$MAIN_ACTIVITY" "$NEW_MAIN_ACTIVITY"
    fi

    cleanup_dir="$OLD_ACTIVITY_DIR"
    while [[ "$cleanup_dir" != "$SOURCE_ROOT" ]]; do
      rmdir "$cleanup_dir" 2>/dev/null || break
      cleanup_dir="$(dirname "$cleanup_dir")"
    done
  fi

  sed_inplace -E \
    "s|^[[:space:]]*package[[:space:]]+[^[:space:];]+[[:space:]]*;?|package $ANDROID_APPLICATION_ID|" \
    "$NEW_MAIN_ACTIVITY"

  grep -Eq "^package[[:space:]]+$ANDROID_APPLICATION_ID([[:space:]]*;)?$" \
    "$NEW_MAIN_ACTIVITY" ||
    die "Could not update package declaration in $NEW_MAIN_ACTIVITY."
fi
