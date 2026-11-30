#!/usr/bin/env python3
"""Stage checksum-pinned Google Filament v1.81.0 artifacts for Thermion.

Run this before Flutter builds. The supplied command, when present, inherits a
task-specific material-tools cache path so the native-asset hook cannot fall back to R2.
"""

from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
import platform as host_platform
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
PACKAGE = ROOT / "thermion_dart"
BOOTSTRAP_ROOT = PACKAGE / ".dart_tool" / "thermion_dart" / "bootstrap"
MATERIAL_TOOLS_CACHE_ROOT = PACKAGE / ".dart_tool" / "thermion_dart" / "filament-tools"
SUPPORTED_TARGETS = ("ios-simulator", "ios-device", "android", "macos")
ANDROID_ABIS = ("arm64-v8a", "armeabi-v7a", "x86", "x86_64")
FILAMENT_SOURCE_ROOT = "https://raw.githubusercontent.com/google/filament"


class BootstrapError(RuntimeError):
    pass


@dataclass(frozen=True)
class Target:
    key: str
    asset_key: str
    cache_platform: str
    slice_name: str | None = None
    abis: tuple[str, ...] = ()


TARGETS = {
    "ios-simulator": Target(
        "ios-simulator", "ios", "ios-simulator", "ios-arm64_x86_64-simulator"
    ),
    "ios-device": Target("ios-device", "ios", "ios", "ios-arm64"),
    "android": Target("android", "android", "android", abis=ANDROID_ABIS),
    "macos": Target("macos", "macos", "macos", "arm64"),
}


def load_manifest(package_root: Path = PACKAGE) -> dict[str, Any]:
    repo_root = package_root.parent
    manifest_path = repo_root / "filament.release.json"
    try:
        manifest = json.loads(manifest_path.read_text())
    except (OSError, json.JSONDecodeError) as error:
        raise BootstrapError(f"Could not read {manifest_path}: {error}") from error

    version_file = repo_root / "filament.version"
    version = version_file.read_text().split()[1]
    if manifest.get("version") != version:
        raise BootstrapError(
            f"filament.release.json pins {manifest.get('version')}, but "
            f"filament.version pins {version}. Update both together."
        )

    for key in ("ios", "macos", "android"):
        asset = manifest.get("releaseAssets", {}).get(key, {})
        digest = asset.get("sha256", "")
        if len(digest) != 64 or any(c not in "0123456789abcdef" for c in digest):
            raise BootstrapError(f"Missing full SHA-256 pin for the {key} release asset.")
        if f"/{version}/" not in asset.get("url", ""):
            raise BootstrapError(f"The {key} release URL is not pinned to {version}.")

    header = manifest.get("stbImageHeader", {})
    digest = header.get("sha256", "")
    if len(digest) != 64 or any(c not in "0123456789abcdef" for c in digest):
        raise BootstrapError("Missing full SHA-256 pin for the v1.81.0 stb_image.h header.")
    if f"/{version}/" not in header.get("url", ""):
        raise BootstrapError("The stb_image.h URL is not pinned to the Filament tag.")

    bluevk_headers = manifest.get("bluevkHeaders", {})
    if not bluevk_headers:
        raise BootstrapError("Missing SHA-256 pins for the Filament BlueVK/Vulkan headers.")
    for name, digest in bluevk_headers.items():
        relative = Path(name)
        if relative.is_absolute() or ".." in relative.parts or not relative.parts:
            raise BootstrapError(f"Invalid relative BlueVK header path: {name!r}.")
        if len(digest) != 64 or any(c not in "0123456789abcdef" for c in digest):
            raise BootstrapError(f"Missing full SHA-256 pin for BlueVK header {name}.")

    android_headers = manifest.get("androidPlatformHeaders", {})
    if not android_headers:
        raise BootstrapError("Missing SHA-256 pins for Filament's Android platform headers.")
    for name, digest in android_headers.items():
        relative = Path(name)
        if relative.is_absolute() or len(relative.parts) != 1 or relative.suffix != ".h":
            raise BootstrapError(f"Invalid Android platform header name: {name!r}.")
        if len(digest) != 64 or any(c not in "0123456789abcdef" for c in digest):
            raise BootstrapError(f"Missing full SHA-256 pin for Android platform header {name}.")
    return manifest


def resolve_targets(target: str) -> list[Target]:
    if target == "all":
        return [TARGETS[key] for key in SUPPORTED_TARGETS]
    if target not in TARGETS:
        raise BootstrapError(
            f"Unsupported Filament bootstrap target: {target}. "
            f"Supported targets: {', '.join(SUPPORTED_TARGETS)}, all."
        )
    return [TARGETS[target]]


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def verify_sha256(path: Path, expected: str, label: str) -> None:
    actual = sha256_file(path)
    if actual != expected:
        raise BootstrapError(
            f"SHA-256 mismatch for {label}: expected {expected}, got {actual}."
        )


