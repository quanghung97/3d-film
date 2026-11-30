import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:thermion_dart/src/hooks/built_in_materials.dart';
import 'package:thermion_dart/src/filament/src/interface/built_in_material.dart';

void main() {
  test('Filament 1.81.0 official tools compile all native built-in materials', () async {
    final materials = BuiltInMaterial.values.where((material) => material != BuiltInMaterial.unlitFallback).toList();
    final compiled = await compileBuiltInMaterials(
      root: Directory.current,
      materials: materials,
      backends: ['metal', 'vulkan', 'opengl'],
      resgen: true,
      onLog: (_) {},
      download: (url, destination) async => throw StateError('Unexpected tool download: $url'),
    );

    expect(compiled.length, materials.length);
    for (final material in materials) {
      final prefix = material.resgenPrefix;
      final output = compiled[material]!;
      for (final name in ['${material.key}.filamat', '$prefix.c', '$prefix.h']) {
        final artifact = File('${output.path}/$name');
        expect(artifact.existsSync(), isTrue, reason: '$name should be generated for ${material.key}');
        expect(artifact.lengthSync(), greaterThan(0), reason: '$name should contain compiled material data');
      }
      final manifest = jsonDecode(File('${output.path}/.thermion-materials.json').readAsStringSync())
          as Map<String, dynamic>;
      expect(manifest['backends'], ['metal', 'vulkan', 'opengl'], reason: material.key);
    }
  });
}
