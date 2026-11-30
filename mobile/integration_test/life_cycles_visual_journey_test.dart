import 'dart:async';
import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/data/astrology/models/requests/life_map_chart_request.dart';
import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/data/astrology/apis/life_map_chart_api.dart';
import 'package:astara/data/astrology/datasources/life_map_chart_isar_data_source.dart';
import 'package:astara/data/astrology/models/local/life_map_chart_cache_record.dart';
import 'package:astara/data/astrology/models/requests/pratyantardasha_request.dart';
import 'package:astara/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:astara/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:astara/data/astrology/repositories/life_map_chart_repository_impl.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import '../test/data/astrology/life_map_chart_cache_fixtures.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara_markdown/astara_markdown.dart';
import 'package:astara/common/widgets/app_segmented_tabs.dart';

import '../test/visual/life_cycles_capture_app.dart';
import '../test/support/chart_life_period_fixtures.dart';
import '../test/support/fake_lifemap_chart_repository.dart';

class _CachedCyclesApi implements LifeMapChartApi {
  Completer<void>? chartGate;
  Completer<void>? minorGate;

  @override
  Future<ApiResponse<LifeMapChartResponse>> getChart(
    LifeMapChartRequest request,
  ) async {
    await chartGate?.future;
    return ApiResponse(
      success: true,
      message: 'fixture',
      data: LifeMapChartResponse.fromJson(chartCacheFixture('western')),
    );
  }

  @override
  Future<ApiResponse<LifeMapChartResponse>> getStoredChart() async {
    await chartGate?.future;
    return ApiResponse(
      success: true,
      message: 'fixture',
      data: LifeMapChartResponse.fromJson(chartCacheFixture('western')),
    );
  }