def _run(command: list[str], *, cwd: Path | None = None, env: dict[str, str] | None = None) -> str:
    try:
        result = subprocess.run(
            command, cwd=cwd, env=env, capture_output=True, text=True, check=False
        )
    except OSError as error:
        raise BootstrapError(f"Could not run {command[0]}: {error}") from error
    if result.returncode != 0:
        detail = (result.stderr or result.stdout).strip()
        raise BootstrapError(
            f"Command failed ({result.returncode}): {' '.join(command)}"
            + (f"\n{detail[-2000:]}" if detail else "")
        )
    return result.stdout.strip()


def _download(url: str, destination: Path, expected_sha256: str, label: str) -> Path:
    destination.parent.mkdir(parents=True, exist_ok=True)
    if destination.is_file():
        try:
            verify_sha256(destination, expected_sha256, label)
            return destination
        except BootstrapError:
            destination.unlink()

    partial = destination.with_name(destination.name + ".part")
    partial.unlink(missing_ok=True)
    _run(
        [
            "curl",
            "--fail",
            "--location",
            "--silent",
            "--show-error",
            "--retry",
            "3",
            "--output",
            str(partial),
            url,
        ]
    )
    try:
        verify_sha256(partial, expected_sha256, label)
    except BootstrapError:
        partial.unlink(missing_ok=True)
        raise
    partial.replace(destination)
    print(f"Verified {label}: SHA-256 {expected_sha256}")
    return destination


def _extract(asset: Path, expected_sha256: str, name: str) -> Path:
    extract_root = BOOTSTRAP_ROOT / "extract" / name
    marker = extract_root / ".source-sha256"
    root = extract_root / "filament"
    if marker.is_file() and marker.read_text().strip() == expected_sha256 and root.is_dir():
        return root
    shutil.rmtree(extract_root, ignore_errors=True)
    extract_root.mkdir(parents=True)
    _run(["tar", "-xzf", str(asset), "-C", str(extract_root)])
    if not root.is_dir():
        raise BootstrapError(f"{asset.name} did not contain the expected filament/ directory.")
    marker.write_text(expected_sha256 + "\n")
    return root


def _ensure_r2_pin_file_is_empty() -> None:
    pin_path = PACKAGE / "filament.libs.json"
    try:
        pins = json.loads(pin_path.read_text())
    except (OSError, json.JSONDecodeError) as error:
        raise BootstrapError(f"Could not read {pin_path}: {error}") from error
    if pins:
        raise BootstrapError(
            "filament.libs.json still contains R2 ZIP digests. Remove stale pins "
            "or publish matching v1.81.0 ZIPs before using this local-source bootstrap."
        )


def _cache_path(target: Target, version: str, mode: str = "release") -> Path:
    return PACKAGE / ".dart_tool" / "thermion_dart" / "lib" / version / target.cache_platform / mode


def _cache_is_valid(cache: Path, target: Target, source: dict[str, Any]) -> bool:
    if not (cache / "success").is_file() or not (cache / "include" / "filament" / "Engine.h").is_file():
        return False
    header = cache / "include" / "third_party" / "stb" / "stb_image.h"
    try:
        verify_sha256(header, source["stbImageHeaderSha256"], "cached stb_image.h")
        metadata = json.loads((cache / "SOURCE.json").read_text())
    except (OSError, json.JSONDecodeError, BootstrapError):
        return False
    if metadata != source:
        return False
    for name, digest in source["bluevkHeadersSha256"].items():
        try:
            verify_sha256(cache / "include" / name, digest, f"cached {name}")
        except (OSError, BootstrapError):
            return False
    if target.key == "android":
        for name, digest in source["androidPlatformHeadersSha256"].items():
            try:
                verify_sha256(
                    cache / "include" / "utils" / "android" / name,
                    digest,
                    f"cached utils/android/{name}",
                )
            except (OSError, BootstrapError):
                return False
    if target.abis:
        return all((cache / abi / "libfilament.a").is_file() for abi in target.abis)
    if target.key == "macos":
        return (cache / "libfilament.a").is_file() and len(list(cache.glob("*.a"))) == 40
    return len(list(cache.glob("*.a"))) == 32


def _verify_archives(libraries: list[Path], required_arch: str) -> None:
    for library in libraries:
        archs = _run(["lipo", "-archs", str(library)]).split()
        if required_arch not in archs:
            raise BootstrapError(
                f"{library.name} in the selected iOS slice lacks {required_arch} (found: {' '.join(archs)})."
            )


