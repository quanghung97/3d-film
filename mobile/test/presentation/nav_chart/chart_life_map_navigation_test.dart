import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import '../../support/chart_life_period_fixtures.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/chart_screen.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/life_map_screen.dart';
import 'package:astara/presentation/nav_chart/life_map_house_detail_screen.dart';
import 'package:astara/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import '../../support/fake_life_map_basic_info_repository.dart';
import 'package:astara/domain/astrology/entities/life_map_house_detail.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:astara/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

import '../../support/fake_lifemap_chart_repository.dart';
import '../../support/fake_rectification_repository.dart';
import '../../support/test_auth_bloc.dart';

void main() {
  testWidgets(
    'Chart opens Life Map, switches to planets, and returns to cycles',
    (tester) async {
      final repository = FakeLifeMapChartRepository(
        chart: WesternPartnerChartResult(
          lifePeriods: sampleLifePeriods(),
          houses: const [
            WesternPartnerChartHouse(
              house: 1,
              sign: ZodiacSign.capricorn,
              meaning: 'Legacy keyword should not be prose',
            ),
          ],
        ),
      )..minorPeriods = manyLifePeriods(9);
      final basicRepository = FakeLifeMapBasicInfoRepository();
      final basicInfo = LifeMapBasicInfoCubit(basicRepository);
      addTearDown(basicInfo.close);
      ConversationDraftArgs? draft;
      final readers = <LifeMapChartBloc>[];
      final notifier = ValueNotifier(InterpretationDomain.summary);
      final auth = TestAuthBloc(
        user: const UserEntity(
          id: 'chart-fixture',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
          accessMode: AccessMode.lifeMap,
          birthHour: 10,
          birthMinute: 30,
        ),
      );
      addTearDown(auth.close);
      addTearDown(notifier.dispose);
      final deepDive = {
        for (final domain in InterpretationDomain.values)
          domain: InterpretationDeepDiveBloc(
            _NoReadingRepository(),
            domain,
            const NoopAnalyticsService(),
          ),
      };
      for (final bloc in deepDive.values) {
        addTearDown(bloc.close);
      }
      LifeMapChartBloc createReader() {
        final reader = LifeMapChartBloc(repository);
        readers.add(reader);
        return reader;
      }

      final router = GoRouter(
        initialLocation: '/chart-fixture',
        routes: [
          GoRoute(
            path: '/chart-fixture',
            builder: (_, _) => Scaffold(
              body: ChartScreen(
                deepDiveBlocs: deepDive,
                currentDomainNotifier: notifier,
                createRectificationEntry: () =>
                    RectificationEntryCubit(FakeRectificationRepository()),
                createLifeMapChart: createReader,
                lifeCyclesNow: () => DateTime(2026, 6, 15),
                onSynastryTap: () {},
              ),
            ),
          ),
          GoRoute(
            path: Routes.conversationList,
            builder: (_, _) => const Scaffold(),
          ),
          GoRoute(
            path: Routes.conversationDraft,
            builder: (_, state) {
              draft = state.extra! as ConversationDraftArgs;
              return const Scaffold();
            },
          ),
          GoRoute(
            path: Routes.lifeMapHouseDetail,
            builder: (_, state) => BlocProvider.value(
              value: basicInfo,
              child: LifeMapHouseDetailScreen(
                detail: state.extra! as LifeMapHouseDetail,
              ),
            ),
          ),
          GoRoute(
            path: Routes.lifeMap,
            builder: (_, _) => BlocProvider.value(
              value: basicInfo,
              child: BlocProvider<LifeMapChartBloc>(
                create: (_) =>
                    createReader()..add(const LifeMapChartEvent.started()),
                child: const LifeMapScreen(),
              ),
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => BlocProvider<AuthBloc>.value(
            value: auth,
            child: MaterialApp.router(
              theme: AppTheme.western,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(ChartKey.cycleAskPriest),
        find.byKey(ChartKey.screen),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleAskPriest));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(
        draft!.transit,
        isNull,
        reason: 'life cycles must not pretend to be a transit',
      );
      expect(draft!.quote, contains('Giai đoạn'));
      expect(draft!.quote, contains('2010'));
      expect(draft!.submitImmediately, isTrue);
      expect(draft!.question, isNotEmpty);
      expect(router.canPop(), isFalse);
      router.go('/chart-fixture');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ChartKey.cycleNext));
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ChartKey.cycleAskPriest));
      await tester.tap(find.byKey(ChartKey.cycleAskPriest));
      await tester.pumpAndSettle();
      expect(draft!.quote, contains('2030'));
      expect(draft!.quote, contains('2036'));
      expect(draft!.question, contains('2030'));
      expect(draft!.mode, AstrologyMode.western);
      expect(router.canPop(), isFalse);
      router.go('/chart-fixture');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ChartKey.lifeMapAction));
      await tester.tap(find.byKey(ChartKey.lifeMapAction));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.lifeMap);
      expect(find.byKey(ChartKey.lifeMapScreen), findsOneWidget);
      expect(find.byKey(ChartKey.lifeMapHouse(1)), findsOneWidget);
      await tester.tap(find.byKey(ChartKey.lifeMapHouse(1)));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.lifeMapHouseDetail);
      expect(find.byKey(ChartKey.houseDetail), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
        'Nhà 1',
      );
      expect(find.byKey(ChartKey.housePriestArt), findsOneWidget);
      expect(find.byKey(ChartKey.houseDetailPlanets), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(ChartKey.houseMeaning)).data,
        'API house description 1 (vi).',
      );
      expect(
        tester.widget<Text>(find.byKey(ChartKey.zodiacMeaning)).data,
        'API sign description capricorn (vi).',
      );
      expect(basicRepository.houseCalls, hasLength(1));
      expect(basicRepository.signCalls, hasLength(1));
      expect(
        readers.where((reader) => !reader.isClosed),
        hasLength(2),
        reason:
            'Cycles and Life Map each own one live chart reader after returning from Ask',
      );
      await tester.tap(find.byKey(AppBarWrapperKey.backButton));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.lifeMap);
      expect(readers.last.isClosed, isFalse);
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.lifeMapPlanetEmpty), findsOneWidget);
      expect(basicRepository.planetCalls, isEmpty);
      await tester.tap(find.byKey(AppBarWrapperKey.backButton));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
      expect(readers.last.isClosed, isTrue);
      await tester.tap(find.byKey(ChartKey.lifeMapAction));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.lifeMapHouse(1)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ChartKey.houseAskPriest));
      await tester.tap(find.byKey(ChartKey.houseAskPriest));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(draft!.submitImmediately, isTrue);
      expect(draft!.mode, AstrologyMode.western);
      expect(draft!.question, contains('Nhà 1'));
      expect(draft!.question, contains('Ma Kết'));
      expect(draft!.quote, contains('API house description 1 (vi).'));
      expect(readers.last.isClosed, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    },
  );

  testWidgets(
    'Life Map planet row opens its detail snapshot, returns, and asks Priest',
    (tester) async {
      const sun = VedicPartnerChartPlanet(
        planet: AstrologyPlanet.sun,
        sign: ZodiacSign.leo,
        degree: '12°10′',
        nakshatra: 'Magha',
        pada: 2,
        status: 'own_sign',
      );
      final repository = FakeLifeMapChartRepository(
        chart: const VedicPartnerChartResult(
          houses: [
            VedicPartnerChartHouse(
              house: 4,
              planets: [
                VedicPartnerChartPlanet(
                  planet: AstrologyPlanet.moon,
                  sign: ZodiacSign.scorpio,
                ),
              ],
            ),
            VedicPartnerChartHouse(house: 9, planets: [sun]),
          ],
        ),
      );
      final basicRepository = FakeLifeMapBasicInfoRepository();
      final basicInfo = LifeMapBasicInfoCubit(basicRepository);
      addTearDown(basicInfo.close);
      final auth = TestAuthBloc(
        user: const UserEntity(
          id: 'planet-fixture',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
          accessMode: AccessMode.lifeMap,
          birthHour: 10,
          birthMinute: 30,
        ),
      );
      addTearDown(auth.close);
      final opened = <Object?>[];
      ConversationDraftArgs? draft;
      final router = GoRouter(
        initialLocation: Routes.lifeMap,
        routes: [
          GoRoute(
            path: Routes.conversationList,
            builder: (_, _) => const Scaffold(),
          ),
          GoRoute(
            path: Routes.conversationDraft,
            builder: (_, state) {
              draft = state.extra! as ConversationDraftArgs;
              return const Scaffold();
            },
          ),
          GoRoute(
            path: Routes.lifeMapPlanetDetail,
            builder: (_, state) {
              opened.add(state.extra);
              return BlocProvider.value(
                value: basicInfo,
                child: LifeMapPlanetDetailScreen(
                  detail: state.extra! as LifeMapPlanetDetail,
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.lifeMap,
            builder: (_, _) => BlocProvider.value(
              value: basicInfo,
              child: BlocProvider<LifeMapChartBloc>(
                create: (_) =>
                    LifeMapChartBloc(repository)
                      ..add(const LifeMapChartEvent.started()),
                child: const LifeMapScreen(),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => BlocProvider<AuthBloc>.value(
            value: auth,
            child: MaterialApp.router(
              theme: AppTheme.western,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pumpAndSettle();
      expect(basicRepository.planetCalls, isEmpty);

      final semantics = tester.ensureSemantics();
      final sunRow = find.byKey(ChartKey.lifeMapPlanet('sun'));
      expect(
        tester
            .getSemantics(sunRow)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
      semantics.dispose();
      await tester.tap(sunRow);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.lifeMapPlanetDetail);
      final detail = opened.single! as LifeMapPlanetDetail;
      expect(detail.mode, AstrologyMode.vedic);
      expect(detail.house, 9);
      expect(identical(detail.planet, sun), isTrue);
      expect(find.byKey(ChartKey.planetDetail), findsOneWidget);
      expect(
        tester.getSize(find.byKey(ChartKey.planetDetailArt)),
        const Size(200, 200),
      );
      expect(find.byKey(ChartKey.planetKeyword('primary')), findsOneWidget);
      expect(find.byKey(ChartKey.planetBackgroundStar), findsOneWidget);
      expect(find.byKey(ChartKey.planetDivider), findsOneWidget);
      expect(find.byKey(ChartKey.lifeMapTabs), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
        'Mặt Trời',
      );
      expect(
        tester.widget<Text>(find.byKey(ChartKey.planetMeaning)).data,
        'API planet description sun (vi).',
      );
      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.planetPlacement('nakshatra')))
            .data,
        'Magha (Vương quyền & Tổ tiên)',
      );
      expect(
        tester.widget<Text>(find.byKey(ChartKey.planetPlacement('house'))).data,
        '9',
      );
      expect(basicRepository.planetCalls, [AstrologyMode.vedic]);

      await tester.tap(find.byKey(AppBarWrapperKey.backButton));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.lifeMap);
      expect(find.byKey(ChartKey.lifeMapPlanet('moon')), findsOneWidget);

      await tester.tap(find.byKey(ChartKey.lifeMapPlanet('moon')));
      await tester.pumpAndSettle();
      expect((opened.last! as LifeMapPlanetDetail).house, 4);
      expect(basicRepository.planetCalls, hasLength(1));
      await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
      await tester.tap(find.byKey(ChartKey.planetAskPriest));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(draft!.submitImmediately, isTrue);
      expect(draft!.mode, AstrologyMode.vedic);
      expect(draft!.question, contains('Mặt Trăng'));
      expect(draft!.question, contains('Nhà 4'));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

final class _NoReadingRepository implements IInterpretationRepository {
  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => throw UnimplementedError();
  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => const Stream.empty();
}
