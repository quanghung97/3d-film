import 'package:astara/presentation/astara_3d/scene/astara_3d_node_glow_geometry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  test(
    'planet glow sits behind the surface and scales with selected bodies',
    () {
      final camera = Matrix4.identity()..setTranslation(Vector3(0, 0, 10));
      for (final scale in [1.0, 2.15]) {
        final transform = Astara3dNodeGlowGeometry.planetBillboardTransform(
          cameraModelMatrix: camera,
          position: Vector3.zero(),
          radius: 0.2,
          scale: scale,
        );
        expect(
          transform.getTranslation().z,
          closeTo(-0.2 * 0.08 * scale, 1e-8),
        );
        expect(transform.entry(0, 0), closeTo(scale, 1e-8));
        expect(transform.entry(1, 1), closeTo(scale, 1e-8));
      }
    },
  );

  test('dark lunar nodes can keep a soft luminous core in front', () {
    final camera = Matrix4.identity()..setTranslation(Vector3(0, 0, 10));
    final transform = Astara3dNodeGlowGeometry.planetBillboardTransform(
      cameraModelMatrix: camera,
      position: Vector3.zero(),
      radius: 0.2,
      scale: 2,
      luminousCore: true,
    );
    expect(transform.getTranslation().z, closeTo(0.2 * 1.04 * 2, 1e-8));
  });
}