def _stage_libraries(
    target: Target,
    mode: str,
    manifest: dict[str, Any],
    release_root: Path,
    stb_header: Path,
    bluevk_headers: dict[str, Path],
    android_platform_headers: dict[str, Path],
) -> Path:
    version = manifest["version"]
    asset = manifest["releaseAssets"][target.asset_key]
    source: dict[str, Any] = {
        "version": version,
        "platform": target.cache_platform,
        "mode": mode,
        "sourceBuildMode": "release",
        "releaseAssetUrl": asset["url"],
        "releaseAssetSha256": asset["sha256"],
        "slice": target.slice_name,
        "abis": list(target.abis),
        "stbImageHeaderSha256": manifest["stbImageHeader"]["sha256"],
        "bluevkHeadersSha256": manifest["bluevkHeaders"],
    }
    if target.key == "android":
        source["androidPlatformHeadersSha256"] = manifest["androidPlatformHeaders"]
    destination = _cache_path(target, version, mode)
    if _cache_is_valid(destination, target, source):
        print(f"Using verified local cache: {destination}")
        return destination

    staging = destination.with_name(destination.name + f".bootstrap-{os.getpid()}")
    shutil.rmtree(staging, ignore_errors=True)
    staging.mkdir(parents=True)
    try:
        source_root = release_root / "include"
        if not source_root.is_dir():
            raise BootstrapError(f"{release_root} is missing include/.")
        shutil.copytree(source_root, staging / "include")
        stb_destination = staging / "include" / "third_party" / "stb" / "stb_image.h"
        stb_destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(stb_header, stb_destination)
        for name, header_source in bluevk_headers.items():
            destination_header = staging / "include" / name
            destination_header.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(header_source, destination_header)
        if target.key == "android":
            if set(android_platform_headers) != set(manifest["androidPlatformHeaders"]):
                raise BootstrapError("Android platform headers do not match the manifest pins.")
            for name, header_source in android_platform_headers.items():
                verify_sha256(
                    header_source,
                    manifest["androidPlatformHeaders"][name],
                    f"Filament {version} utils/android/{name}",
                )
                destination_header = staging / "include" / "utils" / "android" / name
                destination_header.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(header_source, destination_header)

        lib_root = release_root / "lib"
        if target.abis:
            for abi in target.abis:
                source_dir = lib_root / abi
                libraries = sorted(source_dir.glob("*.a"))
                if not (source_dir / "libfilament.a").is_file() or not libraries:
                    raise BootstrapError(f"Official Android release does not contain {abi}/libfilament.a.")
                shutil.copytree(source_dir, staging / abi)
        elif target.key == "macos":
            source_dir = lib_root / "arm64"
            libraries = sorted(source_dir.glob("*.a"))
            if len(libraries) != 40:
                raise BootstrapError(f"Expected 40 official macOS arm64 libraries, found {len(libraries)}.")
            for library in libraries:
                shutil.copy2(library, staging / library.name)
            _verify_archives(libraries, "arm64")
        else:
            xcframeworks = sorted(lib_root.glob("*.xcframework"))
            if len(xcframeworks) != 32:
                raise BootstrapError(
                    f"Expected 32 official iOS XCFrameworks, found {len(xcframeworks)}."
                )
            copied: set[str] = set()
            for xcframework in xcframeworks:
                slice_dir = xcframework / str(target.slice_name)
                libraries = sorted(slice_dir.rglob("*.a"))
                if len(libraries) != 1:
                    raise BootstrapError(
                        f"Expected one static library in {slice_dir}, found {len(libraries)}."
                    )
                library = libraries[0]
                if library.name in copied:
                    raise BootstrapError(f"Duplicate library name in iOS release: {library.name}.")
                copied.add(library.name)
                shutil.copy2(library, staging / library.name)
            if len(copied) != 32:
                raise BootstrapError(f"Expected 32 iOS static libraries, staged {len(copied)}.")
            _verify_archives(sorted(staging.glob("*.a")), "arm64")

        (staging / "SOURCE.json").write_text(json.dumps(source, indent=2) + "\n")
        (staging / "success").write_text("SUCCESS\n")
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.rmtree(destination, ignore_errors=True)
        staging.replace(destination)
    except Exception:
        shutil.rmtree(staging, ignore_errors=True)
        raise

    print(f"Staged {target.key} Filament {version} libraries: {destination}")
    return destination


def _tools_cache_dir() -> Path:
    return MATERIAL_TOOLS_CACHE_ROOT / "filament-v1.81.0-native-macos"


