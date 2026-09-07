"""Shared tooling-only environment checks; never source dotenv as shell code."""
from __future__ import annotations

import argparse
import re
import subprocess
from pathlib import Path


def flutter_root() -> Path:
    result = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True
    )
    base = Path(result.stdout.strip()) if result.returncode == 0 else Path.cwd()
    for candidate in [base / "mobile", base, Path.cwd(), *Path.cwd().parents]:
        if (candidate / "pubspec.yaml").is_file():
            return candidate.resolve()
    raise ValueError("Cannot locate Flutter package; run from its checkout.")


def resolve_env_file(value: str | None) -> Path:
    path = Path(value).expanduser().resolve() if value else flutter_root() / ".env.dev"
    if not path.is_file():
        raise ValueError(f"Environment file not found: {path}. Add FIGMA_API_KEY there.")
    return path


def verify_ignored(path: Path) -> None:
    result = subprocess.run(
        ["git", "-C", str(flutter_root()), "check-ignore", "-q", str(path)],
        capture_output=True,
    )
    if result.returncode != 0:
        raise ValueError(f"Token file must be untracked and ignored by Git: {path}")


def load_yaml(path: Path) -> dict:
    try:
        import yaml
    except ImportError:
        raise ValueError("Install scripts/requirements.txt in your tooling Python environment.") from None
    try:
        data = yaml.safe_load(path.read_text(encoding="utf-8"))
    except yaml.YAMLError:
        raise ValueError(f"Invalid YAML: {path}") from None
    if not isinstance(data, dict):
        raise ValueError(f"Expected YAML mapping: {path}")
    return data


def verify_not_flutter_asset(path: Path, package_root: Path | None = None) -> None:
    root = package_root or flutter_root()
    data = load_yaml(root / "pubspec.yaml")
    flutter = data.get("flutter", {})
    if not isinstance(flutter, dict):
        raise ValueError("flutter must be a YAML mapping")
    assets = flutter.get("assets", []) or []
    if not isinstance(assets, list):
        raise ValueError("flutter.assets must be a YAML list")
    for asset in assets:
        entry = asset.get("path") if isinstance(asset, dict) else asset
        if not isinstance(entry, str):
            raise ValueError("Unsupported Flutter asset declaration; inspect before using credentials.")
        target = (root / entry).resolve()
        # Conservatively reject ancestor directory declarations as well, including
        # symlink aliases and flavor-qualified asset paths.
        if target == path.resolve() or (entry.endswith("/") and target in path.resolve().parents):
            raise ValueError(f"Token file is declared as a Flutter asset in {root / 'pubspec.yaml'}")


def read_token(path: Path, *, required: bool = True) -> str:
    pattern = re.compile(
        r'''^\s*(?:export\s+)?FIGMA_API_KEY\s*=\s*(?:"([^"\r\n]*)"|'([^'\r\n]*)'|([^#;\s]*))\s*;?\s*(?:#.*)?$'''
    )
    values = []
    for line in path.read_text(encoding="utf-8").splitlines():
        match = pattern.fullmatch(line)
        if match:
            values.append(next(g for g in match.groups() if g is not None).strip())
        elif re.match(r'^\s*(?:export\s+)?FIGMA_API_KEY\s*=', line):
            raise ValueError(f"Unsupported FIGMA_API_KEY assignment in {path}; use a literal value.")
    if not required and (not values or values == [""]):
        return ""
    if len(values) != 1 or not values[0] or any(ord(c) < 32 for c in values[0]):
        raise ValueError(f"Require one non-empty FIGMA_API_KEY in {path}; value is not logged.")
    return values[0]


def resolve_token(value: str | None = None, *, zshrc: Path | None = None) -> tuple[str, Path]:
    """Prefer local dotenv, then a literal ~/.zshrc assignment; never execute either."""
    env_file = Path(value).expanduser().resolve() if value else flutter_root() / ".env.dev"
    if env_file.is_file():
        token = read_token(env_file, required=False)
        if token:
            verify_ignored(env_file)
            verify_not_flutter_asset(env_file)
            return token, env_file
    shell_file = (zshrc or Path.home() / ".zshrc").expanduser().resolve()
    if shell_file.is_file():
        token = read_token(shell_file, required=False)
        if token:
            if "$" in token or "`" in token or "\\" in token:
                raise ValueError("Use a literal FIGMA_API_KEY assignment in ~/.zshrc; shell expressions are not executed.")
            verify_not_flutter_asset(shell_file)
            return token, shell_file
    raise ValueError("No FIGMA_API_KEY found in the selected .env.dev or ~/.zshrc. Add one non-empty literal assignment.")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--env-file")
    parser.add_argument("--header-file", type=Path)
    args = parser.parse_args()
    try:
        token, path = resolve_token(args.env_file)
        if args.header_file:
            # Caller supplies a private mktemp file; chmod before writing a secret.
            args.header_file.touch(mode=0o600, exist_ok=True)
            args.header_file.chmod(0o600)
            args.header_file.write_text(f"X-Figma-Token: {token}\n", encoding="utf-8")
        else:
            print(path)
    except (ValueError, OSError) as error:
        raise SystemExit(str(error)) from None


if __name__ == "__main__":
    main()
