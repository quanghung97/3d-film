# Summarize a Figma Node

Create a compact Markdown report from a cached Figma node response:

```bash
python3 scripts/summarize_figma_node.py \
  --input .ui-workspace/example/figma_json/node.json \
  --node-id 123:456 \
  --token-manifest tool/figma_tokens/generated/figma_token_manifest.json \
  --output .ui-workspace/example/reports/design_summary.md
```

When `--token-manifest` is provided, the report resolves variable aliases found
in node, text-style, fill, stroke, background, and effect `boundVariables`.
Each binding includes the Figma variable ID, exported token path, and generated
Dart accessor, for example:

```text
fills[0].boundVariables.color
  -> appColors.text.txBaseWhite
  <- Text/tx-base-white (VariableID:155:1525)
```

An unknown ID is reported as unresolved. Do not replace it by matching only a
hex value unless the node has no variable-binding metadata and the fallback is
explicitly documented.

With a manifest, unresolved bindings fail by default. Use
`--allow-unresolved-bindings` only to inspect a knowingly incomplete export;
do not implement those properties until the manifest is corrected.

The manifest is optional so the summarizer remains usable in projects without
generated tokens. When the repository has the manifest, the Figma workflow
must pass it.
