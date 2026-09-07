#!/usr/bin/env bash
# Shared helpers for scripts/bootstrap/*.sh. Source this — do not execute
# directly. Resolves ROOT_DIR, cd's into it, and resolves the flutter/dart
# command (fvm-aware).

on_error() {
  local exit_code=$?
  local line_number=$1
  local command=$2
  printf 'error: line %s failed (exit %s): %s\n' \
    "$line_number" "$exit_code" "$command" >&2
  exit "$exit_code"
}
trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR

: "${HAD_WARNINGS:=0}"

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

# Each step script runs as its own process, so HAD_WARNINGS alone doesn't
# survive back to the orchestrator (scripts/bootstrap.sh). When
# BOOTSTRAP_WARNINGS_FILE is set (the orchestrator sets and exports it),
# warn() also appends a marker there so the orchestrator can report
# "completed with warnings" after running every step.
warn() {
  printf 'warn: %s\n' "$*" >&2
  HAD_WARNINGS=1
  if [[ -n "${BOOTSTRAP_WARNINGS_FILE:-}" ]]; then
    printf '%s\n' "$*" >>"$BOOTSTRAP_WARNINGS_FILE"
  fi
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "'$1' is required but was not found in PATH."
}

is_ci() {
  case "${CI:-}" in
    1|true|TRUE|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}

install_firebase_cli() {
  echo "==> Firebase CLI not found; installing it"

  if command -v npm >/dev/null 2>&1 && command -v node >/dev/null 2>&1; then
    local node_major
    node_major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || true)"

    if [[ "$node_major" =~ ^[0-9]+$ && "$node_major" -ge 18 ]]; then
      if npm install -g firebase-tools; then
        hash -r
      else
        die "Could not install Firebase CLI with npm. Fix npm global-package permissions, then re-run."
      fi
    else
      die "Firebase CLI requires Node.js 18 or newer. Upgrade Node.js, then re-run."
    fi
  else
    die "Firebase CLI is missing. Install Node.js 18+ (including npm), then re-run so the script can install firebase-tools."
  fi

  command -v firebase >/dev/null 2>&1 ||
    die "Firebase CLI installation completed, but 'firebase' is not in PATH. Restart the terminal, then re-run."
}

ensure_firebase_login() {
  echo "==> Checking Firebase login"

  if firebase projects:list --json --non-interactive >/dev/null 2>&1; then
    echo "==> Firebase CLI is already authenticated"
    return
  fi

  if is_ci; then
    die "Firebase is not authenticated in CI. Configure Application Default Credentials, then re-run."
  fi

  [[ -t 0 ]] ||
    die "Firebase login requires an interactive terminal. Run 'firebase login' manually, then re-run."

  echo "==> Firebase login required"
  if [[ -n "${SSH_CONNECTION:-}${SSH_TTY:-}" ]]; then
    firebase login --no-localhost
  else
    firebase login
  fi

  firebase projects:list --json --non-interactive >/dev/null 2>&1 ||
    die "Firebase login could not be verified. Run 'firebase login' manually and check your account access."
}

require_value() {
  local name=$1
  [[ -n "${!name:-}" ]] || die "$name is required in $ENV_SETUP_FILE."
}

reject_line_breaks() {
  local name=$1
  case "${!name:-}" in
    *$'\n'*|*$'\r'*) die "$name must not contain line breaks." ;;
  esac
}

sed_inplace() {
  # macOS/BSD sed requires -i '' ; GNU sed requires -i without an arg.
  if sed --version >/dev/null 2>&1; then
    sed -i "$@"
  else
    sed -i '' "$@"
  fi
}

xml_escape_attribute() {
  printf '%s' "$1" |
    sed \
      -e 's/&/\&amp;/g' \
      -e 's/</\&lt;/g' \
      -e 's/>/\&gt;/g' \
      -e 's/"/\&quot;/g'
}

sed_escape_replacement() {
  printf '%s' "$1" |
    sed \
      -e 's/\\/\\\\/g' \
      -e 's/[&|]/\\&/g'
}

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

require_command sed
require_command grep
require_command find

if command -v fvm >/dev/null 2>&1; then
  FLUTTER=(fvm flutter)
  DART=(fvm dart)
else
  require_command flutter
  require_command dart
  FLUTTER=(flutter)
  DART=(dart)
fi

"${FLUTTER[@]}" --version >/dev/null
"${DART[@]}" --version >/dev/null