def _matc_smoke(matc: Path) -> bool:
    smoke_root = BOOTSTRAP_ROOT / "matc-smoke"
    shutil.rmtree(smoke_root, ignore_errors=True)
    smoke_root.mkdir(parents=True)
    source = smoke_root / "smoke.mat"
    output = smoke_root / "smoke.filamat"
    source.write_text("material { name : smoke_matc, shadingModel : unlit }\n")
    try:
        _run([str(matc), "-a", "metal", "-o", str(output), str(source)])
    except BootstrapError:
        return False
    return output.is_file() and output.stat().st_size > 0


def _ensure_host_tools(manifest: dict[str, Any], mac_release_root: Path) -> Path:
    if host_platform.system() != "Darwin":
        raise BootstrapError("Filament v1.81.0 native materials bootstrap requires a macOS build host.")
    host_arch = host_platform.machine().lower()
    if host_arch not in ("arm64", "aarch64"):
        raise BootstrapError(
            f"The official v1.81.0 macOS matc/resgen archive is arm64; host is {host_arch}."
        )

    tool_cache = _tools_cache_dir()
    matc = tool_cache / "bin" / "matc"
    resgen = tool_cache / "bin" / "resgen"
    hashes = manifest["hostTools"]

    def valid_tools() -> bool:
        try:
            verify_sha256(matc, hashes["matcSha256"], "cached matc")
            verify_sha256(resgen, hashes["resgenSha256"], "cached resgen")
            if "arm64" not in _run(["lipo", "-archs", str(matc)]).split():
                return False
            return _matc_smoke(matc)
        except (OSError, BootstrapError):
            return False

    if valid_tools():
        print(f"Using verified local matc/resgen cache: {tool_cache}")
        return tool_cache

    source_bin = mac_release_root / "bin"
    staging = tool_cache.with_name(tool_cache.name + f".bootstrap-{os.getpid()}")
    shutil.rmtree(staging, ignore_errors=True)
    (staging / "bin").mkdir(parents=True)
    try:
        for name, key in (("matc", "matcSha256"), ("resgen", "resgenSha256")):
            source = source_bin / name
            if not source.is_file():
                raise BootstrapError(f"Official macOS archive is missing bin/{name}.")
            verify_sha256(source, hashes[key], f"official {name}")
            destination = staging / "bin" / name
            shutil.copy2(source, destination)
            destination.chmod(destination.stat().st_mode | 0o111)

        if "arm64" not in _run(["lipo", "-archs", str(staging / "bin" / "matc")]).split():
            raise BootstrapError("Official matc does not contain the required macOS arm64 host slice.")
        version_output = _run([str(staging / "bin" / "matc"), "--version"])
        if version_output.strip() != "81":
            raise BootstrapError(f"Expected matc v1.81.0, but `matc --version` returned {version_output!r}.")
        if not _matc_smoke(staging / "bin" / "matc"):
            raise BootstrapError("Official v1.81.0 matc failed the Metal smoke material.")

        tool_cache.parent.mkdir(parents=True, exist_ok=True)
        shutil.rmtree(tool_cache, ignore_errors=True)
        staging.replace(tool_cache)
    except Exception:
        shutil.rmtree(staging, ignore_errors=True)
        raise

    print(f"Staged verified Filament v1.81.0 matc/resgen: {tool_cache}")
    return tool_cache


def _download_bluevk_headers(manifest: dict[str, Any], downloads: Path) -> dict[str, Path]:
    version = manifest["version"]
    pins = manifest["bluevkHeaders"]

    def download(item: tuple[str, str]) -> tuple[str, Path]:
        name, digest = item
        destination = downloads / "bluevk" / name
        url = f"{FILAMENT_SOURCE_ROOT}/{version}/libs/bluevk/include/{name}"
        return name, _download(url, destination, digest, f"Filament {version} {name}")

    with ThreadPoolExecutor(max_workers=8) as pool:
        return dict(pool.map(download, sorted(pins.items())))


def _download_android_platform_headers(
    manifest: dict[str, Any], downloads: Path
) -> dict[str, Path]:
    version = manifest["version"]
    pins = manifest["androidPlatformHeaders"]

    def download(item: tuple[str, str]) -> tuple[str, Path]:
        name, digest = item
        destination = downloads / "android" / "utils" / "android" / name
        url = f"{FILAMENT_SOURCE_ROOT}/{version}/libs/utils/include/utils/android/{name}"
        return name, _download(url, destination, digest, f"Filament {version} utils/android/{name}")

    with ThreadPoolExecutor(max_workers=8) as pool:
        return dict(pool.map(download, sorted(pins.items())))


