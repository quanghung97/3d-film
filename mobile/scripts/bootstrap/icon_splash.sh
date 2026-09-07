#!/usr/bin/env bash
# Applies APP_ICON_PATH/SPLASH_* from .env.setup to the standalone
# flutter_launcher_icons.yaml and flutter_native_splash.yaml config files
# (each package auto-discovers its own file at the repo root; no
# pubspec.yaml block needed), then runs both generators. Requires
# `flutter pub get` to have already run at least once (e.g.
# scripts/bootstrap/codegen.sh). Safe to re-run on its own:
#   bash scripts/bootstrap/icon_splash.sh
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"
# shellcheck source=load_env.sh
source "$SCRIPT_DIR/load_env.sh"

# Rewrites `key: value` or `key: "value"` (quoted or bare) to a quoted
# value, so the edit is valid YAML either way the file was written.
apply_yaml_asset_path() {
  local file=$1
  local yaml_key=$2
  local value=$3
  [[ -n "$value" ]] || return 0
  [[ -f "$value" ]] || warn "$value not found; add the asset before the icon/splash generator runs."
  local escaped_value
  escaped_value="$(sed_escape_replacement "$value")"
  sed_inplace -E \
    "s|^([[:space:]]*$yaml_key:[[:space:]]*)\"?[^\"[:space:]]*\"?[[:space:]]*\$|\1\"$escaped_value\"|" \
    "$file"
}

echo "==> Applying app icon config"
ICONS_CONFIG="flutter_launcher_icons.yaml"
if [[ -f "$ICONS_CONFIG" ]]; then
  apply_yaml_asset_path "$ICONS_CONFIG" "image_path" "${APP_ICON_PATH:-}"
  apply_yaml_asset_path "$ICONS_CONFIG" "adaptive_icon_foreground" "${APP_ICON_PATH:-}"
else
  warn "$ICONS_CONFIG not found; app icon config was skipped."
fi

echo "==> Applying splash screen config"
SPLASH_CONFIG="flutter_native_splash.yaml"
if [[ -f "$SPLASH_CONFIG" ]]; then
  apply_yaml_asset_path "$SPLASH_CONFIG" "background_image" "${SPLASH_IMAGE_PATH:-}"
  apply_yaml_asset_path "$SPLASH_CONFIG" "image" "${SPLASH_ANDROID12_IMAGE_PATH:-}"

  if [[ -n "${SPLASH_ANDROID12_COLOR:-}" ]]; then
    sed_inplace -E \
      "s|^([[:space:]]*color:[[:space:]]*)\"?[^\"[:space:]]*\"?[[:space:]]*\$|\1\"$SPLASH_ANDROID12_COLOR\"|" \
      "$SPLASH_CONFIG"
  fi
else
  warn "$SPLASH_CONFIG not found; splash screen config was skipped."
fi

if [[ -f "$ICONS_CONFIG" ]]; then
  echo "==> Generating app icons"
  if ! "${DART[@]}" run flutter_launcher_icons; then
    warn "flutter_launcher_icons failed. Check the asset paths in .env.setup/$ICONS_CONFIG, then re-run scripts/bootstrap/icon_splash.sh."
  fi
fi

if [[ -f "$SPLASH_CONFIG" ]]; then
  echo "==> Generating native splash screens"
  if ! "${DART[@]}" run flutter_native_splash:create; then
    warn "flutter_native_splash:create failed. Check the asset paths in .env.setup/$SPLASH_CONFIG, then re-run scripts/bootstrap/icon_splash.sh."
  fi
fi
