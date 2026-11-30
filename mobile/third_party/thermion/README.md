# Astara Thermion vendor fork

This directory vendors the Dart/Flutter packages from
[Thermion](https://github.com/nmfisher/thermion) at upstream commit
`f72eac010f037ddd767d566f6cdf36ba14457fcd` (Thermion 0.8.0).

The files retain the upstream Apache-2.0 license in `LICENSE`. Keep upstream
copyright and license notices when modifying or redistributing this source.
Astara pins Google Filament 1.81.0. The upstream Google release archives and
their SHA-256 pins are recorded in `filament.release.json`; use the local
bootstrap to stage and verify the iOS Simulator/device, Android, and macOS
artifacts, and compile the built-in materials with the matching `matc`.
Run this from the fork root on macOS arm64:

```sh
python3 scripts/bootstrap_filament_181.py --target all --dart /path/to/dart
```

The bootstrap requires macOS arm64, uses no R2 fallback, and stores generated
artifacts under `.dart_tool`, including its host material tools at
`.dart_tool/thermion_dart/filament-tools`. Linux, Windows, and web
artifacts are not staged for this pin and fail closed. Use the task-specific
`THERMION_FILAMENT_MATERIAL_TOOLS_CACHE` override only when an external tool
cache is required. Keep `filament.version` and the generated
`thermion_dart/lib/filament_version.dart` in sync when changing the pin.

`thermion_dart` and `thermion_flutter` are referenced by local path in the
Astara mobile `pubspec.yaml`. `scripts/` contains the upstream build helpers.
