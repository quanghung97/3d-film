import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/rectification/keys/rectification_key.dart';

import '../test/visual/life_map_birth_time_gate_capture_app.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'unknown birth-time topics keep the rectification link and open the real intro without generation or paywall',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final fixture = LifeMapBirthTimeGateFixture();
        addTearDown(fixture.dispose);
        await tester.pumpWidget(
          LifeMapBirthTimeGateCaptureApp(fixture: fixture),
        );
        await _pumpUntil(
          tester,
          find.byKey(ChartKey.birthTimeRectificationAction),
        );

        expect(
          tester
              .getSemantics(find.byKey(ChartKey.birthTimeRectificationAction))
              .label,
          'Dò giờ sinh',
        );
        _expectNoRequests(fixture);
        await _capture(binding, tester, 'unknown-time-summary');

        for (final domain in InterpretationDomain.lifeMapTabs([
          InterpretationDomain.career,
        ])) {
          final tab = find.byKey(ChartKey.lifeAspectTab(domain.name));
          expect(tab, findsOneWidget);
          await tester.ensureVisible(tab);
          await tester.tap(tab);
          await tester.pump();
          await _pumpUntil(
            tester,
            find.byKey(ChartKey.birthTimeRectificationAction),
          );
          expect(fixture.selectedDomain.value, domain);
          expect(
            fixture.router.state.uri.path,
            LifeMapBirthTimeGateFixture.chartLocation,
          );
          expect(
            tester
                .getSemantics(find.byKey(ChartKey.birthTimeRectificationAction))
                .label,
            'Dò giờ sinh',
          );
          _expectNoRequests(fixture);
        }

        final careerTab = find.byKey(ChartKey.lifeAspectTab('career'));
        await tester.ensureVisible(careerTab);
        await tester.tap(careerTab);
        await tester.pump();
        final action = find.byKey(ChartKey.birthTimeRectificationAction);
        await tester.ensureVisible(action);
        await _capture(binding, tester, 'unknown-time-career');
        await tester.tap(action);
        await _pumpUntil(tester, find.byKey(RectificationKey.introScreen));

        expect(fixture.router.state.uri.path, Routes.rectification);
        expect(find.byKey(RectificationKey.introStartButton), findsOneWidget);
        expect(fixture.router.canPop(), isTrue);
        _expectNoRequests(fixture);
        await _capture(binding, tester, 'rectification-intro-from-chart');

        await tester.tap(find.byKey(AppBarWrapperKey.backButton));
        await _pumpUntil(
          tester,
          find.byKey(ChartKey.birthTimeRectificationAction),
        );
        expect(
          fixture.router.state.uri.path,
          LifeMapBirthTimeGateFixture.chartLocation,
        );
        expect(fixture.selectedDomain.value, InterpretationDomain.career);
        _expectNoRequests(fixture);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      } finally {
        semantics.dispose();
      }
    },
  );
}

void _expectNoRequests(LifeMapBirthTimeGateFixture fixture) {
  expect(fixture.interpretations.getCalls, 0);
  expect(fixture.interpretations.streamCalls, 0);
  expect(fixture.chartRepository.loadCallCount, 0);
  expect(fixture.chartRepository.minorRequests, isEmpty);
  expect(fixture.paywallVisits, 0);
}

Future<void> _pumpUntil(WidgetTester tester, Finder target) async {
  for (var frame = 0; frame < 100; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (target.evaluate().length == 1) return;
  }
  expect(target, findsOneWidget);
}

Future<void> _capture(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String state,
) async {
  if (!const bool.fromEnvironment('CAPTURE_BIRTH_TIME_GATE')) return;
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
  final stamp = DateTime.now()
      .toIso8601String()
      .replaceAll(RegExp('[^0-9]'), '')
      .substring(0, 14);
  final name = 'chart--$state--iphone-18-pro--vi--western--$stamp';
  final bytes = await binding.takeScreenshot(name);
  // Device screenshots are copied from this test-owned simulator tmp folder to
  // the root .ui-workspace/life-map-birth-time-gate/app_screenshots/ by the host.
  final directory = Directory(
    '${Directory.systemTemp.path}/life-map-birth-time-gate',
  )..createSync(recursive: true);
  await File('${directory.path}/$name.png').writeAsBytes(bytes);
}
