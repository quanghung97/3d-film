#!/usr/bin/env bash
# Runs `flutterfire configure` against FIREBASE_PROJECT_ID from .env.setup.
#
# Installs Firebase CLI when missing and handles interactive login when
# necessary.
#
# No-op if FIREBASE_PROJECT_ID is empty.
#
# If FIREBASE_PROJECT_ID does not exist yet and
# FIREBASE_CREATE_IF_MISSING=true, creates it using FIREBASE_PROJECT_NAME as
# the display name.
#
# Safe to re-run on its own:
#
#   bash scripts/bootstrap/firebase.sh

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

# shellcheck source=load_env.sh
source "$SCRIPT_DIR/load_env.sh"

if [[ -z "${FIREBASE_PROJECT_ID:-}" ]]; then
  info "Skipping Firebase because FIREBASE_PROJECT_ID is empty"
  exit 0
fi

info "Configuring Firebase"

require_command jq

# ---------------------------------------------------------------------------
# Firebase CLI
# ---------------------------------------------------------------------------

if ! command -v firebase >/dev/null 2>&1; then
  install_firebase_cli
fi

firebase --version >/dev/null

ensure_firebase_login

# ---------------------------------------------------------------------------
# Check project
# ---------------------------------------------------------------------------

info "Checking whether Firebase project $FIREBASE_PROJECT_ID exists"

project_list_json="$(
  firebase projects:list --json --non-interactive
)" ||
  die "Could not list Firebase projects. Check your Firebase account access."

if ! jq -e \
  --arg id "$FIREBASE_PROJECT_ID" \
  '.result[]? | select(.projectId == $id)' \
  <<<"$project_list_json" \
  >/dev/null; then

  if [[ "${FIREBASE_CREATE_IF_MISSING:-true}" == "true" ]]; then
    [[ -n "${FIREBASE_PROJECT_NAME:-}" ]] ||
      die "FIREBASE_PROJECT_NAME is required to create a new Firebase project (FIREBASE_PROJECT_ID '$FIREBASE_PROJECT_ID' does not exist yet)."

    info "Firebase project $FIREBASE_PROJECT_ID does not exist; creating it"

    firebase projects:create "$FIREBASE_PROJECT_ID" \
      --display-name "$FIREBASE_PROJECT_NAME" \
      --non-interactive ||
      die "Could not create Firebase project $FIREBASE_PROJECT_ID. Check that the project id is available and your account can create projects."

    # Newly created projects can take a short time to propagate before other
    # Firebase APIs and FlutterFire can see them.
    info "Waiting for $FIREBASE_PROJECT_ID to become visible"

    project_visible=0

    for _ in $(seq 1 12); do
      if firebase projects:list --json --non-interactive |
        jq -e \
          --arg id "$FIREBASE_PROJECT_ID" \
          '.result[]? | select(.projectId == $id)' \
          >/dev/null; then

        project_visible=1
        break
      fi

      sleep 5
    done

    [[ "$project_visible" -eq 1 ]] ||
      die "Firebase project $FIREBASE_PROJECT_ID was created but did not become visible in time. Re-run scripts/bootstrap/firebase.sh."
  else
    die "Firebase project $FIREBASE_PROJECT_ID does not exist. Create it first, or set FIREBASE_CREATE_IF_MISSING=true in $ENV_SETUP_FILE."
  fi
fi

# ---------------------------------------------------------------------------
# FlutterFire CLI
# ---------------------------------------------------------------------------

if ! command -v flutterfire >/dev/null 2>&1; then
  info "FlutterFire CLI not found; installing it"

  "${DART[@]}" pub global activate flutterfire_cli

  FLUTTERFIRE=(
    "${DART[@]}"
    pub
    global
    run
    flutterfire_cli:flutterfire
  )
else
  FLUTTERFIRE=(flutterfire)
fi

# ---------------------------------------------------------------------------
# Configure
# ---------------------------------------------------------------------------

info "Running FlutterFire configuration"

if ! "${FLUTTERFIRE[@]}" configure \
  --yes \
  --project="$FIREBASE_PROJECT_ID" \
  --platforms=android,ios \
  --android-package-name="$ANDROID_APPLICATION_ID" \
  --ios-bundle-id="$IOS_BUNDLE_ID"; then

  die "Firebase configuration failed. Check FIREBASE_PROJECT_ID and confirm that the signed-in account can access it."
fi