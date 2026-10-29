import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

const _captureUiEvidence = bool.fromEnvironment('CAPTURE_UI_EVIDENCE');
const _exitAfterUiEvidence = bool.fromEnvironment('EXIT_AFTER_UI_EVIDENCE');

Future<void> loadUiEvidenceFonts() async {
  if (!_captureUiEvidence) return;
  for (final entry in const {
    'Lora': ['assets/fonts/Lora-Variable.ttf'],
    'Cormorant Garamond': ['assets/fonts/CormorantGaramond-Variable.ttf'],
    'IBM Plex Mono': [
      'assets/fonts/IBMPlexMono-Regular.ttf',
      'assets/fonts/IBMPlexMono-Medium.ttf',
      'assets/fonts/IBMPlexMono-SemiBold.ttf',
      'assets/fonts/IBMPlexMono-Bold.ttf',
    ],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(
        File(path).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
      );
    }
    await loader.load();
  }
  // Opt in to a local font for evidence only; do not redistribute host fonts.
  const fallback = String.fromEnvironment('UI_EVIDENCE_FALLBACK_FONT');
  if (fallback.isNotEmpty) {
    final loader = FontLoader('UiEvidenceFallback')
      ..addFont(
        File(fallback).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
      );
    await loader.load();
  }
}

Future<void> captureUiEvidence(
  WidgetTester tester,
  Key boundaryKey, {
  required String screen,
  required String state,
  required String locale,
  required String theme,
}) async {
  if (!_captureUiEvidence) return;

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  final image = boundary.toImageSync(pixelRatio: tester.view.devicePixelRatio);
  final bytes = await image.toByteData(format: ImageByteFormat.png);
  image.dispose();

  final viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
  final now = DateTime.now();
  final timestamp =
      '${now.year.toString().padLeft(4, '0')}'
      '${now.month.toString().padLeft(2, '0')}'
      '${now.day.toString().padLeft(2, '0')}-'
      '${now.hour.toString().padLeft(2, '0')}'
      '${now.minute.toString().padLeft(2, '0')}'
      '${now.second.toString().padLeft(2, '0')}';
  final filename =
      '$screen--$state--${viewport.width.round()}x${viewport.height.round()}'
      '--$locale--$theme--$timestamp.png';
  const feature = String.fromEnvironment(
    'UI_EVIDENCE_FEATURE',
    defaultValue: 'time-formatting-and-markdown',
  );
  final file = File('../.ui-workspace/$feature/app_screenshots/$filename')
    ..parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
  if (_exitAfterUiEvidence) exit(0);
}
