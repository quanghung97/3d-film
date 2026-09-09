#!/usr/bin/env bash
# Shared helpers for scripts/bootstrap/*.sh. Source this — do not execute
# directly.
#
# Responsibilities:
# - Resolve ROOT_DIR and cd into it.
# - Resolve Flutter/Dart commands (FVM-aware).
# - Shared colored logging helpers.
# - Shared validation / shell utilities.
# - Firebase CLI helpers.

# ---------------------------------------------------------------------------
# Terminal colors
# ---------------------------------------------------------------------------

# Emit ANSI colors only when attached to a terminal.
# Respect the NO_COLOR convention:
#
#   NO_COLOR=1 bash scripts/bootstrap.sh
#
if [[ (-t 1 || -t 2) && -z "${NO_COLOR:-}" ]]; then
  COLOR_RESET=$'\033[0m'
  COLOR_BOLD=$'\033[1m'
  COLOR_DIM=$'\033[2m'

  COLOR_RED=$'\033[31m'
  COLOR_GREEN=$'\033[32m'
  COLOR_YELLOW=$'\033[33m'
  COLOR_BLUE=$'\033[34m'
  COLOR_MAGENTA=$'\033[35m'
  COLOR_CYAN=$'\033[36m'
else
  COLOR_RESET=''
  COLOR_BOLD=''
  COLOR_DIM=''

  COLOR_RED=''
  COLOR_GREEN=''
  COLOR_YELLOW=''
  COLOR_BLUE=''
  COLOR_MAGENTA=''
  COLOR_CYAN=''
fi

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------

info() {
  printf '%sℹ%s %s\n' \
    "$COLOR_BLUE" \
    "$COLOR_RESET" \
    "$*"
}

step() {
  printf '\n%s%s▶ %s%s\n' \
    "$COLOR_BOLD" \
    "$COLOR_CYAN" \
    "$*" \
    "$COLOR_RESET"
}

success() {
  printf '%s✓%s %s\n' \
    "$COLOR_GREEN" \
    "$COLOR_RESET" \
    "$*"
}

detail() {
  printf '%s  %s%s\n' \
    "$COLOR_DIM" \
    "$*" \
    "$COLOR_RESET"
}

error() {
  printf '%s✗%s %s\n' \
    "$COLOR_RED" \
    "$COLOR_RESET" \
    "$*" >&2
}

banner() {
  printf '\n%s%s' "$COLOR_BOLD" "$COLOR_MAGENTA"
  printf '========================================\n'
  printf '  Flutter Project Bootstrap\n'
  printf '========================================\n'
  printf '%s' "$COLOR_RESET"
}

# ---------------------------------------------------------------------------
# Error handling
# ---------------------------------------------------------------------------

on_error() {
  local exit_code=$?
  local line_number=$1
  local command=$2

  printf '%s✗ error:%s line %s failed (exit %s): %s\n' \
    "$COLOR_RED" \
    "$COLOR_RESET" \
    "$line_number" \
    "$exit_code" \
    "$command" >&2

  exit "$exit_code"
}

trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR

: "${HAD_WARNINGS:=0}"

die() {
  printf '%s✗ error:%s %s\n' \
    "$COLOR_RED" \
    "$COLOR_RESET" \
    "$*" >&2

  exit 1
}

# Each step script runs as its own process, so HAD_WARNINGS alone does not
# survive back to scripts/bootstrap.sh.
#
# When BOOTSTRAP_WARNINGS_FILE is exported by the orchestrator, append the
# warning text there so bootstrap.sh can show a single summary at the end.
warn() {
  printf '%s⚠ warn:%s %s\n' \
    "$COLOR_YELLOW" \
    "$COLOR_RESET" \
    "$*" >&2

  HAD_WARNINGS=1

  if [[ -n "${BOOTSTRAP_WARNINGS_FILE:-}" ]]; then
    printf '%s\n' "$*" >>"$BOOTSTRAP_WARNINGS_FILE"
  fi
}

# ---------------------------------------------------------------------------
# Commands / environment
# ---------------------------------------------------------------------------

require_command() {
  command -v "$1" >/dev/null 2>&1 ||
    die "'$1' is required but was not found in PATH."
}

is_ci() {
  case "${CI:-}" in
    1|true|TRUE|yes|YES)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# ---------------------------------------------------------------------------
# Firebase
# ---------------------------------------------------------------------------

install_firebase_cli() {
  info "Firebase CLI not found; installing it"

  if command -v npm >/dev/null 2>&1 &&
    command -v node >/dev/null 2>&1; then

    local node_major
    node_major="$(
      node -p 'process.versions.node.split(".")[0]' 2>/dev/null || true
    )"

    if [[ "$node_major" =~ ^[0-9]+$ ]] &&
      [[ "$node_major" -ge 18 ]]; then

      if npm install -g firebase-tools; then
        hash -r
        success "Firebase CLI installed"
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
  info "Checking Firebase login"

  if firebase projects:list \
    --json \
    --non-interactive \
    >/dev/null 2>&1; then

    success "Firebase CLI is already authenticated"
    return
  fi

  if is_ci; then
    die "Firebase is not authenticated in CI. Configure Application Default Credentials, then re-run."
  fi

  [[ -t 0 ]] ||
    die "Firebase login requires an interactive terminal. Run 'firebase login' manually, then re-run."

  info "Firebase login required"

  if [[ -n "${SSH_CONNECTION:-}${SSH_TTY:-}" ]]; then
    firebase login --no-localhost
  else
    firebase login
  fi

  firebase projects:list \
    --json \
    --non-interactive \
    >/dev/null 2>&1 ||
    die "Firebase login could not be verified. Run 'firebase login' manually and check your account access."

  success "Firebase authentication verified"
}

# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------

require_value() {
  local name=$1

  [[ -n "${!name:-}" ]] ||
    die "$name is required in $ENV_SETUP_FILE."
}

reject_line_breaks() {
  local name=$1

  case "${!name:-}" in
    *$'\n'*|*$'\r'*)
      die "$name must not contain line breaks."
      ;;
  esac
}

# ---------------------------------------------------------------------------
# Shell utilities
# ---------------------------------------------------------------------------

sed_inplace() {
  # macOS/BSD sed requires:
  #
  #   sed -i ''
  #
  # GNU sed requires:
  #
  #   sed -i
  #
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

# ---------------------------------------------------------------------------
# Project root
# ---------------------------------------------------------------------------

ROOT_DIR="$(
  cd "$(dirname "${BASH_SOURCE[0]}")/../.." &&
    pwd
)"

cd "$ROOT_DIR"

# ---------------------------------------------------------------------------
# Required base commands
# ---------------------------------------------------------------------------

require_command sed
require_command grep
require_command find

# ---------------------------------------------------------------------------
# Flutter / Dart
# ---------------------------------------------------------------------------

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