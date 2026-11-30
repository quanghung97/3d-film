import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect, Tristate;

import 'package:astara/app/app.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/astrology/apis/life_map_chart_api.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/data/auth/models/responses/auth_user_response.dart';
import 'package:astara/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:astara/data/core/api_response_extensions.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/l10n/app_localizations_vi.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_layers.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_snapshots.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_scene.dart'
    show Astara3dZodiacGlyphAssetSource;
import 'package:astara/presentation/app_language/keys/app_language_key.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _sessionBootstrapUrl = String.fromEnvironment(
  'ASTARA_3D_SESSION_BOOTSTRAP_URL',
);
const _captureSignalUrl = String.fromEnvironment(
  'ASTARA_3D_CAPTURE_SIGNAL_URL',
);
const _testMode = String.fromEnvironment(
  'ASTARA_3D_TEST_MODE',
  defaultValue: 'western',
);
const _captureAllSigns = bool.fromEnvironment('ASTARA_3D_CAPTURE_ALL_SIGNS');
const _fullyLiveFrames = bool.fromEnvironment('ASTARA_3D_FULLY_LIVE');

const _westernSignIds = [
  'aries',
  'taurus',
  'gemini',
  'cancer',
  'leo',
  'virgo',
  'libra',
  'scorpio',
  'sagittarius',
  'capricorn',
  'aquarius',
  'pisces',
];

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (_fullyLiveFrames) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  }

  testWidgets(
    'moves through the four live celestial views and returns to Home',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var semanticsDisposed = false;
      void disposeSemantics() {
        if (semanticsDisposed) return;
        semantics.dispose();
        semanticsDisposed = true;
      }

      addTearDown(disposeSemantics);
      expect(_sessionBootstrapUrl, isNotEmpty);
      expect(_captureSignalUrl, isNotEmpty);
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await configureDependencies();

      final fixture = await _loadFixtureSession();
      final expectedMode = AstrologyMode.fromWireValue(_testMode);
      final expectedFixtureUserId = switch (expectedMode) {
        AstrologyMode.western => '3d000000-0000-4000-8000-000000000001',
        AstrologyMode.vedic => '3d000000-0000-4000-8000-000000000002',
      };
      final user = AuthUserResponse.fromJson(
        Map<String, dynamic>.from(fixture['user'] as Map),
      ).toEntity().copyWith(language: 'vi');
      expect(user.id, expectedFixtureUserId);
      expect(user.email, endsWith('.invalid'));
      expect(user.mode, expectedMode);

      await sl<LocalAuthSessionStore>().save(
        accessToken: fixture['access_token'] as String,
        refreshToken: fixture['refresh_token'] as String,
        user: user,
      );
      addTearDown(() => sl<LocalAuthSessionStore>().clear());
      await sl<SecureStore>().write(AppLanguageBloc.cacheKey, 'vi');

      await tester.pumpWidget(const AstaraApp());
      final languageApp = find.byKey(AppLanguageKey.materialApp);
      await _pumpUntil(tester, languageApp);
      expect(
        tester.widget<MaterialApp>(languageApp).locale,
        const Locale('vi'),
      );
      await _pumpUntil(
        tester,
        find.byKey(HomeKey.screen),
        onTimeout: () => _notifyHostToCapture('scene-ready'),
      );

      final chartResponse = await sl<LifeMapChartApi>().getStoredChart();
      final sourceChart = chartResponse.requireData().toEntity();
      expect(sourceChart, isNotNull);
      expect(sourceChart!.mode, expectedMode);
      final timeline = Astara3dTimeline.create(
        chart: Astara3dChart.fromResult(sourceChart, birthTimeVerified: false),
        l10n: AppLocalizationsVi(),
        referenceDate: DateTime.now(),
      );
      final sunCue = timeline.cues.where((cue) => cue.targetId == 'planet-sun');
      expect(
        sunCue,
        hasLength(1),
        reason: 'The live Western chart must include a source-reported Sun.',
      );
      final expectedSunCaption = sunCue.single.caption;
      final earthCue = timeline.cues.where((cue) => cue.id == 'opening-earth');
      expect(earthCue, hasLength(1));
      final expectedEarthCaption = earthCue.single.caption;

      await tester.tap(find.byKey(AppBottomNavKey.tab('astara3d')));
      await _pumpUntil(
        tester,
        find.byKey(Astara3dKey.fullscreen),
        onTimeout: () => _notifyHostToCapture('scene-ready'),
      );
      await _pumpUntilAny(tester, [
        find.byKey(Astara3dKey.ready),
        find.byKey(Astara3dKey.errorState),
        find.byKey(Astara3dKey.sceneError),
      ]);
      await tester.pump(const Duration(seconds: 3));
      await _notifyHostToCapture('scene-ready');

      expect(find.byKey(Astara3dKey.errorState), findsNothing);
      expect(find.byKey(Astara3dKey.sceneError), findsNothing);
      expect(find.byKey(Astara3dKey.scene), findsOneWidget);
      expect(find.byKey(Astara3dKey.ready), findsOneWidget);
      expect(find.byKey(Astara3dKey.caption), findsOneWidget);
      expect(find.byKey(Astara3dKey.playPause), findsNothing);
      if (Astara3dZodiacGlyphAssetSource.diagnosticsEnabled &&
          Astara3dZodiacGlyphAssetSource.useGlbExperiment) {
        _expectZodiacGlyphDiagnostics();
      }
      expect(
        tester
            .getSemantics(find.byKey(Astara3dKey.filmMode))
            .flagsCollection
            .isSelected,
        isNot(Tristate.isTrue),
      );
      expect(
        tester
            .getSemantics(find.byKey(Astara3dKey.exploreMode))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.byKey(Astara3dKey.filmMode));
      await tester.tap(find.byKey(Astara3dKey.filmMode));
      await _pumpUntil(tester, find.byKey(Astara3dKey.playPause));
      expect(
        tester
            .getSemantics(find.byKey(Astara3dKey.filmMode))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      await tester.ensureVisible(find.byKey(Astara3dKey.soundToggle));
      await tester.tap(find.byKey(Astara3dKey.soundToggle));
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await _pumpUntilText(
        tester,
        find.byKey(Astara3dKey.caption),
        expectedEarthCaption,
        timeout: const Duration(seconds: 15),
      );
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await tester.pump(const Duration(seconds: 2));
      await _notifyHostToCapture('earth-cue');
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await _pumpUntilText(
        tester,
        find.byKey(Astara3dKey.caption),
        expectedSunCaption,
        timeout: const Duration(seconds: 30),
      );
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await tester.pump(const Duration(seconds: 2));

      await _selectChartTarget(tester, 'planet-sun');
      expect(find.byKey(Astara3dKey.playPause), findsNothing);
      expect(find.byKey(Astara3dKey.focusStep('planet-sun')), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await _notifyHostToCapture('selected-entity');

      await _tapExploreMenuAction(tester, Astara3dKey.overview);
      await _pumpUntil(tester, find.byKey(Astara3dKey.focusStep('overview')));
      await tester.pump(const Duration(seconds: 2));
      await _notifyHostToCapture('explore');
      await _notifyHostToCapture('overview');
      final verifiedChart = Astara3dChart.fromResult(
        sourceChart,
        birthTimeVerified: true,
      );
      final activeDasha = Astara3dLayers.resolve(
        chart: verifiedChart,
        at: DateTime.now().toUtc(),
      ).dasha.where((entry) => entry.hasNatalBody).firstOrNull;
      if (activeDasha != null) {
        final targetId = 'planet-${activeDasha.planet.wireValue.toLowerCase()}';
        await _selectChartTarget(tester, targetId);
        expect(find.byKey(Astara3dKey.selectionFact('dasha')), findsOneWidget);
      }
      await _notifyHostToCapture('dasha-on');
      await _tapExploreMenuAction(tester, Astara3dKey.dashaLayerToggle);
      if (activeDasha != null) {
        expect(find.byKey(Astara3dKey.selectionFact('dasha')), findsNothing);
      }
      await tester.pump(const Duration(seconds: 3));
      await _notifyHostToCapture('dasha-off');
      await _tapExploreMenuAction(tester, Astara3dKey.dashaLayerToggle);
      if (activeDasha != null) {
        expect(find.byKey(Astara3dKey.selectionFact('dasha')), findsOneWidget);
        await _tapExploreMenuAction(tester, Astara3dKey.overview);
      }
      expect(find.byKey(Astara3dKey.sceneError), findsNothing);
      if (expectedMode == AstrologyMode.vedic) {
        await _tapExploreMenuAction(tester, Astara3dKey.transitTimelineAction);
        await _pumpUntil(tester, find.byKey(Astara3dKey.transitTimelinePanel));
        final seek = find.byKey(Astara3dKey.transitTimelineSeek);
        final before = tester.widget<Slider>(seek).value;
        await tester.tap(find.byKey(Astara3dKey.transitTimelinePlayPause));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.byKey(Astara3dKey.transitTimelinePlayPause));
        await tester.pump();
        expect(tester.widget<Slider>(seek).value, greaterThan(before));
        await _notifyHostToCapture('transit-timeline');

        final snapshots = Astara3dTransitSnapshots.fromJson(
          jsonDecode(
                await rootBundle.loadString(
                  'assets/astara_3d/demo-transits.json',
                ),
              )
              as Map<String, dynamic>,
        );
        final start = snapshots.start!;
        final end = snapshots.end!;
        DateTime? conjunctionDate;
        Astara3dConjunction? conjunction;
        for (var day = 0; day <= end.difference(start).inDays; day++) {
          final instant = start.add(Duration(days: day));
          final events = Astara3dLayers.resolve(
            chart: verifiedChart,
            at: instant,
            transits: snapshots.at(instant),
          ).conjunctions;
          final close = events.where((event) => event.separationDegrees < 0.25);
          if (close.isEmpty) continue;
          conjunctionDate = instant;
          conjunction = close.first;
          break;
        }
        expect(conjunction, isNotNull);
        final progress =
            conjunctionDate!.difference(start).inMicroseconds /
            end.difference(start).inMicroseconds;
        tester.widget<Slider>(seek).onChanged!(progress);
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.byKey(Astara3dKey.transitTimelineClose));
        await _pumpUntilAbsent(
          tester,
          find.byKey(Astara3dKey.transitTimelinePanel),
        );
        final targetId =
            'planet-${conjunction!.natalPlanet.wireValue.toLowerCase()}';
        await _selectChartTarget(tester, targetId);
        expect(
          find.byKey(Astara3dKey.selectionFact('conjunctions')),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 4));
        await _notifyHostToCapture('conjunction');
        await _tapExploreMenuAction(tester, Astara3dKey.transitLayerToggle);
        expect(
          find.byKey(Astara3dKey.selectionFact('conjunctions')),
          findsNothing,
        );
        await tester.pump(const Duration(seconds: 2));
        await _notifyHostToCapture('conjunction-hidden');
        await _tapExploreMenuAction(tester, Astara3dKey.transitLayerToggle);
        await _tapExploreMenuAction(tester, Astara3dKey.overview);
        await _tapExploreMenuAction(tester, Astara3dKey.transitLiveAction);
        expect(find.byKey(Astara3dKey.sceneError), findsNothing);
      }

      if (_captureAllSigns) {
        for (final signId in _westernSignIds) {
          final targetId = 'sign-$signId';
          await _selectChartTarget(tester, targetId);
          await _notifyHostToCapture(_signFocusCaptureStage(signId));
        }
        await _selectChartTarget(tester, 'sign-aries');
      } else {
        await _selectChartTarget(tester, 'sign-aries');
        await _notifyHostToCapture('sign-focus');
      }

      if (expectedMode == AstrologyMode.vedic) {
        final sceneBounds = tester.getRect(find.byKey(Astara3dKey.scene));
        await tester.tapAt(
          sceneBounds.topLeft +
              Offset(sceneBounds.width * 0.14, sceneBounds.height * 0.555),
        );
        await _pumpUntil(
          tester,
          find.byKey(Astara3dKey.focusStep('nakshatra-2')),
          timeout: const Duration(seconds: 8),
          onTimeout: () => _notifyHostToCapture('direct-nakshatra'),
        );
        await tester.pump(const Duration(seconds: 2));
        await _notifyHostToCapture('direct-nakshatra');
        await tester.tap(find.byKey(Astara3dKey.focusStep('sign-aries')));
        await _pumpUntilAbsent(
          tester,
          find.byKey(Astara3dKey.focusStep('nakshatra-2')),
        );
      }

      await _selectNakshatra(tester, 2);
      await tester.pump(const Duration(seconds: 5));
      await _notifyHostToCapture('nakshatra-focus');
      await tester.pump(const Duration(seconds: 2));
      await _notifyHostToCapture('nakshatra-focus-later');
      await tester.timedDrag(
        find.byKey(Astara3dKey.scene),
        const Offset(0, 180),
        const Duration(milliseconds: 700),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(Astara3dKey.focusStep('nakshatra-2')), findsOneWidget);
      await _notifyHostToCapture('nakshatra-focus-angled');

      await tester.tap(find.byKey(Astara3dKey.focusStep('sign-aries')));
      await _pumpUntilAbsent(
        tester,
        find.byKey(Astara3dKey.focusStep('nakshatra-2')),
      );
      await _pumpUntil(tester, find.byKey(Astara3dKey.focusStep('sign-aries')));
      await _selectNakshatra(tester, 2);

      await _selectChartTarget(tester, 'planet-sun');
      await _notifyHostToCapture('planet-foreground');

      final natalBodies = Astara3dChart.fromResult(
        sourceChart,
        birthTimeVerified: false,
      ).bodies;
      for (final planet in const ['moon', 'venus']) {
        final targetId = 'planet-$planet';
        expect(
          natalBodies.any(
            (body) =>
                body.id == targetId && body.sign != null && body.degree != null,
          ),
          isTrue,
          reason:
              'The simulator chart must include the imported $planet model.',
        );
        await _selectChartTarget(tester, targetId);
        expect(find.byKey(Astara3dKey.focusStep(targetId)), findsOneWidget);
        await _notifyHostToCapture('$planet-foreground');
        expect(find.byKey(Astara3dKey.sceneError), findsNothing);
      }
      if (expectedMode == AstrologyMode.vedic &&
          natalBodies.any(
            (body) =>
                body.id == 'planet-ketu' &&
                body.sign != null &&
                body.degree != null,
          )) {
        await _selectChartTarget(tester, 'planet-ketu');
        expect(
          find.byKey(Astara3dKey.focusStep('planet-ketu')),
          findsOneWidget,
        );
        await _notifyHostToCapture('small-planet-foreground');
      }

      await _tapExploreMenuAction(tester, Astara3dKey.overview);
      await _pumpUntil(tester, find.byKey(Astara3dKey.focusStep('overview')));
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byKey(Astara3dKey.filmMode));
      await tester.pump();
      expect(find.byKey(Astara3dKey.playPause), findsOneWidget);
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await tester.pump();
      await tester.tap(find.byKey(Astara3dKey.exploreMode));
      await _pumpUntil(tester, find.byKey(Astara3dKey.focusStep('overview')));
      final restoredCaption = tester
          .widget<Text>(find.byKey(Astara3dKey.caption))
          .data;
      expect(restoredCaption, isNotEmpty);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.tap(find.byKey(Astara3dKey.back));
      await _pumpUntilAbsent(tester, find.byKey(Astara3dKey.fullscreen));
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(
        tester
            .widget<Opacity>(find.byKey(AppBottomNavKey.tabOpacity('home')))
            .opacity,
        1,
      );

      await tester.tap(find.byKey(AppBottomNavKey.tab('astara3d')));
      await _pumpUntil(tester, find.byKey(Astara3dKey.fullscreen));
      await _pumpUntil(tester, find.byKey(Astara3dKey.ready));
      await _pumpUntil(tester, find.byKey(Astara3dKey.focusStep('overview')));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(Astara3dKey.caption)).data,
        restoredCaption,
      );
      expect(
        tester
            .getSemantics(find.byKey(Astara3dKey.filmMode))
            .flagsCollection
            .isSelected,
        isNot(Tristate.isTrue),
      );
      expect(
        tester
            .getSemantics(find.byKey(Astara3dKey.exploreMode))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      disposeSemantics();
    },
    timeout: Timeout(
      _captureAllSigns
          ? const Duration(minutes: 5)
          : const Duration(minutes: 3),
    ),
  );
}