def _compile_builtin_materials(dart: str, env: dict[str, str]) -> None:
    command = [dart, "run", "tool/bootstrap_materials_181.dart"]
    result = subprocess.run(command, cwd=PACKAGE, env=env, capture_output=True, text=True)
    if result.returncode != 0:
        detail = (result.stderr or result.stdout).strip()
        raise BootstrapError(
            f"Could not compile the 13 native materials for Metal, Vulkan, and OpenGL (exit {result.returncode}).\n"
            f"{detail[-3000:]}"
        )
    print(result.stdout.strip() or "Compiled and verified 13 native materials for Metal, Vulkan, and OpenGL.")


def _clean(targets: list[Target]) -> None:
    shutil.rmtree(BOOTSTRAP_ROOT, ignore_errors=True)
    shutil.rmtree(_tools_cache_dir(), ignore_errors=True)
    shutil.rmtree(PACKAGE / ".dart_tool" / "thermion_dart" / "materials", ignore_errors=True)
    for target in targets:
        for mode in ("debug", "release"):
            shutil.rmtree(_cache_path(target, "v1.81.0", mode), ignore_errors=True)


def bootstrap(target: str, dart: str | None, clean: bool, command: list[str]) -> int:
    manifest = load_manifest()
    targets = resolve_targets(target)
    if all(selected.key != "macos" for selected in targets):
        targets.append(TARGETS["macos"])
    _ensure_r2_pin_file_is_empty()

    if host_platform.system() != "Darwin" or host_platform.machine().lower() not in ("arm64", "aarch64"):
        raise BootstrapError("Filament v1.81.0 bootstrap is verified only on macOS arm64 hosts.")

    if clean:
        _clean(targets)

    downloads = BOOTSTRAP_ROOT / "downloads"
    archives: dict[str, Path] = {}
    for key in sorted({target.asset_key for target in targets} | {"macos"}):
        asset = manifest["releaseAssets"][key]
        archive = Path(asset["url"].rsplit("/", 1)[-1])
        archives[key] = _download(
            asset["url"], downloads / archive, asset["sha256"], f"Filament {manifest['version']} {key} archive"
        )

    header_info = manifest["stbImageHeader"]
    stb_header = _download(
        header_info["url"],
        downloads / "stb_image.h",
        header_info["sha256"],
        "Filament v1.81.0 third_party/stb/stb_image.h",
    )
    bluevk_headers = _download_bluevk_headers(manifest, downloads)
    android_platform_headers = (
        _download_android_platform_headers(manifest, downloads)
        if any(selected.key == "android" for selected in targets)
        else {}
    )
    release_roots = {
        key: _extract(archive, manifest["releaseAssets"][key]["sha256"], key)
        for key, archive in archives.items()
    }

    for selected in targets:
        for mode in ("debug", "release"):
            _stage_libraries(
                selected,
                mode,
                manifest,
                release_roots[selected.asset_key],
                stb_header,
                bluevk_headers,
                android_platform_headers,
            )

    _ensure_host_tools(manifest, release_roots["macos"])
    resolved_dart = dart or shutil.which("dart")
    if not resolved_dart:
        raise BootstrapError("Dart was not found. Pass --dart /path/to/dart to compile the built-in materials.")

    env = os.environ.copy()
    env["THERMION_FILAMENT_MATERIAL_TOOLS_CACHE"] = str(MATERIAL_TOOLS_CACHE_ROOT)
    _compile_builtin_materials(resolved_dart, env)

    if command:
        actual_command = command[1:] if command[0] == "--" else command
        if not actual_command:
            raise BootstrapError("A command after `--` is required when `--` is supplied.")
        print(f"Running with verified Filament bootstrap: {' '.join(actual_command)}")
        return subprocess.run(actual_command, cwd=Path.cwd(), env=env, check=False).returncode

    print(
        "Bootstrap complete. The build hook resolves matc/resgen from "
        f"{MATERIAL_TOOLS_CACHE_ROOT}; set THERMION_FILAMENT_MATERIAL_TOOLS_CACHE only to override this path."
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", default="ios-simulator", help="ios-simulator, ios-device, android, macos, or all")
    parser.add_argument("--dart", help="Dart executable used to compile and verify built-in materials")
    parser.add_argument("--clean", action="store_true", help="Delete only this bootstrap's generated caches first")
    parser.add_argument("command", nargs=argparse.REMAINDER, help="Optional build command after --")
    args = parser.parse_args()
    try:
        return bootstrap(args.target, args.dart, args.clean, args.command)
    except BootstrapError as error:
        print(f"Filament bootstrap failed: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
