import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;
import 'package:thermion_dart/filament_version.dart';
import 'package:thermion_dart/src/filament/src/interface/built_in_material.dart';
import 'package:thermion_dart/src/hooks/built_in_materials.dart';
import 'package:thermion_dart/src/hooks/material_tools.dart';

const nativeBackends = ['metal', 'vulkan', 'opengl'];

Future<void> main() async {
  final root = Directory.current;
  if (filamentVersion != 'v1.81.0') {
    throw StateError('This bootstrap only supports Filament v1.81.0, found $filamentVersion.');
  }

  final releaseManifest = jsonDecode(File(path.join(root.parent.path, 'filament.release.json')).readAsStringSync())
      as Map<String, dynamic>;
  final expectedMatcSha = (releaseManifest['hostTools'] as Map<String, dynamic>)['matcSha256'] as String;
  final cacheRoot = resolveMaterialToolsCacheRoot(appRoot: root, filamentVersion: filamentVersion);
  final hostArch = await detectHostArchitecture();
  if (hostArch == null) throw StateError('Could not determine the host architecture.');
  final toolSpec = resolveMaterialToolsSpec(
    version: filamentVersion,
    hostOS: Platform.operatingSystem,
    hostArch: hostArch,
    requiredBackends: nativeBackends,
  );
  final toolDir = path.join(cacheRoot, toolSpec.cacheDirName, 'bin');
  final matc = File(path.join(toolDir, 'matc'));
  final resgen = File(path.join(toolDir, 'resgen'));
  if (!matc.existsSync() || !resgen.existsSync()) {
    throw StateError('Verified v1.81.0 matc/resgen were not staged at $toolDir.');
  }
  final actualMatcSha = await sha256.bind(matc.openRead()).first;
  if (actualMatcSha.toString() != expectedMatcSha) {
    throw StateError('matc SHA-256 mismatch: expected $expectedMatcSha, got $actualMatcSha.');
  }

  final materials = BuiltInMaterial.values.where((material) => material != BuiltInMaterial.unlitFallback).toList();
  if (materials.length != 13) {
    throw StateError('Expected 13 native built-in materials, found ${materials.length}.');
  }

  final outputs = await compileBuiltInMaterials(
    root: root,
    materials: materials,
    backends: nativeBackends,
    resgen: true,
    onLog: stdout.writeln,
  );
  for (final material in materials) {
    final output = outputs[material];
    if (output == null) throw StateError('No output directory for ${material.key}.');
    final expectedFiles = [
      '${material.key}.filamat',
      '${material.resgenPrefix}.c',
      '${material.resgenPrefix}.h',
      '.thermion-materials.json',
    ];
    for (final name in expectedFiles) {
      if (!File(path.join(output.path, name)).existsSync()) {
        throw StateError('Missing $name for ${material.key} in ${output.path}.');
      }
    }
    final generatedManifest = jsonDecode(
      File(path.join(output.path, '.thermion-materials.json')).readAsStringSync(),
    ) as Map<String, dynamic>;
    if (generatedManifest['matcSha256'] != expectedMatcSha ||
        jsonEncode(generatedManifest['backends']) != jsonEncode(nativeBackends)) {
      throw StateError(
        'Generated material manifest for ${material.key} does not match v1.81.0 matc and native backends '
        '${nativeBackends.join(', ')}.',
      );
    }
  }

  stdout.writeln(
    'Compiled and verified ${outputs.length} native materials for ${nativeBackends.join(', ')} '
    'with matc $expectedMatcSha.',
  );
}
