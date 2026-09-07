# Fetch Figma Nodes

Fetch one target node:

```bash
bash scripts/fetch_figma_node.sh \
  --file-key "$FILE_KEY" \
  --node-id 123:456 \
  --output node.json \
  --env-file mobile/.env.dev
```

Fetch a dependency batch using repeatable IDs or an inventory output file:

```bash
bash scripts/fetch_figma_node.sh \
  --file-key "$FILE_KEY" \
  --node-ids-file component_ids.txt \
  --output components-01.json \
  --env-file mobile/.env.dev
```

The script reads `FIGMA_API_KEY` without printing it, verifies every requested
node is present, and handles Figma HTTP errors explicitly. Keep successful
responses in the task workspace and do not refetch unchanged nodes.

If the selected env file/key is absent or empty, use the literal `FIGMA_API_KEY`
in `~/.zshrc`. Both fetch and export use `figma_env.py`; no shell file is sourced.
