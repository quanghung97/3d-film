import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';

import 'calendar_capture_app.dart';
import 'ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('calendar sky covers status bar while header stays safe', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844)
      ..padding = const FakeViewPadding(top: 59, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CalendarCaptureApp());
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
    expect(tester.getRect(find.byKey(CalendarKey.background)).top, 0);
    expect(tester.getRect(find.byKey(CalendarKey.background)).height, 844);
    expect(tester.getRect(find.byKey(CalendarKey.headerRegion)).top, 59);
    expect(tester.getRect(find.byKey(CalendarKey.backgroundShade)).top, 0);
    await tester.runAsync(() async {
      final root = tester.element(find.byKey(CalendarKey.captureBoundary));
      final images = <ImageProvider>[];
      void collect(Element element) {
        if (element.widget case Image(:final image)) images.add(image);
        element.visitChildren(collect);
      }

      collect(root);
      for (final image in images) {
        await precacheImage(image, root);
      }
    });
    await tester.pump();
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        CalendarKey.captureBoundary,
        screen: 'calendar',
        state: 'full-bleed-safe-content',
        locale: 'en',
        theme: 'western',
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
