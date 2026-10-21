// Renders the real Calendar tab to PNG evidence (see calendar_capture_app.dart).
//
//   flutter test test/visual/calendar_redesign_render_test.dart \
//     --dart-define=CAPTURE_UI_EVIDENCE=true \
//     --dart-define=UI_EVIDENCE_FEATURE=calendar-redesign
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';

import 'calendar_capture_app.dart';
import 'life_cycles_capture_app.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  void render(String state, String locale, {double scale = 1.0}) {
    final label = scale == 1.0 ? state : '$state-text${scale}x';
    testWidgets('calendar $label $locale', (tester) async {
      final view = tester.view;
      view.devicePixelRatio = 2;
      view.physicalSize = const Size(390 * 2, 1172 * 2);
      view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
      view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
      addTearDown(() {
        view.resetPhysicalSize();
        view.resetDevicePixelRatio();
        view.resetViewPadding();
        view.resetPadding();
      });

      await tester.pumpWidget(
        CalendarCaptureApp(state: state, locale: locale, textScale: scale),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }
      await tester.runAsync(() async {
        final images = <ImageProvider>[];
        final root = tester.element(find.byKey(CalendarKey.captureBoundary));
        void walk(Element element) {
          final widget = element.widget;
          if (widget is Image) images.add(widget.image);
          element.visitChildren(walk);
        }

        walk(root);
        for (final image in images) {
          await precacheImage(image, root).timeout(const Duration(seconds: 5));
        }
      });
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 32));
      }

      expect(find.byKey(CalendarKey.month), findsOneWidget);
      expect(
        find.byKey(CalendarKey.day(DateTime(2026, 10, 24))),
        findsOneWidget,
      );
      if (state == 'all') {
        expect(find.byKey(CalendarKey.timeWindow('w3')), findsOneWidget);
      }
      if (state == 'error') {
        expect(find.byKey(CalendarKey.muhurtaMessage), findsOneWidget);
      }
      if (state == 'legacy') {
        for (final day in [1, 4, 8]) {
          expect(
            find.byKey(CalendarKey.statusMarker(DateTime(2026, 10, day))),
            findsOneWidget,
          );
        }
      }
      if (state == 'loading') {
        expect(find.byKey(CalendarKey.monthLoading), findsOneWidget);
        expect(find.byKey(CalendarKey.statusLegend), findsOneWidget);
      }

      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          CalendarKey.captureBoundary,
          screen: 'calendar-personalized',
          state: label,
          locale: locale,
          theme: 'western',
        ),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }

  testWidgets('shared Priest action remains rendered in Cycles', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const RepaintBoundary(
        key: CalendarKey.captureBoundary,
        child: LifeCyclesCaptureApp(),
      ),
    );
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
    final action = find.byKey(ChartKey.cycleAskPriest);
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    expect(action, findsOneWidget);
    expect(find.byKey(ChartKey.cyclePriestArt), findsOneWidget);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        CalendarKey.captureBoundary,
        screen: 'cycles-priest',
        state: 'shared-control',
        locale: 'vi',
        theme: 'vedic',
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  render('five-tiers', 'en');
  render('legacy', 'en');
  render('loading', 'en');
  render('all', 'en');
  render('all', 'vi');
  render('partial', 'vi');
  render('none', 'vi');
  render('error', 'vi');
  render('all', 'vi', scale: 1.3);
}