String _signFocusCaptureStage(String signId) =>
    signId == 'aries' ? 'sign-focus' : 'sign-focus-$signId';

void _expectZodiacGlyphDiagnostics() {
  final report = Astara3dZodiacGlyphAssetSource.latestDiagnostics;
  expect(
    report,
    isNotNull,
    reason: 'The opt-in GLB readback was not published.',
  );
  final diagnostics = report!;
  final fillLight = diagnostics['fillLight']! as Map<String, Object?>;
  final calibration = diagnostics['calibration']! as Map<String, Object?>;
  final glyphs = diagnostics['glyphs']! as List<Map<String, Object?>>;
  final summary = diagnostics.toString();

  expect(diagnostics['cameraPosition'], hasLength(3), reason: summary);
  for (final coordinate in diagnostics['cameraPosition']! as List<double>) {
    expect(coordinate.isFinite, isTrue, reason: summary);
  }
  final lightPosition = fillLight['position']! as List<double>;
  expect(lightPosition, hasLength(3), reason: summary);
  expect(lightPosition[0], closeTo(0, 0.001), reason: summary);
  expect(lightPosition[1], closeTo(-0.05, 0.001), reason: summary);
  expect(lightPosition[2], closeTo(0, 0.001), reason: summary);
  expect(fillLight['falloffRadius'], closeTo(5, 0.001), reason: summary);
  expect(
    fillLight['intensity'],
    closeTo(Astara3dZodiacGlyphAssetSource.experimentFillLightIntensity, 0.001),
    reason: summary,
  );
  expect(fillLight['channel0'], isFalse, reason: summary);
  expect(
    fillLight['channel1'],
    Astara3dZodiacGlyphAssetSource.fillLightChannelEnabled,
    reason: summary,
  );

  expect(glyphs, hasLength(12), reason: summary);
  expect(
    glyphs.map((glyph) => glyph['name']).toList(),
    Astara3dZodiacGlyphAssetSource.nodeNames,
    reason: summary,
  );
  for (final glyph in glyphs) {
    expect(glyph['renderable'], isTrue, reason: summary);
    expect(glyph['primitiveCount'], greaterThan(0), reason: summary);
    expect(glyph['channel0'], isTrue, reason: summary);
    expect(glyph['channel1'], isTrue, reason: summary);
    expect(glyph['visibilityMask'], 1 << 4, reason: summary);
    expect(glyph['position'], hasLength(3), reason: summary);
    expect(glyph['transform'], hasLength(16), reason: summary);
  }

  expect(calibration['renderable'], isTrue, reason: summary);
  expect(calibration['primitiveCount'], greaterThan(0), reason: summary);
  expect(calibration['channel0'], isFalse, reason: summary);
  expect(calibration['channel1'], isTrue, reason: summary);
  expect(calibration['visibilityMask'], 1 << 4, reason: summary);
  expect(calibration['position'], hasLength(3), reason: summary);
  expect(calibration['transform'], hasLength(16), reason: summary);
  expect(calibration['baseColor'], const [0.5, 0.5, 0.5], reason: summary);
  expect(calibration['metallic'], 0.0, reason: summary);
  expect(calibration['roughness'], 0.8, reason: summary);
}

