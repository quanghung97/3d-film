#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import re
import ssl
import sys
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen


from figma_env import resolve_token


def tls_context() -> ssl.SSLContext:
    context = ssl.create_default_context()
    # Some python.org macOS installs have no CA bundle configured. Use the
    # system trust bundle, preserving explicit user trust configuration.
    if (sys.platform == "darwin" and not os.environ.get("SSL_CERT_FILE")
            and not os.environ.get("SSL_CERT_DIR")
            and context.cert_store_stats()["x509_ca"] == 0
            and Path("/etc/ssl/cert.pem").is_file()):
        context.load_verify_locations(cafile="/etc/ssl/cert.pem")
    return context


def request_json(url: str, token: str) -> dict:
    request = Request(url, headers={
        "X-Figma-Token": token,
        "Accept": "application/json",
        "User-Agent": "figma-rest-to-flutter",
    })
    try:
        with urlopen(request, timeout=60, context=tls_context()) as response:
            return json.loads(response.read().decode("utf-8"))
    except HTTPError as error:
        raise RuntimeError(f"Figma HTTP {error.code}; inspect access, scope, or rate limit.") from None
    except URLError as error:
        raise RuntimeError(f"Figma request failed: {error}") from error


def download(url: str, output: Path) -> None:
    request = Request(url, headers={"User-Agent": "figma-rest-to-flutter"})
    with urlopen(request, timeout=120, context=tls_context()) as response:
        content = response.read()
    if not content:
        raise RuntimeError("Downloaded asset is empty")
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_bytes(content)


def safe_name(value: str) -> str:
    value = re.sub(r"[^a-zA-Z0-9_-]+", "_", value.strip())
    value = re.sub(r"_+", "_", value).strip("_").lower()
    if not value:
        raise ValueError("Output name cannot be empty")
    return value


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--file-key", required=True)
    parser.add_argument("--node-id", required=True)
    parser.add_argument("--format", required=True, choices=["svg", "png", "jpg", "pdf"])
    parser.add_argument("--scale", type=float, default=2.0)
    parser.add_argument("--env-file")
    parser.add_argument("--output-dir", required=True)
    parser.add_argument("--name", required=True)
    args = parser.parse_args()

    try:
        token, _ = resolve_token(args.env_file)
    except ValueError as error:
        raise SystemExit(str(error)) from error

    query = {"ids": args.node_id, "format": args.format}
    if args.format in {"png", "jpg"}:
        query["scale"] = str(args.scale)

    endpoint = f"https://api.figma.com/v1/images/{args.file_key}?{urlencode(query)}"
    data = request_json(endpoint, token)
    if data.get("err"):
        raise SystemExit(str(data["err"]))

    render_url = data.get("images", {}).get(args.node_id)
    if not render_url:
        raise SystemExit(f"No render URL returned for node {args.node_id}")

    extension = "jpg" if args.format == "jpg" else args.format
    output = Path(args.output_dir).resolve() / f"{safe_name(args.name)}.{extension}"
    download(render_url, output)

    if args.format == "svg":
        text = output.read_text(encoding="utf-8", errors="replace").lstrip()
        if "<svg" not in text[:1000]:
            output.unlink(missing_ok=True)
            raise SystemExit("Downloaded file is not a valid SVG")

    if args.format in {"png", "jpg"}:
        try:
            from PIL import Image
            with Image.open(output) as image:
                image.verify()
        except ImportError:
            pass
        except Exception as error:
            output.unlink(missing_ok=True)
            raise SystemExit(f"Downloaded image is invalid: {error}")

    print(output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
