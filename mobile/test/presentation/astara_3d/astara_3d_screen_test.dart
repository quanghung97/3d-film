import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/l10n/app_localizations_vi.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen.dart';
import 'package:astara/presentation/astara_3d/audio/astara_3d_audio_controller.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_session_checkpoint.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' as intl;

import '../../support/fake_lifemap_chart_repository.dart';
import '../../support/test_auth_bloc.dart';
import '../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(() async {
    await loadUiEvidenceFonts();
    await initializeDateFormatting('vi');
  });
  final l10n = AppLocalizationsVi();

  testWidgets('stale live transits do not replace the demo timeline', (
    tester,
  ) async {
    final snapshots = await tester.runAsync(
      () => rootBundle.loadString('assets/astara_3d/demo-transits.json'),
    );
    final pending = Completer<PlanetTransitResult>();
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () => LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: const VedicPartnerChartResult()),
      ),
      createAudioController: _FakeAudioController.new,
      loadTransitSnapshots: () async => snapshots!,
      loadTransits:
          ({
            required at,
            required timezone,
            required mode,
            required languageCode,
          }) => pending.future,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(Astara3dKey.exploreMenu));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(Astara3dKey.transitTimelineAction));
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.transitTimelinePanel), findsOneWidget);
    pending.complete(
      const PlanetTransitResult(status: PlanetTransitResultStatus.unavailable),
    );
    await tester.pump();
    await tester.tap(find.byKey(Astara3dKey.transitTimelineClose));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.exploreMenu));
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.transitBodyPicker), findsOneWidget);
  });

  testWidgets('the Vedic transit timeline changes the displayed positions', (
    tester,
  ) async {
    final snapshots = await tester.runAsync(
      () => rootBundle.loadString('assets/astara_3d/demo-transits.json'),
    );
    expect(snapshots, isNotNull);
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () => LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: const VedicPartnerChartResult()),
      ),
      createAudioController: _FakeAudioController.new,
      loadTransitSnapshots: () async => snapshots!,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.exploreMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.transitTimelineAction));
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.transitTimelinePanel), findsOneWidget);
    tester
        .widget<Slider>(find.byKey(Astara3dKey.transitTimelineSeek))
        .onChanged!(0.5);
    await tester.pump();
    expect(find.byKey(Astara3dKey.transitLegend), findsOneWidget);
    await tester.tap(find.byKey(Astara3dKey.transitTimelineClose));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.exploreMenu));
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.transitBodyPicker), findsOneWidget);
    expect(find.byKey(Astara3dKey.transitLiveAction), findsOneWidget);
  });

  testWidgets('the dasha layer toggle hides and restores active periods', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final now = DateTime.now();
    final chart = VedicPartnerChartResult(
      houses: const [
        VedicPartnerChartHouse(
          house: 1,
          sign: ZodiacSign.aries,
          planets: [
            VedicPartnerChartPlanet(
              planet: AstrologyPlanet.sun,
              sign: ZodiacSign.aries,
              degree: '12°',
            ),
          ],
        ),
      ],
      lifePeriods: [
        ChartLifePeriod(
          planet: AstrologyPlanet.sun,
          start: DateTime.utc(now.year - 1),
          end: DateTime.utc(now.year + 1),
        ),
      ],
    );
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      birthTimeVerified: true,
      createChartBloc: () =>
          LifeMapChartBloc(FakeLifeMapChartRepository(chart: chart)),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.chartTargetOption('planet-sun')));
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.selectionFact('dasha')), findsOneWidget);

    await tester.tap(find.byKey(Astara3dKey.exploreMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.dashaLayerToggle));
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.selectionFact('dasha')), findsNothing);

    await tester.tap(find.byKey(Astara3dKey.exploreMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.dashaLayerToggle));
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.selectionFact('dasha')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('credits the imported Moon and Venus models', (tester) async {
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () => LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: const WesternPartnerChartResult()),
      ),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.assetCreditsButton));
    await tester.pumpAndSettle();
    final credits = tester
        .widget<SelectableText>(find.byKey(Astara3dKey.assetCreditsBody))
        .data!;
    expect(credits, contains('The Moon sharp'));
    expect(credits, contains('venus-b306aaadbf2b4fcea1afa2db5ed75b4f'));
    expect(credits, contains('kongle'));
    expect(credits, contains('CC BY-SA 4.0'));
  });

  testWidgets('captures the full-screen HUD with a native-free scene fixture', (
    tester,
  ) async {
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () => LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: const WesternPartnerChartResult()),
      ),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(Astara3dKey.fullscreen), findsOneWidget);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        Astara3dKey.uiEvidenceBoundary,
        screen: 'astara-3d',
        state: 'full-screen-hud-fixture-scene',
        locale: 'vi',
        theme: 'western',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('chart targets are reachable through a keyed scene action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const chart = WesternPartnerChartResult();
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () =>
          LifeMapChartBloc(FakeLifeMapChartRepository(chart: chart)),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();

    final ariesOption = find.byKey(Astara3dKey.chartTargetOption('sign-aries'));
    expect(ariesOption, findsOneWidget);
    await tester.tap(ariesOption);
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.focusStep('sign-aries')), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('skip opening seeks to its boundary without stopping playback', (
    tester,
  ) async {
    const chart = WesternPartnerChartResult();
    final timeline = Astara3dTimeline.create(
      chart: Astara3dChart.fromResult(chart, birthTimeVerified: false),
      l10n: l10n,
      referenceDate: DateTime.utc(2026, 11, 27),
    );
    final audio = _FakeAudioController();
    final positions = <int>[];
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () =>
          LifeMapChartBloc(FakeLifeMapChartRepository(chart: chart)),
      createAudioController: () => audio,
      sceneBuilder:
          (
            context, {
            required isActive,
            required isExploring,
            required chart,
            required timeline,
            required positionMilliseconds,
            required selectedTargetId,
            required onSelection,
            required onError,
          }) {
            positions.add(positionMilliseconds);
            return _testSceneBuilder(
              context,
              isActive: isActive,
              isExploring: isExploring,
              chart: chart,
              timeline: timeline,
              positionMilliseconds: positionMilliseconds,
              selectedTargetId: selectedTargetId,
              onSelection: onSelection,
              onError: onError,
            );
          },
    );
    await tester.pumpAndSettle();

    await _selectFilmMode(tester);
    final skipOpening = find.byKey(Astara3dKey.skipOpening);
    expect(skipOpening, findsOneWidget);
    await tester.tap(find.byKey(Astara3dKey.playPause));
    await tester.pump();
    expect(audio.playCallCount, 1);

    await tester.tap(skipOpening);
    await tester.pump();

    expect(positions.last, timeline.openingDurationMilliseconds);
    expect(
      audio.seekPositions.last,
      Duration(milliseconds: timeline.openingDurationMilliseconds),
    );
    expect(audio.playCallCount, 1);
    expect(audio.pauseCallCount, 0);
    expect(find.byKey(Astara3dKey.skipOpening), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verified birth clock appears only during its opening cue', (
    tester,
  ) async {
    const chart = WesternPartnerChartResult(
      birthInfo: PartnerChartBirthInfo(date: '1990-02-20', time: '09:14:30'),
    );
    final timeline = Astara3dTimeline.create(
      chart: Astara3dChart.fromResult(chart, birthTimeVerified: true),
      l10n: l10n,
      referenceDate: DateTime.utc(2026, 11, 27),
    );
    final birthCue = timeline.cues.singleWhere(
      (cue) => cue.birthMoment != null,
    );
    final birthDateTime = birthCue.birthMoment!.sourceWallClockDateTime;
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      birthTimeVerified: true,
      createChartBloc: () =>
          LifeMapChartBloc(FakeLifeMapChartRepository(chart: chart)),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    await _selectFilmMode(tester);
    expect(find.byKey(Astara3dKey.birthClock), findsNothing);
    final seek = tester.widget<Slider>(find.byKey(Astara3dKey.seek));
    seek.onChanged!(birthCue.startMilliseconds.toDouble());
    await tester.pump();

    expect(find.byKey(Astara3dKey.birthClock), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.birthClockTime)).data,
      intl.DateFormat.jms(l10n.localeName).format(birthDateTime),
    );
    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.birthClockDate)).data,
      birthDateTime.toLongDate(const Locale('vi')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('unverified birth time never opens the clock overlay', (
    tester,
  ) async {
    const chart = WesternPartnerChartResult(
      birthInfo: PartnerChartBirthInfo(date: '1990-02-20', time: '09:14:30'),
    );
    final timeline = Astara3dTimeline.create(
      chart: Astara3dChart.fromResult(chart, birthTimeVerified: false),
      l10n: l10n,
      referenceDate: DateTime.utc(2026, 11, 27),
    );
    final birthCue = timeline.cues.singleWhere(
      (cue) => cue.id == 'opening-birth-clock',
    );
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () =>
          LifeMapChartBloc(FakeLifeMapChartRepository(chart: chart)),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    await _selectFilmMode(tester);
    final seek = tester.widget<Slider>(find.byKey(Astara3dKey.seek));
    seek.onChanged!(birthCue.startMilliseconds.toDouble());
    await tester.pump();

    expect(find.byKey(Astara3dKey.birthClock), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('full-screen route fills the viewport with a scene and HUD', (
    tester,
  ) async {
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      createChartBloc: () => LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: const WesternPartnerChartResult()),
      ),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    await _selectFilmMode(tester);
    expect(find.byKey(Astara3dKey.fullscreen), findsOneWidget);
    expect(find.byKey(Astara3dKey.back), findsOneWidget);
    expect(find.byKey(Astara3dKey.scene), findsOneWidget);
    expect(
      tester
          .widget<IgnorePointer>(
            find.byKey(Astara3dKey.bottomHudGradientPointer),
          )
          .ignoring,
      isTrue,
    );
    final hudGradient =
        tester
                .widget<DecoratedBox>(find.byKey(Astara3dKey.bottomHudGradient))
                .decoration
            as BoxDecoration;
    final gradient = hudGradient.gradient! as LinearGradient;
    expect(gradient.colors.first.a, 0);
    expect(gradient.colors.last.a, greaterThanOrEqualTo(0.9));
    expect(find.byKey(Astara3dKey.filmMode), findsOneWidget);
    expect(find.byKey(Astara3dKey.caption), findsOneWidget);
    expect(find.byKey(Astara3dKey.playPause), findsOneWidget);
    expect(find.byKey(AppBarWrapperKey.title), findsNothing);
    expect(tester.getSize(find.byKey(Astara3dKey.scene)), const Size(390, 844));
    expect(tester.takeException(), isNull);
  });

  testWidgets('full-screen route adapts on same-mounted viewport resize', (
    tester,
  ) async {
    const chart = WesternPartnerChartResult(
      birthInfo: PartnerChartBirthInfo(date: '1990-02-20', time: '09:14:30'),
    );
    final timeline = Astara3dTimeline.create(
      chart: Astara3dChart.fromResult(chart, birthTimeVerified: true),
      l10n: l10n,
      referenceDate: DateTime.utc(2026, 11, 27),
    );
    final birthCue = timeline.cues.singleWhere(
      (cue) => cue.birthMoment != null,
    );
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      birthTimeVerified: true,
      createChartBloc: () =>
          LifeMapChartBloc(FakeLifeMapChartRepository(chart: chart)),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    await _selectFilmMode(tester);
    final seek = tester.widget<Slider>(find.byKey(Astara3dKey.seek));
    seek.onChanged!(birthCue.startMilliseconds.toDouble());
    await tester.pump();
    final initialIconSize = tester
        .widget<Icon>(find.byKey(Astara3dKey.birthClockIcon))
        .size!;

    tester.view.physicalSize = const Size(320, 568);
    tester.binding.handleMetricsChanged();
    await tester.pump();

    expect(tester.getSize(find.byKey(Astara3dKey.scene)), const Size(320, 568));
    expect(
      tester.widget<Icon>(find.byKey(Astara3dKey.birthClockIcon)).size,
      lessThan(initialIconSize),
    );
    expect(find.byKey(Astara3dKey.back), findsOneWidget);
    expect(find.byKey(Astara3dKey.playPause), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reopening restores the film checkpoint paused for the same chart',
    (tester) async {
      final checkpointStore = Astara3dSessionCheckpointStore();
      final audioControllers = <_FakeAudioController>[];
      final auth = TestAuthBloc(
        user: UserEntity.empty().copyWith(
          id: 'astara-3d-checkpoint-user',
          language: 'vi',
        ),
      );
      addTearDown(auth.close);
      const chart = WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 1,
            planets: [
              WesternPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                sign: ZodiacSign.aries,
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        _checkpointHarness(
          auth: auth,
          checkpointStore: checkpointStore,
          chart: () => chart,
          audioControllers: audioControllers,
        ),
      );
      await _openFullscreenFromHarness(tester);

      await _selectFilmMode(tester);
      final seek = tester.widget<Slider>(find.byKey(Astara3dKey.seek));
      seek.onChanged!(seek.max / 2);
      await tester.pump();
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(Astara3dKey.playPause));
      await tester.pump();
      final savedPosition = tester
          .widget<Slider>(find.byKey(Astara3dKey.seek))
          .value
          .round();

      await tester.tap(find.byKey(Astara3dKey.back));
      await tester.pumpAndSettle();
      await _openFullscreenFromHarness(tester);

      _expectFilmMode(tester);
      expect(
        tester.widget<Slider>(find.byKey(Astara3dKey.seek)).value.round(),
        savedPosition,
      );
      expect(find.byKey(Astara3dKey.overview), findsNothing);
      expect(find.byKey(Astara3dKey.playPause), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(Astara3dKey.caption)).data,
        isNotEmpty,
      );
      expect(audioControllers, hasLength(2));
      expect(audioControllers.last.playCallCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reopening restores a valid Explore target for the same chart', (
    tester,
  ) async {
    final checkpointStore = Astara3dSessionCheckpointStore();
    final auth = TestAuthBloc(
      user: UserEntity.empty().copyWith(
        id: 'astara-3d-explore-checkpoint-user',
        language: 'vi',
      ),
    );
    addTearDown(auth.close);
    const chart = WesternPartnerChartResult(
      houses: [
        WesternPartnerChartHouse(
          house: 1,
          planets: [
            WesternPartnerChartPlanet(
              planet: AstrologyPlanet.sun,
              sign: ZodiacSign.aries,
              degree: '12°',
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      _checkpointHarness(
        auth: auth,
        checkpointStore: checkpointStore,
        chart: () => chart,
      ),
    );
    await _openFullscreenFromHarness(tester);
    await tester.tap(find.byKey(Astara3dKey.testSelectSun));
    await tester.pump();
    expect(find.byKey(Astara3dKey.focusStep('planet-sun')), findsOneWidget);
    await tester.tap(find.byKey(Astara3dKey.back));
    await tester.pumpAndSettle();

    await _openFullscreenFromHarness(tester);

    expect(find.byKey(Astara3dKey.focusStep('planet-sun')), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(Astara3dKey.filmMode))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
    expect(
      tester
          .getSemantics(find.byKey(Astara3dKey.exploreMode))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(find.byKey(Astara3dKey.playPause), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.caption)).data,
      'Mặt Trời',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ascendant without a degree is not restored as a scene target', (
    tester,
  ) async {
    final checkpointStore = Astara3dSessionCheckpointStore();
    final auth = TestAuthBloc(
      user: UserEntity.empty().copyWith(
        id: 'astara-3d-ascendant-without-degree-user',
        language: 'vi',
        accessMode: AccessMode.lifeMap,
        birthHour: 9,
        birthMinute: 14,
      ),
    );
    addTearDown(auth.close);
    const chart = WesternPartnerChartResult(
      ascendant: WesternPartnerChartAscendant(sign: ZodiacSign.leo),
    );
    await tester.pumpWidget(
      _checkpointHarness(
        auth: auth,
        checkpointStore: checkpointStore,
        chart: () => chart,
      ),
    );
    await _openFullscreenFromHarness(tester);
    await tester.tap(find.byKey(Astara3dKey.testSelectAscendant));
    await tester.pump();
    expect(find.byKey(Astara3dKey.focusStep('overview')), findsOneWidget);
    expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);
    await tester.tap(find.byKey(Astara3dKey.back));
    await tester.pumpAndSettle();

    await _openFullscreenFromHarness(tester);

    _expectExploreMode(tester);
    expect(find.byKey(Astara3dKey.focusStep('overview')), findsOneWidget);
    expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);
    expect(find.byKey(Astara3dKey.playPause), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ascendant degree changes invalidate its scene checkpoint', (
    tester,
  ) async {
    final checkpointStore = Astara3dSessionCheckpointStore();
    final auth = TestAuthBloc(
      user: UserEntity.empty().copyWith(
        id: 'astara-3d-ascendant-degree-checkpoint-user',
        language: 'vi',
        accessMode: AccessMode.lifeMap,
        birthHour: 9,
        birthMinute: 14,
      ),
    );
    addTearDown(auth.close);
    var chart = const WesternPartnerChartResult(
      ascendant: WesternPartnerChartAscendant(
        degree: '12° 34′',
        sign: ZodiacSign.leo,
      ),
    );
    await tester.pumpWidget(
      _checkpointHarness(
        auth: auth,
        checkpointStore: checkpointStore,
        chart: () => chart,
      ),
    );
    await _openFullscreenFromHarness(tester);
    await tester.tap(find.byKey(Astara3dKey.testSelectAscendant));
    await tester.pump();
    await tester.tap(find.byKey(Astara3dKey.back));
    await tester.pumpAndSettle();

    chart = const WesternPartnerChartResult(
      ascendant: WesternPartnerChartAscendant(
        degree: '13° 34′',
        sign: ZodiacSign.leo,
      ),
    );
    await _openFullscreenFromHarness(tester);

    _expectExploreMode(tester);
    expect(find.byKey(Astara3dKey.focusStep('overview')), findsOneWidget);
    expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);
    expect(find.byKey(Astara3dKey.playPause), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'targets without scene geometry are not restored as Explore selections',
    (tester) async {
      final checkpointStore = Astara3dSessionCheckpointStore();
      final auth = TestAuthBloc(
        user: UserEntity.empty().copyWith(
          id: 'astara-3d-unpositioned-targets-user',
          language: 'vi',
          accessMode: AccessMode.lifeMap,
          birthHour: 9,
          birthMinute: 14,
        ),
      );
      addTearDown(auth.close);
      const chart = WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 1,
            sign: ZodiacSign.aries,
            planets: [
              WesternPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                sign: ZodiacSign.aries,
              ),
            ],
            aspectedBy: [PartnerChartAspect(planet: AstrologyPlanet.sun)],
          ),
          WesternPartnerChartHouse(house: 2, sign: ZodiacSign.unknown),
        ],
      );
      await tester.pumpWidget(
        _checkpointHarness(
          auth: auth,
          checkpointStore: checkpointStore,
          chart: () => chart,
        ),
      );

      for (final targetKey in [
        Astara3dKey.testSelectSun,
        Astara3dKey.testSelectHouse,
        Astara3dKey.testSelectAspect,
      ]) {
        await _openFullscreenFromHarness(tester);
        await tester.tap(find.byKey(targetKey));
        await tester.pump();
        expect(find.byKey(Astara3dKey.focusStep('overview')), findsOneWidget);
        await tester.tap(find.byKey(Astara3dKey.back));
        await tester.pumpAndSettle();

        await _openFullscreenFromHarness(tester);
        _expectExploreMode(tester);
        expect(find.byKey(Astara3dKey.focusStep('overview')), findsOneWidget);
        expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);
        expect(find.byKey(Astara3dKey.playPause), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(Astara3dKey.back));
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets('changing authenticated identity clears the prior checkpoint', (
    tester,
  ) async {
    final checkpointStore = Astara3dSessionCheckpointStore();
    const chart = WesternPartnerChartResult();
    final userA = TestAuthBloc(
      user: UserEntity.empty().copyWith(
        id: 'astara-3d-checkpoint-user-a',
        language: 'vi',
      ),
    );
    addTearDown(userA.close);
    await tester.pumpWidget(
      _checkpointHarness(
        auth: userA,
        checkpointStore: checkpointStore,
        chart: () => chart,
      ),
    );
    await _openFullscreenFromHarness(tester);
    await _selectFilmMode(tester);
    final firstSeek = tester.widget<Slider>(find.byKey(Astara3dKey.seek));
    firstSeek.onChanged!(firstSeek.max / 2);
    await tester.pump();
    await tester.tap(find.byKey(Astara3dKey.back));
    await tester.pumpAndSettle();

    final userB = TestAuthBloc(
      user: UserEntity.empty().copyWith(
        id: 'astara-3d-checkpoint-user-b',
        language: 'vi',
      ),
    );
    addTearDown(userB.close);
    await tester.pumpWidget(
      _checkpointHarness(
        auth: userB,
        checkpointStore: checkpointStore,
        chart: () => chart,
      ),
    );
    await _openFullscreenFromHarness(tester);

    _expectExploreMode(tester);
    await _selectFilmMode(tester);
    _expectFilmMode(tester);
    expect(tester.widget<Slider>(find.byKey(Astara3dKey.seek)).value, 0);
    expect(find.byKey(Astara3dKey.overview), findsNothing);
    expect(find.byKey(Astara3dKey.playPause), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'changed chart content invalidates a selected target checkpoint',
    (tester) async {
      final checkpointStore = Astara3dSessionCheckpointStore();
      var chart = const WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 1,
            planets: [
              WesternPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                sign: ZodiacSign.aries,
                degree: '12°',
              ),
            ],
          ),
        ],
      );
      final auth = TestAuthBloc(
        user: UserEntity.empty().copyWith(
          id: 'astara-3d-chart-version-user',
          language: 'vi',
        ),
      );
      addTearDown(auth.close);
      await tester.pumpWidget(
        _checkpointHarness(
          auth: auth,
          checkpointStore: checkpointStore,
          chart: () => chart,
        ),
      );
      await _openFullscreenFromHarness(tester);
      await tester.tap(find.byKey(Astara3dKey.testSelectSun));
      await tester.pump();
      expect(find.byKey(Astara3dKey.focusStep('planet-sun')), findsOneWidget);
      await tester.tap(find.byKey(Astara3dKey.back));
      await tester.pumpAndSettle();

      chart = const WesternPartnerChartResult();
      await _openFullscreenFromHarness(tester);

      _expectExploreMode(tester);
      expect(find.byKey(Astara3dKey.focusStep('overview')), findsOneWidget);
      expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);
      expect(find.byKey(Astara3dKey.playPause), findsNothing);
      await _selectFilmMode(tester);
      _expectFilmMode(tester);
      expect(tester.widget<Slider>(find.byKey(Astara3dKey.seek)).value, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('covered full-screen route pauses playback and rendering', (
    tester,
  ) async {
    final audio = _FakeAudioController();
    final navigatorKey = GlobalKey<NavigatorState>();
    final renderStates = <bool>[];
    await _pump(
      tester,
      isActive: true,
      isFullscreen: true,
      navigatorKey: navigatorKey,
      createChartBloc: () => LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: const WesternPartnerChartResult()),
      ),
      createAudioController: () => audio,
      sceneBuilder:
          (
            context, {
            required isActive,
            required isExploring,
            required chart,
            required timeline,
            required positionMilliseconds,
            required selectedTargetId,
            required onSelection,
            required onError,
          }) {
            renderStates.add(isActive);
            return _testSceneBuilder(
              context,
              isActive: isActive,
              isExploring: isExploring,
              chart: chart,
              timeline: timeline,
              positionMilliseconds: positionMilliseconds,
              selectedTargetId: selectedTargetId,
              onSelection: onSelection,
              onError: onError,
            );
          },
    );
    await tester.pumpAndSettle();

    await _selectFilmMode(tester);
    await tester.ensureVisible(find.byKey(Astara3dKey.playPause));
    await tester.tap(find.byKey(Astara3dKey.playPause));
    await tester.pump();
    expect(audio.playCallCount, 1);
    expect(audio.openingCueCallCount, 1);

    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(builder: (_) => const Scaffold()),
    );
    await tester.pumpAndSettle();

    expect(renderStates.last, isFalse);
    expect(audio.activeValues.last, isFalse);
    expect(audio.pauseCallCount, greaterThan(0));

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(renderStates.last, isTrue);
    expect(audio.activeValues.last, isTrue);
    expect(audio.playCallCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inactive tab does not create a chart reader or renderer', (
    tester,
  ) async {
    var factoryCalls = 0;
    await _pump(
      tester,
      isActive: false,
      createChartBloc: () {
        factoryCalls++;
        return LifeMapChartBloc(FakeLifeMapChartRepository());
      },
    );

    expect(find.byKey(Astara3dKey.screen), findsOneWidget);
    expect(find.byKey(Astara3dKey.scene), findsNothing);
    expect(factoryCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active tab loads a chart and exposes film and explore modes', (
    tester,
  ) async {
    final repository = FakeLifeMapChartRepository(
      chart: const WesternPartnerChartResult(),
    );
    await _pump(
      tester,
      isActive: true,
      createChartBloc: () => LifeMapChartBloc(repository),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    expect(repository.loadCallCount, 1);
    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
      'Trải nghiệm 3D',
    );
    expect(find.byKey(AppBarWrapperKey.backButton), findsNothing);
    expect(find.byKey(Astara3dKey.filmMode), findsOneWidget);
    expect(find.byKey(Astara3dKey.exploreMode), findsOneWidget);
    _expectExploreMode(tester);
    expect(find.byKey(Astara3dKey.overview), findsOneWidget);
    expect(find.byKey(Astara3dKey.playPause), findsNothing);
    expect(find.byKey(Astara3dKey.scene), findsOneWidget);
    expect(find.byKey(Astara3dKey.ready), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed chart load retries through the chart bloc', (
    tester,
  ) async {
    final repository = FakeLifeMapChartRepository()
      ..failure = const AppFailure(AppFailureReason.network);
    await _pump(
      tester,
      isActive: true,
      createChartBloc: () => LifeMapChartBloc(repository),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(Astara3dKey.retry), findsOneWidget);
    expect(repository.loadCallCount, 1);

    repository.failure = null;
    await tester.tap(find.byKey(Astara3dKey.retry));
    await tester.pumpAndSettle();

    expect(repository.loadCallCount, 2);
    expect(find.byKey(Astara3dKey.retry), findsNothing);
    expect(find.byKey(Astara3dKey.scene), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing chart offers the existing chart creation flow', (
    tester,
  ) async {
    final repository = FakeLifeMapChartRepository()..chart = null;
    await _pump(
      tester,
      isActive: true,
      createChartBloc: () => LifeMapChartBloc(repository),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(Astara3dKey.emptyState), findsOneWidget);
    expect(find.byKey(Astara3dKey.emptyMessage), findsOneWidget);
    expect(find.byKey(Astara3dKey.createChart), findsOneWidget);
    expect(find.byKey(Astara3dKey.scene), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('native scene setup error can be retried', (tester) async {
    final repository = FakeLifeMapChartRepository(
      chart: const WesternPartnerChartResult(),
    );
    await _pump(
      tester,
      isActive: true,
      createChartBloc: () => LifeMapChartBloc(repository),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    tester
        .widget<IconButton>(find.byKey(Astara3dKey.testSceneError))
        .onPressed!();
    await tester.pump();
    expect(find.byKey(Astara3dKey.sceneError), findsOneWidget);
    expect(find.byKey(Astara3dKey.sceneRetry), findsOneWidget);

    await tester.ensureVisible(find.byKey(Astara3dKey.sceneRetry));
    await tester.tap(find.byKey(Astara3dKey.sceneRetry));
    await tester.pump();
    expect(find.byKey(Astara3dKey.sceneError), findsNothing);
    expect(find.byKey(Astara3dKey.ready), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selecting an unreported zodiac marker shows its name only', (
    tester,
  ) async {
    final repository = FakeLifeMapChartRepository(
      chart: const WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 1,
            planets: [
              WesternPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                sign: ZodiacSign.aries,
              ),
            ],
          ),
        ],
      ),
    );
    await _pump(
      tester,
      isActive: true,
      createChartBloc: () => LifeMapChartBloc(repository),
      createAudioController: _FakeAudioController.new,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(Astara3dKey.testSelectTaurus));
    await tester.tap(find.byKey(Astara3dKey.testSelectTaurus));
    await tester.pump();
    await tester.ensureVisible(find.byKey(Astara3dKey.caption));

    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.caption)).data,
      'Kim Ngưu',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('film controls seek, pause audio and selection enters explore', (
    tester,
  ) async {
    final audio = _FakeAudioController();
    final repository = FakeLifeMapChartRepository(
      chart: const WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 1,
            planets: [
              WesternPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                sign: ZodiacSign.aries,
                degree: '15',
              ),
            ],
          ),
        ],
      ),
    );
    final positions = <int>[];
    final exploreModes = <bool>[];
    final selectedTargets = <String?>[];
    await _pump(
      tester,
      isActive: true,
      createChartBloc: () => LifeMapChartBloc(repository),
      createAudioController: () => audio,
      sceneBuilder:
          (
            context, {
            required isActive,
            required isExploring,
            required chart,
            required timeline,
            required positionMilliseconds,
            required selectedTargetId,
            required onSelection,
            required onError,
          }) {
            positions.add(positionMilliseconds);
            exploreModes.add(isExploring);
            selectedTargets.add(selectedTargetId);
            return _testSceneBuilder(
              context,
              isActive: isActive,
              isExploring: isExploring,
              chart: chart,
              timeline: timeline,
              positionMilliseconds: positionMilliseconds,
              selectedTargetId: selectedTargetId,
              onSelection: onSelection,
              onError: onError,
            );
          },
    );
    await tester.pumpAndSettle();
    _expectExploreMode(tester);
    await _selectFilmMode(tester);
    expect(exploreModes.last, isFalse);

    await tester.ensureVisible(find.byKey(Astara3dKey.playPause));
    await tester.tap(find.byKey(Astara3dKey.playPause));
    await tester.pump();
    expect(audio.playCallCount, 1);

    final slider = tester.widget<Slider>(find.byKey(Astara3dKey.seek));
    slider.onChanged!(1000);
    await tester.pump();
    expect(positions.last, 1000);
    expect(audio.seekPositions.last, const Duration(milliseconds: 1000));

    await tester.tap(find.byKey(Astara3dKey.soundToggle));
    await tester.pump();
    expect(audio.pauseCallCount, greaterThan(0));

    await tester.tap(find.byKey(Astara3dKey.soundToggle));
    await tester.pump();
    final resumedPosition = tester
        .widget<Slider>(find.byKey(Astara3dKey.seek))
        .value
        .round();
    expect(audio.seekPositions.last, Duration(milliseconds: resumedPosition));
    expect(resumedPosition, greaterThanOrEqualTo(1000));
    expect(audio.playCallCount, 2);
    expect(audio.openingCueCallCount, 1);

    await tester.ensureVisible(find.byKey(Astara3dKey.testSelectSun));
    await tester.tap(find.byKey(Astara3dKey.testSelectSun));
    await tester.pump();
    expect(exploreModes.last, isTrue);
    expect(selectedTargets.last, 'planet-sun');
    expect(find.byKey(Astara3dKey.overview), findsOneWidget);
    await tester.ensureVisible(find.byKey(Astara3dKey.caption));
    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.caption)).data,
      'Mặt Trời',
    );
    expect(audio.pauseCallCount, greaterThan(1));

    await tester.tap(find.byKey(Astara3dKey.overview));
    await tester.pump();
    expect(exploreModes.last, isTrue);
    expect(selectedTargets.last, isNull);

    await tester.ensureVisible(find.byKey(Astara3dKey.testSelectAries));
    await tester.tap(find.byKey(Astara3dKey.testSelectAries));
    await tester.pump();
    await tester.ensureVisible(find.byKey(Astara3dKey.caption));
    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.caption)).data,
      'Bạch Dương',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tab deactivation clears the audio playback intent', (
    tester,
  ) async {
    final audio = _FakeAudioController();
    final active = ValueNotifier(true);
    addTearDown(active.dispose);
    final repository = FakeLifeMapChartRepository(
      chart: const WesternPartnerChartResult(),
    );
    await _pump(
      tester,
      isActive: true,
      activeNotifier: active,
      createChartBloc: () => LifeMapChartBloc(repository),
      createAudioController: () => audio,
      sceneBuilder: _testSceneBuilder,
    );
    await tester.pumpAndSettle();

    await _selectFilmMode(tester);
    await tester.ensureVisible(find.byKey(Astara3dKey.playPause));
    await tester.tap(find.byKey(Astara3dKey.playPause));
    await tester.pump();
    expect(audio.playCallCount, 1);
    final pauseCalls = audio.pauseCallCount;

    active.value = false;
    await tester.pump();
    expect(audio.pauseCallCount, greaterThan(pauseCalls));
    expect(audio.activeValues.last, isFalse);

    active.value = true;
    await tester.pump();
    expect(audio.activeValues.last, isTrue);
    expect(audio.playCallCount, 1);

    await tester.ensureVisible(find.byKey(Astara3dKey.playPause));
    await tester.tap(find.byKey(Astara3dKey.playPause));
    await tester.pump();
    expect(audio.playCallCount, 2);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(audio.activeValues.last, isFalse);
    final playCallsBeforeResume = audio.playCallCount;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(audio.activeValues.last, isTrue);
    expect(audio.playCallCount, playCallsBeforeResume);
    expect(tester.takeException(), isNull);
  });
}

