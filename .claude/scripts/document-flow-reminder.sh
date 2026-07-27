#!/usr/bin/env bash
# Stop-hook reminder: after Claude finishes responding, nudge (NON-BLOCKING) to keep
# docs/architecture/ in sync with the code that just changed.
#
# Two signals, in priority order:
#   1. STALE DOC — a file you just changed is referenced by an existing
#      docs/architecture/*.md (via its `related:` frontmatter or an entry-point path).
#      → name those docs so they get UPDATED, not just created.
#   2. NEW DOC — there are uncommitted SOURCE changes (outside docs/ + agent-config
#      dirs) but nothing maps to an existing doc → the generic "consider /document-flow"
#      nudge to capture a NEW flow.
#
# Non-blocking by design: prints exit-0 JSON with a top-level `systemMessage` (shown to
# the user only). It does NOT use {"decision":"block"} (which would force Claude to keep
# working) nor `additionalContext` (which would inject into the model).
#
# Throttled per session AND per signal-content: the marker key includes a hash of what
# we're about to say, so a newly-stale doc still gets surfaced even if a generic nudge
# already fired this session. Wired via the Stop hook in .claude/settings.json.
set -euo pipefail

input="$(cat)"

# session_id drives the throttle marker; tolerate jq being absent.
session_id=""
if command -v jq >/dev/null 2>&1; then
  session_id="$(printf '%s' "$input" | jq -r '.session_id // ""' 2>/dev/null || true)"
fi
[ -n "$session_id" ] || session_id="unknown"
# session_id feeds a marker file path below; strip any "/" so it can't escape
# the marker dir.
session_id="${session_id//\//_}"

root="${CLAUDE_PROJECT_DIR:-$PWD}"

# Only nudge inside a git repo.
git -C "$root" rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

# --- Emit helper: print a systemMessage as exit-0 JSON, throttled by session+content. ---
emit() {
  local msg="$1" kind="$2" sig="$3"
  local hash
  hash="$(printf '%s' "$sig" | cksum 2>/dev/null | awk '{print $1}' || true)"
  [ -n "$hash" ] || hash="0"
  local marker_dir="${TMPDIR:-/tmp}/claude-docflow-reminder"
  local marker="$marker_dir/${session_id}-${kind}-${hash}"
  [ -f "$marker" ] && exit 0
  mkdir -p "$marker_dir" 2>/dev/null || true
  : > "$marker" 2>/dev/null || true
  if command -v jq >/dev/null 2>&1; then
    jq -cn --arg m "$msg" '{systemMessage: $m}'
  else
    # No jq: escape backslashes and double-quotes so doc names containing them
    # can't break the JSON.
    local escaped
    escaped="$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g')"
    printf '{"systemMessage":"%s"}\n' "$escaped"
  fi
  exit 0
}

# --- Collect changed paths (root-relative), descending into submodules. ---
# Parses `git status --porcelain`: drop the 2-char XY status + space (${line:3}),
# take the post-arrow target for renames, and keep only paths containing "/" to
# avoid false-positives on bare top-level files (e.g. README.md) and submodule
# pointer lines (backend, frontend, mobile, docs show with no trailing path).
changed=""
collect() {
  local base="$1" prefix="$2" line p
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    p="${line:3}"
    case "$p" in *" -> "*) p="${p##* -> }";; esac
    p="${p%/}"                     # strip trailing slash (untracked dirs)
    [ -n "$p" ] || continue
    case "$p" in *"/"*) ;; *) continue;; esac   # require a path separator
    changed+="${prefix}${p}"$'\n'
  done < <(git -C "$base" -c core.quotepath=false status --porcelain 2>/dev/null || true)
}

collect "$root" ""
# Submodules: root status shows them as a single pointer line, so descend to get
# their changed files. `docs` is itself a submodule — skip it (we don't document docs).
while IFS= read -r sub; do
  [ -n "$sub" ] || continue
  [ "$sub" = "docs" ] && continue
  collect "$root/$sub" "$sub/"
done < <(git -C "$root" submodule foreach --quiet 'echo "$displaypath"' 2>/dev/null || true)

# Drop anything under docs/ — changing a doc itself isn't a code change.
changed="$(printf '%s' "$changed" | grep -v '^docs/' || true)"

# --- Signal 1: which existing architecture docs reference a changed file? ---
arch_dir="$root/docs/architecture"
stale=""
if [ -n "$changed" ] && [ -d "$arch_dir" ]; then
  while IFS= read -r doc; do
    [ -n "$doc" ] || continue
    case "$(basename "$doc")" in 00-readme.md) continue;; esac
    if printf '%s' "$changed" | grep -Fqf - "$doc" 2>/dev/null; then
      stale+="$(basename "$doc")"$'\n'
    fi
  done < <(find "$arch_dir" -maxdepth 1 -name '*.md' -type f 2>/dev/null || true)
fi

if [ -n "$stale" ]; then
  list="$(printf '%s' "$stale" | sort -u | paste -sd ', ' -)"
  msg="📝 Bạn vừa sửa code mà các doc kiến trúc sau tham chiếu — cập nhật lại nếu hành vi đổi: ${list}. (chạy /document-flow <feature> hoặc skill documenting-feature-flow)"
  emit "$msg" "stale" "$(printf '%s' "$stale" | sort -u)"
fi

# --- Signal 2: source changed but no doc maps to it → suggest creating a new flow doc. ---
# Reuse git pathspecs so the exclusion is robust against submodules/renames/untracked dirs.
src="$(git -C "$root" status --porcelain -- . \
  ':(exclude)docs/' ':(exclude).claude/' ':(exclude).agents/' ':(exclude).codex/' 2>/dev/null \
  | head -n1 || true)"
if [ -n "$src" ]; then
  msg="💡 Vừa thay đổi code? Cân nhắc chạy /document-flow để sinh tài liệu kiến trúc (mermaid flow) vào docs/architecture/."
  emit "$msg" "generic" "generic"
fi

exit 0
