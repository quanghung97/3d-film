# Compare controlled screenshots

Read `../references/visual-verification.md` for capture conditions and normalization.
Install `requirements.txt` in the tooling Python environment.

```bash
python3 "$SKILL_DIR/scripts/compare_screenshots.py" \
  --reference reference.png --actual actual.png \
  --output-dir diff/raw --channel-tolerance 0
```

Repeat with a diagnostic tolerance (such as 8) in a separate directory. The script
requires equal dimensions, converts to RGBA, and includes alpha in differences.
Outputs absolute/enhanced diff, overlay, threshold mask and `metrics.json`.
Raw bounds include RGB-only and alpha-only differences. A successful process exit
means measurement completed, not that the images match: inspect changed pixels.
