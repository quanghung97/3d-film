#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 --file-key KEY (--node-id ID ... | --node-ids-file FILE) --output FILE [--env-file FILE]"
}

FILE_KEY=""
NODE_IDS=()
NODE_IDS_FILE=""
OUTPUT=""
ENV_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --file-key) FILE_KEY="${2:-}"; shift 2 ;;
    --node-id) NODE_IDS+=("${2:-}"); shift 2 ;;
    --node-ids-file) NODE_IDS_FILE="${2:-}"; shift 2 ;;
    --output) OUTPUT="${2:-}"; shift 2 ;;
    --env-file) ENV_FILE="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -n "$FILE_KEY" && -n "$OUTPUT" ]] || {
  usage >&2
  exit 2
}

if [[ -n "$NODE_IDS_FILE" ]]; then
  [[ -f "$NODE_IDS_FILE" ]] || {
    echo "Node ids file not found: $NODE_IDS_FILE" >&2
    exit 1
  }
  while IFS= read -r NODE_ID_LINE || [[ -n "$NODE_ID_LINE" ]]; do
    NODE_ID_LINE="${NODE_ID_LINE%%#*}"
    NODE_ID_LINE="$(printf '%s' "$NODE_ID_LINE" | tr -d '[:space:]')"
    [[ -n "$NODE_ID_LINE" ]] && NODE_IDS+=("$NODE_ID_LINE")
  done < "$NODE_IDS_FILE"
fi

[[ "${#NODE_IDS[@]}" -gt 0 ]] || {
  echo "Provide at least one --node-id or a non-empty --node-ids-file." >&2
  exit 2
}

NODE_ID_QUERY="$(IFS=,; printf '%s' "${NODE_IDS[*]}")"

REPO_ROOT=""
if git rev-parse --show-toplevel >/dev/null 2>&1; then
  REPO_ROOT="$(git rev-parse --show-toplevel)"
fi

if [[ -z "$ENV_FILE" ]]; then
  ENV_FILE="${REPO_ROOT:-$(pwd)}/mobile/.env.dev"
fi

[[ -f "$ENV_FILE" ]] || {
  echo "Environment file not found: $ENV_FILE" >&2
  echo "Create mobile/.env.dev and add FIGMA_API_KEY=<your Figma personal access token>." >&2
  echo "Ensure mobile/.env.dev is ignored by Git, then retry." >&2
  exit 1
}

PUBSPEC="$(dirname "$ENV_FILE")/pubspec.yaml"
if [[ -f "$PUBSPEC" ]] && grep -Eq '^[[:space:]]*-[[:space:]]*(\.env\.dev|\.env\.\*)[[:space:]]*$' "$PUBSPEC"; then
  echo "Refusing to continue: secret-bearing .env.dev is declared as a Flutter asset in $PUBSPEC" >&2
  echo "Separate public runtime config from the local Figma secret, then retry." >&2
  exit 1
fi

if [[ -n "$REPO_ROOT" ]]; then
  git -C "$REPO_ROOT" check-ignore -q "$ENV_FILE" || {
    echo "Refusing to continue: token file is not ignored by Git: $ENV_FILE" >&2
    echo "Add mobile/.env.dev to .gitignore, then retry." >&2
    exit 1
  }
fi

EXTRACT_TOKEN_PY="$(mktemp)"
trap 'rm -f "$EXTRACT_TOKEN_PY"' EXIT
cat > "$EXTRACT_TOKEN_PY" <<'PY'
import pathlib, re, sys
path = pathlib.Path(sys.argv[1])
q = chr(39)
pattern = re.compile(
    r'^\s*(?:export\s+)?FIGMA_API_KEY\s*=\s*(?:"([^"]*)"|' + q + r'([^' + q + r']*)' + q + r'|([^#\s]+))\s*$'
)
for line in path.read_text(encoding="utf-8").splitlines():
    match = pattern.match(line)
    if match:
        print(next((g for g in match.groups() if g is not None), ""))
        break
PY
TOKEN="$(python3 "$EXTRACT_TOKEN_PY" "$ENV_FILE")"
rm -f "$EXTRACT_TOKEN_PY"
trap - EXIT

[[ -n "$TOKEN" ]] || {
  echo "FIGMA_API_KEY is missing or empty in $ENV_FILE" >&2
  echo "Add FIGMA_API_KEY=<your Figma personal access token> to mobile/.env.dev, then retry." >&2
  exit 1
}

mkdir -p "$(dirname "$OUTPUT")"
TEMP="${OUTPUT}.tmp"
HEADERS="${OUTPUT}.headers"
ERROR="${OUTPUT}.error"
rm -f "$TEMP" "$HEADERS" "$ERROR"

HTTP_CODE="$(
  curl -sS \
    -D "$HEADERS" \
    -o "$TEMP" \
    -w "%{http_code}" \
    -H "X-Figma-Token: $TOKEN" \
    --get \
    --data-urlencode "ids=$NODE_ID_QUERY" \
    "https://api.figma.com/v1/files/$FILE_KEY/nodes"
)"

case "$HTTP_CODE" in
  200) ;;
  400) mv "$TEMP" "$ERROR"; echo "HTTP 400: check file key and node ID." >&2; exit 1 ;;
  403) mv "$TEMP" "$ERROR"; echo "HTTP 403: invalid/revoked token, missing scope, or no file access." >&2; exit 1 ;;
  404) mv "$TEMP" "$ERROR"; echo "HTTP 404: file or node not found." >&2; exit 1 ;;
  429)
    mv "$TEMP" "$ERROR"
    RETRY_AFTER="$(awk 'BEGIN{IGNORECASE=1}/^Retry-After:/{gsub("\r","",$2);print $2}' "$HEADERS" | tail -1)"
    echo "HTTP 429: rate limit exceeded. Retry-After=${RETRY_AFTER:-unknown}" >&2
    exit 1
    ;;
  *) mv "$TEMP" "$ERROR"; echo "Figma API failed with HTTP $HTTP_CODE." >&2; exit 1 ;;
esac

python3 - "$TEMP" "$NODE_ID_QUERY" <<'PY'
import json, pathlib, sys
path, node_ids = pathlib.Path(sys.argv[1]), sys.argv[2].split(",")
data = json.loads(path.read_text(encoding="utf-8"))
for node_id in node_ids:
    node = data.get("nodes", {}).get(node_id)
    if node is None:
        raise SystemExit(f"Node {node_id!r} is missing from the response")
    if node.get("document") is None:
        raise SystemExit(f"Node {node_id!r} has no document data")
PY

mv "$TEMP" "$OUTPUT"
rm -f "$HEADERS"
echo "$OUTPUT"