Future<void> _selectChartTarget(WidgetTester tester, String targetId) async {
  final actionNode = tester.getSemantics(
    find.byKey(Astara3dKey.chartTargetPickerAction),
  );
  final actionIds =
      actionNode.getSemanticsData().customSemanticsActionIds ?? const [];
  expect(actionIds, hasLength(1));
  actionNode.owner!.performAction(
    actionNode.id,
    SemanticsAction.customAction,
    actionIds.single,
  );

  final list = find.byKey(Astara3dKey.chartTargetList);
  final option = find.byKey(Astara3dKey.chartTargetOption(targetId));
  await _pumpUntil(tester, list);
  final viewport = await _pumpUntilPickerSettled(tester, list);
  for (
    var attempt = 0;
    attempt < 24 && option.hitTestable().evaluate().isEmpty;
    attempt++
  ) {
    final visibleList = tester.getRect(list).intersect(viewport);
    expect(visibleList.isEmpty, isFalse);
    await tester.dragFrom(visibleList.center, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(option.hitTestable(), findsOneWidget);
  await tester.tap(option);
  await _pumpUntil(tester, find.byKey(Astara3dKey.focusStep(targetId)));
  await tester.pump(const Duration(seconds: 2));
}

Future<Rect> _pumpUntilPickerSettled(WidgetTester tester, Finder list) async {
  final viewport = Rect.fromLTWH(
    0,
    0,
    tester.view.physicalSize.width / tester.view.devicePixelRatio,
    tester.view.physicalSize.height / tester.view.devicePixelRatio,
  );
  Rect? previousRect;
  var stationaryPumps = 0;
  for (var attempt = 0; attempt < 30; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (list.evaluate().isEmpty) {
      previousRect = null;
      stationaryPumps = 0;
      continue;
    }

    final rect = tester.getRect(list);
    final visibleRect = rect.intersect(viewport);
    if (visibleRect.isEmpty || visibleRect.height < 48) {
      previousRect = null;
      stationaryPumps = 0;
      continue;
    }

    if (previousRect != null &&
        (rect.top - previousRect.top).abs() < 1 &&
        (rect.bottom - previousRect.bottom).abs() < 1) {
      stationaryPumps++;
      if (stationaryPumps >= 2) return viewport;
    } else {
      stationaryPumps = 0;
    }
    previousRect = rect;
  }
  fail('Timed out waiting for the chart target picker to settle.');
}

Future<void> _selectNakshatra(WidgetTester tester, int index) async {
  await _tapExploreMenuAction(tester, Astara3dKey.nakshatraPicker);

  final option = find.byKey(Astara3dKey.nakshatraOption(index));
  await _pumpUntil(tester, option);
  await tester.ensureVisible(option);
  await tester.tap(option);
  await _pumpUntil(
    tester,
    find.byKey(Astara3dKey.focusStep('nakshatra-$index')),
  );
  await tester.pump(const Duration(seconds: 2));
}

Future<void> _tapExploreMenuAction(WidgetTester tester, Key actionKey) async {
  final menu = find.byKey(Astara3dKey.exploreMenu);
  await tester.ensureVisible(menu);
  await tester.tap(menu);

  final action = find.byKey(actionKey);
  await _pumpUntil(tester, action.hitTestable());
  await tester.tap(action);
  await _pumpUntilAbsent(tester, action);
  await tester.pump();
}

Future<Map<String, dynamic>> _loadFixtureSession() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(Uri.parse(_sessionBootstrapUrl));
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode != HttpStatus.ok) {
      throw StateError('The local 3D session fixture was unavailable.');
    }
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (decoded is! Map<String, dynamic> ||
        decoded['access_token'] is! String ||
        decoded['refresh_token'] is! String ||
        decoded['user'] is! Map) {
      throw const FormatException('The local 3D session fixture is invalid.');
    }
    return decoded;
  } finally {
    client.close(force: true);
  }
}

