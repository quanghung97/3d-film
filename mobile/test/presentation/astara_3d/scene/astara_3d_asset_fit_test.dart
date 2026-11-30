import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_asset_fit.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

void main() {
  test('uses the demo models for both Moon and Venus', () {
    expect(
      Astara3dAssetFit.planetModelPath(AstrologyPlanet.moon),
      'assets/astara_3d/moon.glb',
    );
    expect(
      Astara3dAssetFit.planetModelPath(AstrologyPlanet.venus),
      'assets/astara_3d/venus.glb',
    );
    expect(Astara3dAssetFit.sourceBounds, contains('moon.glb'));
    expect(Astara3dAssetFit.sourceBounds, contains('venus.glb'));
  });

  for (final expected in Astara3dAssetFit.sourceBounds.entries) {
    test(
      '${expected.key} source bounds include nested node transforms',
      () async {
        final source = await _readGltfBounds(
          'assets/astara_3d/${expected.key}',
        );
        final expectedBounds = expected.value;

        expect(source.minX, closeTo(expectedBounds.minX, 0.02));
        expect(source.minY, closeTo(expectedBounds.minY, 0.02));
        expect(source.minZ, closeTo(expectedBounds.minZ, 0.02));
        expect(source.maxX, closeTo(expectedBounds.maxX, 0.02));
        expect(source.maxY, closeTo(expectedBounds.maxY, 0.02));
        expect(source.maxZ, closeTo(expectedBounds.maxZ, 0.02));

        const radius = 0.19;
        final position = Vector3(4, -2, 0.5);
        final transform = Astara3dAssetFit.transformForGltf(
          filename: expected.key,
          position: position,
          radius: radius,
        );
        final fitted = _transformBounds(source, transform);
        final diameter = math.max(
          fitted.maxX - fitted.minX,
          math.max(fitted.maxY - fitted.minY, fitted.maxZ - fitted.minZ),
        );
        final center = Vector3(
          (fitted.minX + fitted.maxX) / 2,
          (fitted.minY + fitted.maxY) / 2,
          (fitted.minZ + fitted.maxZ) / 2,
        );

        expect(diameter, closeTo(radius * 2, 0.00001));
        expect(center.x, closeTo(position.x, 0.00001));
        expect(center.y, closeTo(position.y, 0.00001));
        expect(center.z, closeTo(position.z, 0.00001));
      },
    );
  }
}

Future<Astara3dGltfBounds> _readGltfBounds(String path) async {
  final bytes = await File(path).readAsBytes();
  final data = ByteData.sublistView(bytes);
  var offset = 12;
  Map<String, dynamic>? document;
  while (offset < bytes.length) {
    final chunkLength = data.getUint32(offset, Endian.little);
    final chunkType = data.getUint32(offset + 4, Endian.little);
    final start = offset + 8;
    if (chunkType == 0x4e4f534a) {
      document =
          jsonDecode(utf8.decode(bytes.sublist(start, start + chunkLength)))
              as Map<String, dynamic>;
      break;
    }
    offset = start + chunkLength;
  }
  if (document == null) throw FormatException('GLB has no JSON chunk: $path');

  final nodes = (document['nodes'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final meshes = (document['meshes'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final accessors = (document['accessors'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final scenes = (document['scenes'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final sceneIndex = document['scene'] as int? ?? 0;
  final roots = (scenes[sceneIndex]['nodes'] as List<dynamic>).cast<int>();
  final minimum = Vector3.all(double.infinity);
  final maximum = Vector3.all(double.negativeInfinity);

  void include(Vector3 point) {
    minimum.x = math.min(minimum.x, point.x);
    minimum.y = math.min(minimum.y, point.y);
    minimum.z = math.min(minimum.z, point.z);
    maximum.x = math.max(maximum.x, point.x);
    maximum.y = math.max(maximum.y, point.y);
    maximum.z = math.max(maximum.z, point.z);
  }

  void visit(int index, Matrix4 parentTransform) {
    final node = nodes[index];
    final worldTransform = parentTransform.clone()
      ..multiply(_nodeTransform(node));
    final meshIndex = node['mesh'] as int?;
    if (meshIndex != null) {
      final primitives = meshes[meshIndex]['primitives'] as List<dynamic>;
      for (final primitive in primitives.cast<Map<String, dynamic>>()) {
        final attributes = primitive['attributes'] as Map<String, dynamic>;
        final accessor = accessors[attributes['POSITION'] as int];
        final min = (accessor['min'] as List<dynamic>).cast<num>();
        final max = (accessor['max'] as List<dynamic>).cast<num>();
        for (final x in [min[0], max[0]]) {
          for (final y in [min[1], max[1]]) {
            for (final z in [min[2], max[2]]) {
              include(
                worldTransform.transform3(
                  Vector3(x.toDouble(), y.toDouble(), z.toDouble()),
                ),
              );
            }
          }
        }
      }
    }
    final children = (node['children'] as List<dynamic>?)?.cast<int>() ?? [];
    for (final child in children) {
      visit(child, worldTransform);
    }
  }

  for (final root in roots) {
    visit(root, Matrix4.identity());
  }
  return (
    minX: minimum.x,
    minY: minimum.y,
    minZ: minimum.z,
    maxX: maximum.x,
    maxY: maximum.y,
    maxZ: maximum.z,
  );
}

Matrix4 _nodeTransform(Map<String, dynamic> node) {
  final matrix = node['matrix'] as List<dynamic>?;
  if (matrix != null) {
    return Matrix4.fromList(
      matrix.cast<num>().map((value) => value.toDouble()).toList(),
    );
  }
  final translation =
      (node['translation'] as List<dynamic>?)?.cast<num>() ?? [0, 0, 0];
  final rotation =
      (node['rotation'] as List<dynamic>?)?.cast<num>() ?? [0, 0, 0, 1];
  final scale = (node['scale'] as List<dynamic>?)?.cast<num>() ?? [1, 1, 1];
  return Matrix4.compose(
    Vector3(
      translation[0].toDouble(),
      translation[1].toDouble(),
      translation[2].toDouble(),
    ),
    Quaternion(
      rotation[0].toDouble(),
      rotation[1].toDouble(),
      rotation[2].toDouble(),
      rotation[3].toDouble(),
    ),
    Vector3(scale[0].toDouble(), scale[1].toDouble(), scale[2].toDouble()),
  );
}

Astara3dGltfBounds _transformBounds(
  Astara3dGltfBounds bounds,
  Matrix4 transform,
) {
  final minimum = Vector3.all(double.infinity);
  final maximum = Vector3.all(double.negativeInfinity);
  for (final x in [bounds.minX, bounds.maxX]) {
    for (final y in [bounds.minY, bounds.maxY]) {
      for (final z in [bounds.minZ, bounds.maxZ]) {
        final point = transform.transform3(Vector3(x, y, z));
        minimum.x = math.min(minimum.x, point.x);
        minimum.y = math.min(minimum.y, point.y);
        minimum.z = math.min(minimum.z, point.z);
        maximum.x = math.max(maximum.x, point.x);
        maximum.y = math.max(maximum.y, point.y);
        maximum.z = math.max(maximum.z, point.z);
      }
    }
  }
  return (
    minX: minimum.x,
    minY: minimum.y,
    minZ: minimum.z,
    maxX: maximum.x,
    maxY: maximum.y,
    maxZ: maximum.z,
  );
}