void _expectExploreMode(WidgetTester tester) {
  expect(
    tester
        .getSemantics(find.byKey(Astara3dKey.filmMode))
        .flagsCollection
        .isSelected,
    Tristate.isFalse,
  );
  expect(
    tester
        .getSemantics(find.byKey(Astara3dKey.exploreMode))
        .flagsCollection
        .isSelected,
    Tristate.isTrue,
  );
}

void _expectFilmMode(WidgetTester tester) {
  expect(
    tester
        .getSemantics(find.byKey(Astara3dKey.filmMode))
        .flagsCollection
        .isSelected,
    Tristate.isTrue,
  );
  expect(
    tester
        .getSemantics(find.byKey(Astara3dKey.exploreMode))
        .flagsCollection
        .isSelected,
    Tristate.isFalse,
  );
}

Future<void> _selectFilmMode(WidgetTester tester) async {
  final filmMode = find.byKey(Astara3dKey.filmMode);
  await tester.ensureVisible(filmMode);
  await tester.tap(filmMode);
  await tester.pump();
  _expectFilmMode(tester);
}

Widget _checkpointHarness({
  required TestAuthBloc auth,
  required Astara3dSessionCheckpointStore checkpointStore,
  required PartnerChartResult Function() chart,
  List<_FakeAudioController>? audioControllers,
}) => BlocProvider<AuthBloc>.value(
  value: auth,
  child: ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (_, _) => MaterialApp(
      theme: AppTheme.western,
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: IconButton(
              key: Astara3dKey.testOpenFullscreen,
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => Astara3dScreen(
                    isActive: true,
                    isFullscreen: true,
                    createChartBloc: () => LifeMapChartBloc(
                      FakeLifeMapChartRepository(chart: chart()),
                    ),
                    createAudioController: () {
                      final controller = _FakeAudioController();
                      audioControllers?.add(controller);
                      return controller;
                    },
                    sceneBuilder: _checkpointSceneBuilder,
                    checkpointStore: checkpointStore,
                  ),
                ),
              ),
              icon: const Icon(Icons.view_in_ar),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _openFullscreenFromHarness(WidgetTester tester) async {
  await tester.tap(find.byKey(Astara3dKey.testOpenFullscreen));
  await tester.pumpAndSettle();
  expect(find.byKey(Astara3dKey.fullscreen), findsOneWidget);
}

Widget _checkpointSceneBuilder(
  BuildContext context, {
  required bool isActive,
  required bool isExploring,
  required Astara3dChart chart,
  required Astara3dTimeline timeline,
  required int positionMilliseconds,
  required String? selectedTargetId,
  required ValueChanged<String> onSelection,
  required ValueChanged<Object> onError,
}) => KeyedSubtree(
  key: Astara3dKey.ready,
  child: Stack(
    fit: StackFit.expand,
    children: [
      Positioned(
        top: 170,
        left: 16,
        child: IconButton(
          key: Astara3dKey.testSelectSun,
          onPressed: () => onSelection('planet-sun'),
          icon: const Icon(Icons.wb_sunny_outlined),
        ),
      ),
      if (chart.ascendantSign != null)
        Positioned(
          top: 230,
          left: 16,
          child: IconButton(
            key: Astara3dKey.testSelectAscendant,
            onPressed: () => onSelection('ascendant'),
            icon: const Icon(Icons.north_east),
          ),
        ),
      if (chart.houses.any((house) => house.number == 2))
        Positioned(
          top: 290,
          left: 16,
          child: IconButton(
            key: Astara3dKey.testSelectHouse,
            onPressed: () => onSelection('house-2'),
            icon: const Icon(Icons.home_outlined),
          ),
        ),
      if (chart.aspects.isNotEmpty)
        Positioned(
          top: 350,
          left: 16,
          child: IconButton(
            key: Astara3dKey.testSelectAspect,
            onPressed: () => onSelection(chart.aspects.first.id),
            icon: const Icon(Icons.timeline),
          ),
        ),
    ],
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  required bool isActive,
  bool isFullscreen = false,
  bool birthTimeVerified = false,
  LifeMapChartBloc Function()? createChartBloc,
  Locale locale = const Locale('vi'),
  Size size = const Size(390, 844),
  double textScale = 1,
  ValueNotifier<bool>? activeNotifier,
  GlobalKey<NavigatorState>? navigatorKey,
  Astara3dAudioController Function()? createAudioController,
  Future<String> Function()? loadTransitSnapshots,
  Astara3dTransitLoader? loadTransits,
  Astara3dSceneBuilder? sceneBuilder,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = TestAuthBloc(
    user: UserEntity.empty().copyWith(
      id: 'astara-3d-test',
      language: locale.languageCode,
      accessMode: birthTimeVerified ? AccessMode.lifeMap : null,
      birthHour: birthTimeVerified ? 9 : null,
      birthMinute: birthTimeVerified ? 14 : null,
    ),
  );
  addTearDown(auth.close);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: BlocProvider<AuthBloc>.value(
          value: auth,
          child: RepaintBoundary(
            key: Astara3dKey.uiEvidenceBoundary,
            child: activeNotifier == null
                ? Astara3dScreen(
                    isActive: isActive,
                    isFullscreen: isFullscreen,
                    createChartBloc: createChartBloc,
                    createAudioController: createAudioController,
                    loadTransitSnapshots: loadTransitSnapshots,
                    loadTransits: loadTransits,
                    sceneBuilder: sceneBuilder,
                  )
                : ValueListenableBuilder<bool>(
                    valueListenable: activeNotifier,
                    builder: (_, active, _) => Astara3dScreen(
                      isActive: active,
                      isFullscreen: isFullscreen,
                      createChartBloc: createChartBloc,
                      createAudioController: createAudioController,
                      loadTransitSnapshots: loadTransitSnapshots,
                      loadTransits: loadTransits,
                      sceneBuilder: sceneBuilder,
                    ),
                  ),
          ),
        ),
        navigatorKey: navigatorKey,
      ),
    ),
  );
}

