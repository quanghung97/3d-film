#!/usr/bin/env bash
# codegraph-post-commit.sh — PostToolUse hook: after a bash tool runs
# a git commit command, re-run codegraph sync.

set -euo pipefail

# The PostToolUse hook receives tool info via stdin (JSON).
# We check if the tool was "Bash" and the command contains "git commit".
INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null || echo "")
TOOL_INPUT=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('command',''))" 2>/dev/null || echo "")

# Only act on Bash tool calls that contain "git commit"
if [ "$TOOL_NAME" != "Bash" ]; then
  exit 0
fi

if echo "$TOOL_INPUT" | grep -qE '\bgit\b.*\bcommit\b'; then
  exec bash "$CLAUDE_PROJECT_DIR/.claude/scripts/codegraph-sync.sh"
fi
