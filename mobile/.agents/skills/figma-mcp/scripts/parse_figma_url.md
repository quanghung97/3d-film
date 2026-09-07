# `parse_figma_url.py`

Copy the code below to `scripts/parse_figma_url.py`.

```python
#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import re
import shlex
from urllib.parse import parse_qs, unquote, urlparse

SUPPORTED_PATH_TYPES = {"design", "file", "proto", "board"}


def normalize_node_id(raw_node_id: str) -> str:
    value = unquote(raw_node_id).strip()
    if not value:
        raise ValueError("Missing node-id")
    if ":" in value:
        if not re.fullmatch(r"\d+:\d+", value):
            raise ValueError(f"Unsupported node-id format: {value!r}")
        return value
    match = re.fullmatch(r"(\d+)-(\d+)", value)
    if not match:
        raise ValueError(
            f"Unsupported node-id format: {value!r}. "
            "Expected 523-2573 or 523:2573."
        )
    return f"{match.group(1)}:{match.group(2)}"


def parse_figma_url(raw_url: str) -> tuple[str, str]:
    parsed = urlparse(raw_url.strip())
    if parsed.scheme not in {"http", "https"}:
        raise ValueError("Figma URL must use http or https")
    hostname = (parsed.hostname or "").lower()
    if hostname not in {"figma.com", "www.figma.com"}:
        raise ValueError(f"Unsupported hostname: {hostname!r}")
    parts = [part for part in parsed.path.split("/") if part]
    if len(parts) < 2:
        raise ValueError("Invalid Figma URL: missing file key")
    if parts[0] not in SUPPORTED_PATH_TYPES:
        raise ValueError(f"Unsupported Figma URL type: {parts[0]!r}")
    file_key = parts[1].strip()
    if not file_key:
        raise ValueError("Invalid Figma URL: empty file key")
    raw_node_id = parse_qs(parsed.query).get("node-id", [""])[0]
    return file_key, normalize_node_id(raw_node_id)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("url")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    try:
        file_key, node_id = parse_figma_url(args.url)
    except ValueError as error:
        parser.error(str(error))
    if args.json:
        print(json.dumps({"file_key": file_key, "node_id": node_id}, indent=2))
    else:
        print(f"FILE_KEY={shlex.quote(file_key)}")
        print(f"NODE_ID={shlex.quote(node_id)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
```
