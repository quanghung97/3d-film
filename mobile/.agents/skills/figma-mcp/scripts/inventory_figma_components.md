# Inventory Figma Components

Inspect a target subtree before writing Flutter code:

```bash
python3 scripts/inventory_figma_components.py \
  --input .ui-workspace/example/figma_json/node.json \
  --root-node-id 123:456 \
  --output .ui-workspace/example/reports/component_inventory.md \
  --node-ids-output .ui-workspace/example/reports/component_ids.txt
```

The report records the meaningful node tree, dimensions, text/description
evidence, instances, local/remote component metadata, generic names, duplicate
names, and candidate Dart names requiring human review. The ID file contains
unfetched local component/component-set definitions.

Fetch that batch, then inventory all cached responses together:

```bash
bash scripts/fetch_figma_node.sh \
  --file-key "$FILE_KEY" \
  --node-ids-file component_ids.txt \
  --output components-01.json \
  --env-file mobile/.env.dev

python3 scripts/inventory_figma_components.py \
  --input node.json \
  --input components-01.json \
  --root-node-id 123:456 \
  --output component_inventory.md \
  --node-ids-output component_ids-02.txt
```

Repeat with numbered response files until the ID output is empty AND there are
no unknown-source dependencies in the report. Missing metadata stays unresolved. Do not fetch
remote library definitions using the current file key. Reuse the repository's
matching App* component first; request the extra library scope only when the
remote definition is essential and the user authorizes it.
