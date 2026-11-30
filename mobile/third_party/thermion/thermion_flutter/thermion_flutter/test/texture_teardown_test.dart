import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_flutter/src/widgets/src/texture_teardown.dart';

void main() {
  test(
    'stops rendering before destroying the texture on every teardown',
    () async {
      final events = <String>[];

      for (var cycle = 0; cycle < 10; cycle++) {
        await stopRenderingBeforeTextureTeardown(
          stopRendering: () async {
            events.add('stop:$cycle');
            await Future<void>.delayed(Duration.zero);
          },
          destroyTexture: () async {
            events.add('destroy:$cycle');
          },
        );
      }

      expect(events, [
        for (var cycle = 0; cycle < 10; cycle++) ...[
          'stop:$cycle',
          'destroy:$cycle',
        ],
      ]);
    },
  );

  test('does not destroy a texture when stopping rendering fails', () async {
    var destroyed = false;

    await expectLater(
      stopRenderingBeforeTextureTeardown(
        stopRendering: () async => throw StateError('stop failed'),
        destroyTexture: () async {
          destroyed = true;
        },
      ),
      throwsStateError,
    );

    expect(destroyed, isFalse);
  });
}
