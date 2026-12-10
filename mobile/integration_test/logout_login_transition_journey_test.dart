import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import '../test/app/router/app_router_test.dart' as router_journey;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  router_journey.registerLogoutJourney(
    capture: (tester, state) async {
      if (Platform.isAndroid && state == 'before-confirm') {
        await binding.convertFlutterSurfaceToImage();
        await tester.pump();
      }
      final date = DateTime.now().toIso8601String();
      final stamp = date
          .substring(0, 19)
          .replaceAll(RegExp('[-:]'), '')
          .replaceFirst('T', '-');
      final device = Platform.isIOS ? 'iphone-17e' : 'android-emulator';
      final name = 'logout--$state--$device--vi--western--$stamp';
      final png = await binding.takeScreenshot(name);
      if (Platform.isIOS && state == 'before-confirm') {
        final dir = await getApplicationDocumentsDirectory();
        await File('${dir.path}/$name.png').writeAsBytes(png, flush: true);
      }
      final codec = await ui.instantiateImageCodec(Uint8List.fromList(png));
      final frame = await codec.getNextFrame();
      final pixels = (await frame.image.toByteData())!;
      var visible = 0;
      var sampled = 0;
      for (
        var y = frame.image.height ~/ 10;
        y < frame.image.height * 9 ~/ 10;
        y += 8
      ) {
        for (
          var x = frame.image.width ~/ 10;
          x < frame.image.width * 9 ~/ 10;
          x += 8
        ) {
          final offset = (y * frame.image.width + x) * 4;
          if (pixels.getUint8(offset) > 24 ||
              pixels.getUint8(offset + 1) > 24 ||
              pixels.getUint8(offset + 2) > 24) {
            visible++;
          }
          sampled++;
        }
      }
      frame.image.dispose();
      codec.dispose();
      expect(
        visible / sampled,
        greaterThan(0.05),
        reason: '$state must not be a black whole-screen frame',
      );
    },
  );
}