Future<void> _notifyHostToCapture(String stage) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final uri = Uri.parse(
      _captureSignalUrl,
    ).replace(queryParameters: {'stage': stage});
    final request = await client.postUrl(uri);
    final response = await request.close().timeout(const Duration(seconds: 20));
    await response.drain<void>();
    if (response.statusCode != HttpStatus.ok) {
      throw StateError('The simulator screenshot could not be captured.');
    }
  } finally {
    client.close(force: true);
  }
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 50),
  Future<void> Function()? onTimeout,
}) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < timeout) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (onTimeout != null) await onTimeout();
  fail('Timed out waiting for the live Astara 3D journey.');
}

Future<void> _pumpUntilAbsent(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 50),
}) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < timeout) {
    if (finder.evaluate().isEmpty) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Timed out waiting for the fullscreen Astara 3D route to close.');
}

Future<void> _pumpUntilAny(WidgetTester tester, List<Finder> finders) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < const Duration(seconds: 50)) {
    if (finders.any((finder) => finder.evaluate().isNotEmpty)) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  await _notifyHostToCapture('scene-ready');
  fail('Timed out waiting for the live Astara 3D journey.');
}

Future<void> _pumpUntilText(
  WidgetTester tester,
  Finder finder,
  String expected, {
  Duration timeout = const Duration(seconds: 50),
}) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < timeout) {
    if (finder.evaluate().isNotEmpty &&
        tester.widget<Text>(finder).data == expected) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Timed out waiting for the chart-specific Vietnamese caption.');
}
