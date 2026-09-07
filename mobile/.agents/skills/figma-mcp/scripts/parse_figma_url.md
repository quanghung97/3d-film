# Parse a Figma URL

Run the maintained Python script; do not copy or regenerate its implementation.

```bash
python3 "$SKILL_DIR/scripts/parse_figma_url.py" "$FIGMA_URL" --json
```

Supports design/file/proto/board URLs on figma.com. Requires `node-id` and
normalizes `12-34` to `12:34`. Without `--json`, emits shell-quoted assignments.
Invalid host, path or node IDs fail with a nonzero exit status.
