# Export a Figma render

Use the executable as the canonical implementation; do not copy source code.
Install `requirements.txt` and follow the environment checks in `../SKILL.md`.

```bash
python3 "$SKILL_DIR/scripts/export_figma_assets.py" \
  --file-key "$FILE_KEY" --node-id "$NODE_ID" --format png --scale 2 \
  --env-file "$FLUTTER_ROOT/.env.dev" --output-dir "$WORKSPACE/figma_screenshots" \
  --name reference
```

The env path defaults to the detected Flutter package, including standalone
checkouts. `figma_env.py` verifies Git ignore and parsed Flutter asset declarations
for a selected project token. If the env file/key is absent or empty, it reads
a literal `FIGMA_API_KEY` from `~/.zshrc` without executing shell configuration. PNG/JPG, SVG and PDF are supported; scale applies to
raster formats. Keep references as PNG. Authenticated calls go only to Figma API;
asset download URLs returned by the API receive no token. Reuse successful renders
within the same design snapshot. HTTP/access failures leave verification open.

On macOS, if Python has an empty default CA store, the exporter loads the system
`/etc/ssl/cert.pem` trust bundle. Explicit `SSL_CERT_FILE`/`SSL_CERT_DIR` settings
are preserved. Certificate verification stays enabled.
