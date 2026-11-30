import 'dart:math' as math;

import 'package:thermion_flutter/thermion_flutter.dart';

/// Builds the inward-facing native Filament sky used behind the chart.
abstract final class Astara3dSkyDome {
  /// World-space radius enclosing the existing Filament camera and chart.
  /// This is scene geometry, so it intentionally does not use ScreenUtil.
  static const radius = 90.0;

  static const _latitudeBands = 48;
  static const _longitudeBands = 96;
  static const _earthObliquity = 23.4392911 * math.pi / 180;

  /// Creates a textured sky asset and its caller-owned material.
  ///
  /// [texture] and [sampler] are loaded and disposed by the scene graph. The
  /// returned asset is owned by [viewer]; the caller must add [material] to
  /// its scene-graph material cleanup list.
  static Future<({ThermionAsset asset, MaterialInstance material})> create(
    ThermionViewer viewer, {
    required Texture texture,
    required TextureSampler sampler,
  }) async {
    final material = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      hasBaseColorTexture: true,
    );
    try {
      // Retain the Milky Way's detail without washing out the translucent dial.
      await material.setParameterFloat4('baseColorFactor', 0.5, 0.5, 0.5, 1);
      await material.setParameterInt('baseColorIndex', 0);
      await material.setParameterTexture('baseColorMap', texture, sampler);

      final asset = await viewer.createGeometry(
        _createGeometry(),
        materialInstances: [material],
      );
      await asset.setCastShadows(false);
      await asset.setReceiveShadows(false);
      return (asset: asset, material: material);
    } catch (_) {
      await material.destroy();
      rethrow;
    }
  }

  static Geometry _createGeometry() {
    const rowLength = _longitudeBands + 1;
    const vertexCount = (_latitudeBands + 1) * rowLength;
    final vertices = Float32List(vertexCount * 3);
    final normals = Float32List(vertexCount * 3);
    final uvs = Float32List(vertexCount * 2);
    final indices = <int>[];

    for (var latitude = 0; latitude <= _latitudeBands; latitude++) {
      final declination = math.pi / 2 - latitude * math.pi / _latitudeBands;
      final cosDeclination = math.cos(declination);
      final textureV = latitude / _latitudeBands;

      for (var longitude = 0; longitude <= _longitudeBands; longitude++) {
        // Keep the duplicated UV seam on right ascension ±180°, where the
        // source panorama also wraps, instead of stretching across its width.
        final rightAscension =
            math.pi - longitude * 2 * math.pi / _longitudeBands;
        final eqX = cosDeclination * math.cos(rightAscension);
        final eqY = cosDeclination * math.sin(rightAscension);
        final eqZ = math.sin(declination);

        // Match ban-giao's spaceSkyMatrix: equatorial (RA/Dec) coordinates to
        // the chart's ecliptic world (XZ plane, +Y north).
        final eclipticY =
            -eqY * math.sin(_earthObliquity) + eqZ * math.cos(_earthObliquity);
        final eclipticZ =
            -eqY * math.cos(_earthObliquity) - eqZ * math.sin(_earthObliquity);
        final vertex = latitude * rowLength + longitude;
        final vertexOffset = vertex * 3;
        // Yaw the source sky +90° so its ecliptic +X origin points to the
        // mobile chart's -Z origin. Astara longitude grows toward +X while
        // ban-giao grows toward -Z, so mirror the yawed X axis to keep the
        // positive-longitude direction aligned as well.
        final worldX = -eclipticZ;
        final worldY = eclipticY;
        final worldZ = -eqX;
        final x = worldX * radius;
        final y = worldY * radius;
        final z = worldZ * radius;

        vertices[vertexOffset] = x;
        vertices[vertexOffset + 1] = y;
        vertices[vertexOffset + 2] = z;
        normals[vertexOffset] = -worldX;
        normals[vertexOffset + 1] = -worldY;
        normals[vertexOffset + 2] = -worldZ;

        final uvOffset = vertex * 2;
        // Flutter's decoded image rows are top-first, so the native texture's
        // v=0 row is the panorama's north edge. U follows ban-giao's exact
        // RA convention: 0h at center, increasing right ascension to the left.
        uvs[uvOffset] = 0.5 - rightAscension / (2 * math.pi);
        uvs[uvOffset + 1] = textureV;
      }
    }

    for (var latitude = 0; latitude < _latitudeBands; latitude++) {
      for (var longitude = 0; longitude < _longitudeBands; longitude++) {
        final first = latitude * rowLength + longitude;
        final second = first + rowLength;

        // The longitude-axis reflection reverses winding, so the source order
        // now points the visible sphere faces inward.
        if (latitude > 0) {
          indices.addAll([first, first + 1, second]);
        }
        if (latitude < _latitudeBands - 1) {
          indices.addAll([second, first + 1, second + 1]);
        }
      }
    }

    return Geometry(
      vertices,
      Uint16List.fromList(indices),
      normals: normals,
      uvs: uvs,
      indexType: IndexType.USHORT,
    );
  }
}
