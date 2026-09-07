#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import re
import subprocess
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen


def read_token(path: Path) -> str:
    pattern = re.compile(
        r'^\s*(?:export\s+)?FIGMA_API_KEY\s*=\s*(?:"([^"]*)"|\'([^\']*)\'|([^#\s]+))\s*$'
    )
    for line in path.read_text(encoding="utf-8").splitlines():
        match = pattern.match(line)
        if match:
            token = next((g for g in match.groups() if g is not None), "").strip()
            if token:
                return token
    raise ValueError(
        f"FIGMA_API_KEY is missing or empty in {path}. "
        "Add FIGMA_API_KEY=<your Figma personal access token> to mobile/.env.dev."
    )


def resolve_env_file(value: str | None) -> Path:
    if value:
        return Path(value).expanduser().resolve()

    root = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"],
        capture_output=True,
        text=True,
        check=False,
    )
    base = Path(root.stdout.strip()) if root.returncode == 0 else Path.cwd()
    path = (base / "mobile" / ".env.dev").resolve()
    if not path.is_file():
        raise ValueError(
            f"Environment file not found: {path}. "
            "Create mobile/.env.dev, add "
            "FIGMA_API_KEY=<your Figma personal access token>, and ensure the "
            "file is ignored by Git."
        )
    return path


def verify_ignored(path: Path) -> None:
    root = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"],
        capture_output=True, text=True, check=False,
    )
    if root.returncode != 0:
        return
    result = subprocess.run(
        ["git", "-C", root.stdout.strip(), "check-ignore", "-q", str(path)],
        check=False,
    )
    if result.returncode != 0:
        raise ValueError(
            f"Token file is not ignored by Git: {path}. "
            "Add mobile/.env.dev to .gitignore, then retry."
        )


def verify_not_flutter_asset(path: Path) -> None:
    pubspec = path.parent / "pubspec.yaml"
    if not pubspec.is_file():
        return
    pattern = re.compile(r"^\s*-\s*(?:\.env\.dev|\.env\.\*)\s*$", re.MULTILINE)
    if pattern.search(pubspec.read_text(encoding="utf-8")):
        raise ValueError(
            f"Secret-bearing .env.dev is declared as a Flutter asset in "
            f"{pubspec}. Separate public runtime config from the local Figma "
            "secret, then retry."
        )


def request_json(url: str, token: str) -> dict:
    request = Request(url, headers={
        "X-Figma-Token": token,
        "Accept": "application/json",
        "User-Agent": "figma-rest-to-flutter",
    })
    try:
        with urlopen(request, timeout=60) as response:
            return json.loads(response.read().decode("utf-8"))
    except HTTPError as error:
        body = error.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"Figma HTTP {error.code}: {body[:500]}") from error
    except URLError as error:
        raise RuntimeError(f"Figma request failed: {error}") from error


def download(url: str, output: Path) -> None:
    request = Request(url, headers={"User-Agent": "figma-rest-to-flutter"})
    with urlopen(request, timeout=120) as response:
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
        env_file = resolve_env_file(args.env_file)
        verify_ignored(env_file)
        verify_not_flutter_asset(env_file)
        token = read_token(env_file)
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
