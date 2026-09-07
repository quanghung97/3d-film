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

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
AUTH_HEADER="$(mktemp)"
trap 'rm -- "$AUTH_HEADER"' EXIT
python3 "$SCRIPT_DIR/figma_env.py" --env-file "$ENV_FILE" --header-file "$AUTH_HEADER"

mkdir -p "$(dirname "$OUTPUT")"
TEMP="${OUTPUT}.tmp"
HEADERS="${OUTPUT}.headers"
ERROR="${OUTPUT}.error"
rm -f "$TEMP" "$HEADERS" "$ERROR"

HTTP_CODE="$(
  curl -sS --connect-timeout 15 --max-time 90 \
    -D "$HEADERS" \
    -o "$TEMP" \
    -w "%{http_code}" \
    -H "@$AUTH_HEADER" \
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
