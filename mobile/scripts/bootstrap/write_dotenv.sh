#!/usr/bin/env bash
# Writes the runtime .env (flutter_dotenv) from BASE_API_URL/
# GOOGLE_SERVER_CLIENT_ID in .env.setup. Safe to re-run on its own:
#   bash scripts/bootstrap/write_dotenv.sh
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"
# shellcheck source=load_env.sh
source "$SCRIPT_DIR/load_env.sh"

echo "==> Writing .env"
umask 077
ENV_TEMP_FILE="$(mktemp "${TMPDIR:-/tmp}/flutter-bootstrap-env.XXXXXX")"
trap 'rm -f "${ENV_TEMP_FILE:-}"' EXIT
printf 'BASE_URL=%s\n' "${BASE_API_URL:-}" >"$ENV_TEMP_FILE"
printf 'GOOGLE_SERVER_CLIENT_ID=%s\n' "${GOOGLE_SERVER_CLIENT_ID:-}" >>"$ENV_TEMP_FILE"
mv "$ENV_TEMP_FILE" .env
ENV_TEMP_FILE=""
