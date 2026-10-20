import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/refresh_wrapper_key.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';

import 'calendar_capture_app.dart';
import 'ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  for (final (width, locale, scale) in [
    (390.0, 'en', 1.0),
    (320.0, 'vi', 1.3),
  ]) {
    testWidgets('Calendar refresh renders at $width $locale', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CalendarCaptureApp(state: 'refresh', locale: locale, textScale: scale),
      );
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      await tester.runAsync(() async {
        final root = tester.element(find.byKey(CalendarKey.captureBoundary));
        final images = <ImageProvider>[];
        void walk(Element element) {
          if (element.widget case Image(:final image)) images.add(image);
          element.visitChildren(walk);
        }

        walk(root);
        for (final image in images) {
          await precacheImage(image, root).timeout(const Duration(seconds: 5));
        }
      });
      await tester.pump();
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          CalendarKey.captureBoundary,
          screen: 'calendar-personalized',
          state: 'after-idle-text${scale}x',
          locale: locale,
          theme: 'western',
        ),
      );

      await tester.drag(find.byKey(CalendarKey.month), const Offset(0, 350));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byKey(RefreshWrapperKey.indicator), findsOneWidget);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          CalendarKey.captureBoundary,
          screen: 'calendar-personalized',
          state: 'after-refreshing-text${scale}x',
          locale: locale,
          theme: 'western',
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }
}
