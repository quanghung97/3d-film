import importlib.util
import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


SCRIPT = Path(__file__).with_name("bootstrap_filament_181.py")
SPEC = importlib.util.spec_from_file_location("bootstrap_filament_181", SCRIPT)
bootstrap = importlib.util.module_from_spec(SPEC)
assert SPEC.loader is not None
sys.modules[SPEC.name] = bootstrap
SPEC.loader.exec_module(bootstrap)


class BootstrapFilament181Test(unittest.TestCase):
    def test_manifest_pins_official_archives_and_header(self):
        manifest = bootstrap.load_manifest()

        self.assertEqual(manifest["version"], "v1.81.0")
        self.assertEqual(
            manifest["releaseAssets"]["ios"]["sha256"],
            "faf99a72eb07b68f095d166f39722f7ebcd3ec5d1748e072f4ea5da9900a8f11",
        )
        self.assertEqual(
            manifest["releaseAssets"]["macos"]["sha256"],
            "dd4dd2db2a27b188e22aac7feb39e1dd06091c5131a42cc581cf8e6d8755cc1c",
        )
        self.assertEqual(
            manifest["releaseAssets"]["android"]["sha256"],
            "9d3f29c62640b2642991dbce4cb7e8111191d8675815c0b094193746145fd68d",
        )
        self.assertEqual(
            manifest["stbImageHeader"]["sha256"],
            "6ce4516d5bef2d6dbee23e1b51c14be7e75f2a151299d1ec175ef4d0144fc345",
        )
        self.assertEqual(len(manifest["bluevkHeaders"]), 31)
        self.assertIn("bluevk/BlueVK.h", manifest["bluevkHeaders"])
        self.assertIn("vulkan/vulkan.h", manifest["bluevkHeaders"])
        self.assertTrue(all(len(digest) == 64 for digest in manifest["bluevkHeaders"].values()))
        self.assertEqual(
            manifest["androidPlatformHeaders"],
            {
                "PerformanceHintManager.h": "9f6cd25cff2213446357e758685d644a5c49128aaa31a7147c35776e8ef71b86",
                "Systrace.h": "bc1b44234e096e0e2642ea64c27639a1742c404d293ef986d1ffbbdd1ffcc3ef",
                "ThermalManager.h": "6c493804a40336e80a11321160d420a0b7fe373ef77792da1e2ee3f13fc518a4",
            },
        )

    def test_android_stage_copies_and_validates_platform_headers(self):
        target = bootstrap.resolve_targets("android")[0]
        with tempfile.TemporaryDirectory() as tmp:
            temp_root = Path(tmp)
            package_root = temp_root / "thermion_dart"
            release_root = temp_root / "filament"
            include = release_root / "include" / "filament"
            include.mkdir(parents=True)
            (include / "Engine.h").write_text("engine header")

            for abi in target.abis:
                abi_root = release_root / "lib" / abi
                abi_root.mkdir(parents=True)
                (abi_root / "libfilament.a").write_bytes(b"filament library")

            stb_bytes = b"stb image header"
            stb_header = temp_root / "stb_image.h"
            stb_header.write_bytes(stb_bytes)
            android_header_bytes = b"android systrace header"
            android_header = temp_root / "Systrace.h"
            android_header.write_bytes(android_header_bytes)
            manifest = {
                "version": "v1.81.0",
                "releaseAssets": {
                    "android": {
                        "url": "https://example.test/filament-v1.81.0-android.tgz",
                        "sha256": "a" * 64,
                    }
                },
                "stbImageHeader": {
                    "sha256": hashlib.sha256(stb_bytes).hexdigest(),
                },
                "bluevkHeaders": {},
                "androidPlatformHeaders": {
                    "Systrace.h": hashlib.sha256(android_header_bytes).hexdigest(),
                },
            }

            with patch.object(bootstrap, "PACKAGE", package_root):
                cache = bootstrap._stage_libraries(
                    target,
                    "release",
                    manifest,
                    release_root,
                    stb_header,
                    {},
                    {"Systrace.h": android_header},
                )
                staged_header = cache / "include" / "utils" / "android" / "Systrace.h"
                self.assertEqual(staged_header.read_bytes(), android_header_bytes)
                source = json.loads((cache / "SOURCE.json").read_text())
                self.assertEqual(
                    source["androidPlatformHeadersSha256"],
                    manifest["androidPlatformHeaders"],
                )
                self.assertTrue(bootstrap._cache_is_valid(cache, target, source))

                staged_header.unlink()
                self.assertFalse(bootstrap._cache_is_valid(cache, target, source))

    def test_resolves_only_verified_mobile_targets(self):
        simulator = bootstrap.resolve_targets("ios-simulator")
        self.assertEqual(len(simulator), 1)
        self.assertEqual(simulator[0].asset_key, "ios")
        self.assertEqual(simulator[0].cache_platform, "ios-simulator")
        self.assertEqual(simulator[0].slice_name, "ios-arm64_x86_64-simulator")

        device = bootstrap.resolve_targets("ios-device")
        self.assertEqual(device[0].cache_platform, "ios")
        self.assertEqual(device[0].slice_name, "ios-arm64")

        android = bootstrap.resolve_targets("android")
        self.assertEqual(android[0].abis, ("arm64-v8a", "armeabi-v7a", "x86", "x86_64"))

        macos = bootstrap.resolve_targets("macos")
        self.assertEqual(macos[0].asset_key, "macos")
        self.assertEqual(macos[0].slice_name, "arm64")

    def test_rejects_unknown_targets_with_supported_values(self):
        with self.assertRaisesRegex(bootstrap.BootstrapError, "Supported targets"):
            bootstrap.resolve_targets("windows")

    def test_verifies_full_sha256_and_rejects_mismatch(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "asset.bin"
            path.write_bytes(b"pinned Filament archive")
            digest = bootstrap.sha256_file(path)

            bootstrap.verify_sha256(path, digest, "fixture")
            with self.assertRaisesRegex(bootstrap.BootstrapError, "SHA-256 mismatch"):
                bootstrap.verify_sha256(path, "0" * 64, "fixture")


if __name__ == "__main__":
    unittest.main()