  @override
  Future<ApiResponse<PratyantardashaResponse>> getMinorPeriods(
    PratyantardashaRequest request,
  ) async {
    await minorGate?.future;
    return ApiResponse(
      success: true,
      message: 'fixture',
      data: PratyantardashaResponse.fromJson(minorCacheFixture()),
    );
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cycles open on the first minor tab without a duplicate title', (
    tester,
  ) async {
    await tester.pumpWidget(const LifeCyclesCaptureApp());
    await tester.pumpAndSettle();
    final tabs = tester.widget<AppSegmentedTabs>(
      find.byKey(ChartKey.cyclesTabs),
    );
    expect(tabs.selectedIndex, 0);
    expect(tabs.items.first.itemKey, ChartKey.cycleTab('praty'));
    expect(tabs.items.last.itemKey, ChartKey.cycleTab('maha'));
    expect(find.byKey(ChartKey.cyclesTitle), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleMeaningText)).data,
      'Chọn một bước nhỏ để bắt đầu hôm nay.',
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Isar cycles reopen before equal server refresh at every tier', (
    tester,
  ) async {
    final directory = await Directory.systemTemp.createTemp(
      'cycle-cache-journey-',
    );
    final store = ChartCacheSecureStore();
    final session = LocalAuthSessionStore(store);
    await session.save(
      accessToken: 'fixture-access',
      refreshToken: 'fixture-refresh',
      user: UserEntity.empty().copyWith(
        id: 'visual-chart-fixture',
        mode: AstrologyMode.western,
        language: 'vi',
      ),
    );
    final api = _CachedCyclesApi();
    var isar = await Isar.open(
      [LifeMapChartCacheRecordSchema],
      directory: directory.path,
      name: 'cycle-cache-journey',
      inspector: false,
    );
    LifeMapChartRepositoryImpl repositoryFor(Isar database) =>
        LifeMapChartRepositoryImpl(
          api,
          cache: LifeMapChartIsarDataSource(
            database,
            cipher: ConversationCacheCipher(
              store,
              keyPrefix: LifeMapChartIsarDataSource.keyPrefix,
            ),
          ),
          sessionStore: session,
          languageManager: AppLanguageManager()..updateLanguage('vi'),
        );
    final initial = repositoryFor(isar);
    final chart = (await initial.loadChart())!;
    await initial.loadMinorPeriods(
      parent: chart.lifePeriods.single.children.single,
      mode: AstrologyMode.western,
    );
    await isar.close();
    isar = await Isar.open(
      [LifeMapChartCacheRecordSchema],
      directory: directory.path,
      name: 'cycle-cache-journey',
      inspector: false,
    );
    addTearDown(() async {
      await isar.close(deleteFromDisk: true);
      await directory.delete(recursive: true);
    });
    api
      ..chartGate = Completer<void>()
      ..minorGate = Completer<void>();
    await tester.pumpWidget(
      LifeCyclesCaptureApp(repository: repositoryFor(isar)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    expect(find.byKey(ChartKey.cyclesLoading), findsNothing);
    await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesLoading), findsNothing);
    final selected = tester
        .widget<Text>(find.byKey(ChartKey.cycleSummaryDates))
        .data;
    api.chartGate!.complete();
    api.minorGate!.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryDates)).data,
      selected,
    );
    expect(find.byKey(ChartKey.cyclesLoading), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('browse cycles with swipe tap arrows and minor retry', (
    tester,
  ) async {
    await tester.pumpWidget(const LifeCyclesCaptureApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();
    final context = tester.element(find.byKey(ChartKey.cyclesSection));
    await tester.runAsync(
      () => Future.wait([
        for (final asset in Assets.images.transitOrbit.values)
          precacheImage(asset.provider(), context),
        precacheImage(
          Assets.images.lifeCycles.centerHaloBackground.provider(),
          context,
        ),
        precacheImage(
          Assets.images.lifeCycles.centerHaloGlow.provider(),
          context,
        ),
        precacheImage(Assets.images.lifeCycles.sideHalo.provider(), context),
      ]),
    );
    await tester.pumpAndSettle();
    String text(Key key) => tester.widget<Text>(find.byKey(key)).data!;
    expect(text(ChartKey.headerTitle), 'Chu kỳ cuộc đời');
    expect(text(ChartKey.headerSubtitle), 'Khám phá lá số cuộc đời của bạn');
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(RegExp('[^0-9]'), '')
        .substring(0, 14);
    Future<void> capture(String state) async {
      await binding.takeScreenshot(
        'chart-life-cycles--$state--iphone-14-pro-max--vi--western--$timestamp',
      );
    }

    await capture('text-motion-before-swipe');
    final initialYears = text(ChartKey.cycleSummaryYears);
    expect(text(ChartKey.cycleSummaryTitle), isNotEmpty);
    expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsOneWidget);
    expect(
      tester
          .widget<AstaraMarkdown>(find.byKey(ChartKey.cycleMeaningMarkdown))
          .data,
      contains('**Định hướng của chu kỳ**'),
    );
    expect(
      tester.getBottomLeft(find.byKey(ChartKey.cycleMeaning)).dy,
      lessThan(tester.getTopLeft(find.byKey(ChartKey.cycleAskPriest)).dy),
    );
    final labelStart = tester.getTopLeft(
      find.byKey(ChartKey.cycleSummaryTitle),
    );
    expect(
      tester
          .widget<AstaraMarkdown>(find.byKey(ChartKey.cycleMeaningMarkdown))
          .textAlign,
      TextAlign.center,
    );
    final meaningStart = tester.getTopLeft(find.byKey(ChartKey.cycleMeaning));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
    );
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-45, 0));
    await tester.pump();
    expect(
      tester.getTopLeft(find.byKey(ChartKey.cycleSummaryTitle)).dx,
      lessThan(labelStart.dx),
    );
    expect(
      tester.getTopLeft(find.byKey(ChartKey.cycleMeaning)).dx - meaningStart.dx,
      closeTo(
        tester.getTopLeft(find.byKey(ChartKey.cycleSummaryTitle)).dx -
            labelStart.dx,
        .01,
      ),
    );
    await tester.pumpAndSettle();
    await capture('text-motion-mid-swipe');
    await gesture.moveBy(const Offset(-125, 0));
    await tester.pump();
    expect(text(ChartKey.cycleMeaningText), contains('Một giai đoạn'));
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(text(ChartKey.cycleSummaryYears), isNot(initialYears));
    expect(text(ChartKey.cycleMeaningText), contains('Một giai đoạn'));
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsNothing);
    await capture('text-motion-after-swipe');
    await tester.tap(find.byKey(ChartKey.cyclePrevious));
    await tester.pumpAndSettle();
    expect(text(ChartKey.cycleSummaryYears), initialYears);
    for (var step = 0; step < 4; step++) {
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
    }
    const saturnId = 'saturn-2070-01-01-2080-01-01';
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(saturnId))).width,
      closeTo(80.r, .001),
    );
    await capture('saturn-corner-soft-halo');
    await tester.tap(find.byKey(ChartKey.cycleNext));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(saturnId))).width,
      closeTo(120.r, .001),
    );
    await capture('saturn-center-soft-halo');
    for (var step = 0; step < 5; step++) {
      await tester.tap(find.byKey(ChartKey.cyclePrevious));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(ChartKey.cyclePrevious));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclePrevious), findsNothing);
    expect(find.byKey(ChartKey.cycleNext), findsOneWidget);
    await capture('first-period-previous-hidden');
    for (var step = 0; step < 7; step++) {
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
    }
    final endpointGesture = await tester.startGesture(
      tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
    );
    await endpointGesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    await endpointGesture.moveBy(const Offset(-160, 0));
    await tester.pump();
    expect(find.byKey(ChartKey.cycleNext), findsNothing);
    await capture('last-period-next-hidden-before-release');
    await endpointGesture.up();
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleNext), findsNothing);
    expect(find.byKey(ChartKey.cyclePrevious), findsOneWidget);
    await capture('last-period-next-hidden');
    for (var step = 0; step < 7; step++) {
      await tester.tap(find.byKey(ChartKey.cyclePrevious));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummaryDates), findsOneWidget);
    expect(
      tester
          .widget<AstaraMarkdown>(find.byKey(ChartKey.cycleMeaningMarkdown))
          .data,
      contains('**chú tâm**'),
    );
    await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    expect(
      text(ChartKey.cycleMeaningText),
      'Chọn một bước nhỏ để bắt đầu hôm nay.',
    );

    await tester.tap(find.byKey(ChartKey.lifeMapAction));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.lifeMapHouse(1)), findsOneWidget);
    await tester.drag(
      find.byKey(ChartKey.lifeMapScroll),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    final houseTop = tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy;
    await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.lifeMapPlanet('rahu')), findsOneWidget);
    await tester.tap(find.byKey(ChartKey.lifeMapHousesTab));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy,
      closeTo(houseTop, .5),
    );
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    final gate = Completer<void>();
    final repository =
        FakeLifeMapChartRepository(
            chart: VedicPartnerChartResult(lifePeriods: sampleLifePeriods()),
          )
          ..pendingMinorLoad = gate.future
          ..minorFailure = const AppFailure(AppFailureReason.network);
    await tester.pumpWidget(LifeCyclesCaptureApp(repository: repository));
    await tester.pump();
    await tester.pump();
    expect(repository.minorRequests, hasLength(1));
    expect(find.byKey(ChartKey.cyclesLoading), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesRetry), findsOneWidget);
    repository
      ..pendingMinorLoad = null
      ..minorFailure = null
      ..minorPeriods = manyLifePeriods(9);
    await tester.tap(find.byKey(ChartKey.cyclesRetry));
    await tester.pumpAndSettle();
    expect(repository.minorRequests, hasLength(2));
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('cycles hide meaning unavailable in the active UI language', (
    tester,
  ) async {
    final fixture = sampleLifePeriods().first;
    final repository = FakeLifeMapChartRepository(
      chart: WesternPartnerChartResult(
        lifePeriods: [
          ChartLifePeriod(
            planet: fixture.planet,
            start: fixture.start,
            end: fixture.end,
            meaning: {
              'en': 'English-only meaning must not appear in Vietnamese.',
            },
          ),
        ],
      ),
    );
    await tester.pumpWidget(LifeCyclesCaptureApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    expect(find.byKey(ChartKey.cycleMeaning), findsNothing);
    expect(find.byKey(ChartKey.cycleMeaningText), findsNothing);
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsNothing);
    expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
