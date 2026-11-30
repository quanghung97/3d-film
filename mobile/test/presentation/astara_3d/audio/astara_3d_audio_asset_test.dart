import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/presentation/astara_3d/audio/astara_3d_audio_controller.dart';

void main() {
  testWidgets('opening chime is a short bundled PCM audio asset', (
    tester,
  ) async {
    final data = await rootBundle.load(Astara3dAudioController.openingCueAsset);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final header = ByteData.sublistView(bytes);

    expect(ascii.decode(bytes.sublist(0, 4)), 'RIFF');
    expect(ascii.decode(bytes.sublist(8, 12)), 'WAVE');
    expect(header.getUint16(22, Endian.little), 1);
    expect(header.getUint32(24, Endian.little), 24000);
    expect(header.getUint16(34, Endian.little), 16);

    final seconds =
        header.getUint32(40, Endian.little) /
        (24000 * header.getUint16(22, Endian.little) * 2);
    expect(seconds, greaterThan(0.3));
    expect(seconds, lessThan(1.5));
    expect(bytes.length, lessThan(64 * 1024));
  });
}