Widget _testSceneBuilder(
  BuildContext context, {
  required bool isActive,
  required bool isExploring,
  required Astara3dChart chart,
  required Astara3dTimeline timeline,
  required int positionMilliseconds,
  required String? selectedTargetId,
  required ValueChanged<String> onSelection,
  required ValueChanged<Object> onError,
}) => KeyedSubtree(
  key: Astara3dKey.ready,
  child: Stack(
    fit: StackFit.expand,
    children: [
      Text('$positionMilliseconds'),
      Align(
        alignment: Alignment.bottomCenter,
        child: IconButton(
          key: Astara3dKey.testSelectSun,
          onPressed: () => onSelection('planet-sun'),
          icon: const Icon(Icons.wb_sunny_outlined),
        ),
      ),
      Align(
        alignment: Alignment.topRight,
        child: IconButton(
          key: Astara3dKey.testSceneError,
          onPressed: () => onError(Exception('test scene error')),
          icon: const Icon(Icons.error_outline),
        ),
      ),
      Align(
        child: IconButton(
          key: Astara3dKey.testSelectAries,
          onPressed: () => onSelection('sign-aries'),
          icon: const Icon(Icons.circle_outlined),
        ),
      ),
      Align(
        alignment: Alignment.bottomRight,
        child: IconButton(
          key: Astara3dKey.testSelectTaurus,
          onPressed: () => onSelection('sign-taurus'),
          icon: const Icon(Icons.circle_outlined),
        ),
      ),
    ],
  ),
);

final class _FakeAudioController extends Astara3dAudioController {
  _FakeAudioController();

  int playCallCount = 0;
  int pauseCallCount = 0;
  int openingCueCallCount = 0;
  final activeValues = <bool>[];
  final seekPositions = <Duration>[];

  @override
  Future<void> setActive(bool active) async {
    activeValues.add(active);
  }

  @override
  Future<void> play() async {
    playCallCount++;
  }

  @override
  Future<void> playOpeningCue() async {
    openingCueCallCount++;
  }

  @override
  Future<void> pause() async {
    pauseCallCount++;
  }

  @override
  Future<void> seekTo(Duration position) async {
    seekPositions.add(position);
  }
}
