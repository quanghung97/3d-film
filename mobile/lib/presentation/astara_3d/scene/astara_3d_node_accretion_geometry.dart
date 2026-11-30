import 'dart:math' as math;

import 'package:thermion_dart/thermion_dart.dart';

/// Compact torus meshes used by the shadow-planet accretion rings.
abstract final class Astara3dNodeAccretionGeometry {
  static Geometry createTorus({
    required double majorRadius,
    required double tubeRadius,
  }) {
    const majorSegments = 96;
    const tubeSegments = 8;
    final vertices = Float32List((majorSegments + 1) * (tubeSegments + 1) * 3);
    final normals = Float32List(vertices.length);
    final indices = <int>[];

    for (var major = 0; major <= majorSegments; major++) {
      final theta = major / majorSegments * math.pi * 2;
      final cosTheta = math.cos(theta);
      final sinTheta = math.sin(theta);
      for (var tube = 0; tube <= tubeSegments; tube++) {
        final phi = tube / tubeSegments * math.pi * 2;
        final cosPhi = math.cos(phi);
        final sinPhi = math.sin(phi);
        final index = major * (tubeSegments + 1) + tube;
        final offset = index * 3;
        final radial = majorRadius + tubeRadius * cosPhi;
        vertices[offset] = radial * cosTheta;
        vertices[offset + 1] = radial * sinTheta;
        vertices[offset + 2] = tubeRadius * sinPhi;
        normals[offset] = cosPhi * cosTheta;
        normals[offset + 1] = cosPhi * sinTheta;
        normals[offset + 2] = sinPhi;
      }
    }

    for (var major = 0; major < majorSegments; major++) {
      for (var tube = 0; tube < tubeSegments; tube++) {
        final first = major * (tubeSegments + 1) + tube;
        final second = first + tubeSegments + 1;
        indices
          ..add(first)
          ..add(second)
          ..add(first + 1)
          ..add(second)
          ..add(second + 1)
          ..add(first + 1);
      }
    }

    return Geometry(vertices, indices, normals: normals);
  }
}
