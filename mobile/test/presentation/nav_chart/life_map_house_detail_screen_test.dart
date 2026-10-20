import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import '../../support/fake_life_map_basic_info_repository.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_house_detail_screen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';

const houseDetailFixture = LifeMapHouseDetail(
  mode: AstrologyMode.western,
  number: 8,
  sign: ZodiacSign.capricorn,
  meaning: 'Chart-provided house meaning',
  planets: [
    WesternPartnerChartPlanet(
      planet: AstrologyPlanet.venus,
      degree: '26°08′',
      sign: ZodiacSign.capricorn,
      motion: PartnerChartPlanetMotion.direct,
    ),
    WesternPartnerChartPlanet(
      planet: AstrologyPlanet.rahu,
      degree: '20°14′',
      sign: ZodiacSign.capricorn,
      motion: PartnerChartPlanetMotion.retrograde,
    ),
    WesternPartnerChartPlanet(planet: AstrologyPlanet.pluto),
  ],
);

void main() {
  testWidgets(
    'overview combines house API prose with the actual chart sign API prose',
    (tester) async {
      final pending = Completer<LifeMapBasicInfoCatalog<AstrologyHouse>>();
      final repository = FakeLifeMapBasicInfoRepository()
        ..pendingHouses = pending;
      await pumpHouseDetail(tester, basicInfoRepository: repository);
      expect(find.byKey(ChartKey.basicInfoLoading('houses')), findsOneWidget);
      expect(repository.signCalls, hasLength(1));
      expect(find.byKey(ChartKey.houseDetailSign), findsOneWidget);
      pending.complete(
        const LifeMapBasicInfoCatalog(
          mode: AstrologyMode.western,
          language: 'vi',
          items: [
            LifeMapBasicInfo(
              id: AstrologyHouse.eighth,
              name: 'House 8',
              meaning: 'Actual API paragraph',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, ChartKey.houseMeaning), 'Actual API paragraph');
      expect(
        _text(tester, ChartKey.zodiacMeaning),
        'API sign description capricorn (vi).',
      );
      expect(repository.houseCalls, hasLength(1));
      expect(repository.signCalls, hasLength(1));
    },
  );

  testWidgets(
    'Figma header pairs the sign with 200px artwork above theme chips',
    (tester) async {
      await pumpHouseDetail(tester);
      expect(find.byKey(ChartKey.houseOverviewSurface), findsNothing);
      final subtitleStyle = tester
          .widget<Text>(find.byKey(ChartKey.houseDetailSubtitle))
          .style!;
      expect(subtitleStyle.fontWeight, FontWeight.w400);
      for (final planet in ['venus', 'rahu']) {
        expect(
          tester.getCenter(find.byKey(ChartKey.housePlanetArt(planet))).dx,
          closeTo(
            tester.getCenter(find.byKey(ChartKey.housePlanet(planet))).dx,
            0.1,
          ),
        );
      }

      expect(
        tester.getSize(find.byKey(ChartKey.houseDetailZodiac)),
        const Size(200, 200),
      );
      expect(
        tester.getBottomLeft(find.byKey(ChartKey.houseDetailSign)).dy,
        closeTo(
          tester.getBottomLeft(find.byKey(ChartKey.houseDetailZodiac)).dy - 8,
          1,
        ),
      );
      expect(
        tester.getTopLeft(find.byKey(ChartKey.houseDetailSign)).dx,
        lessThan(tester.getTopLeft(find.byKey(ChartKey.houseDetailZodiac)).dx),
      );
      expect(find.byKey(ChartKey.houseOverviewKeywords), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(ChartKey.houseOverviewKeywords)).dy,
        lessThan(tester.getTopLeft(find.byKey(ChartKey.houseDetailPlanets)).dy),
      );
    },
  );

  testWidgets('left aligns the title and keeps actual occupants above prose', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final router = await pumpHouseDetail(tester);
    final scaffold = tester.widget<AppScaffold>(
      find.byKey(ChartKey.houseDetail),
    );
    expect(scaffold.hasAppBar, isTrue);
    expect(_text(tester, AppBarWrapperKey.title), 'Nhà 8');
    expect(_text(tester, ChartKey.houseDetailNumber), contains('8'));
    expect(_text(tester, ChartKey.houseDetailSign), 'Ma Kết');
    expect(_text(tester, ChartKey.houseDetailSubtitle), isNotEmpty);
    expect(
      tester.getCenter(find.byKey(AppBarWrapperKey.title)).dx,
      lessThan(195),
    );
    final art = tester.widget<SvgPicture>(
      find.byKey(ChartKey.houseDetailZodiac),
    );
    expect(art.fit, BoxFit.contain);
    expect(
      _text(tester, ChartKey.houseMeaning),
      'API house description 8 (vi).',
    );
    expect(
      _text(tester, ChartKey.zodiacMeaning),
      'API sign description capricorn (vi).',
    );
    final meaningContext = tester.element(find.byKey(ChartKey.houseMeaning));
    final meaning = tester.widget<Text>(find.byKey(ChartKey.houseMeaning));
    expect(meaning.style?.color, meaningContext.appColors.text.base.white);
    expect(
      meaning.style?.fontSize,
      meaningContext.textTheme.body.text4Intrinsic.fontSize,
    );
    expect(meaning.maxLines, isNull);
    expect(
      _text(tester, ChartKey.zodiacMeaning),
      'API sign description capricorn (vi).',
    );
    expect(
      tester.getBottomLeft(find.byKey(ChartKey.houseDetailPlanets)).dy,
      lessThan(tester.getTopLeft(find.byKey(ChartKey.houseMeaning)).dy),
    );
    final venus = find.byKey(ChartKey.housePlanet('venus'));
    expect(
      tester
          .getSemantics(venus)
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );
    expect(_text(tester, ChartKey.housePlanetName('venus')), 'Sao Kim');
    expect(_text(tester, ChartKey.housePlanetName('rahu')), 'Nút Bắc');
    expect(_text(tester, ChartKey.housePlanetName('pluto')), isNotEmpty);
    await tester.tap(venus);
    await tester.pump();
    expect(router.state.uri.path, Routes.lifeMapHouseDetail);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets(
    'Priest illustration card opens an immediately submitted house question',
    (tester) async {
      final semantics = tester.ensureSemantics();
      ConversationDraftArgs? draft;
      final router = await pumpHouseDetail(
        tester,
        onDraft: (value) => draft = value,
      );
      expect(_text(tester, ChartKey.housePriestDescription), contains('Nhà 8'));
      expect(find.byKey(ChartKey.housePriestArt), findsOneWidget);
      expect(find.byKey(ChartKey.housePriestFrame), findsNothing);
      final action = find.byKey(ChartKey.houseAskPriest);
      await tester.ensureVisible(action);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(52));
      expect(
        tester.getTopLeft(find.byKey(ChartKey.housePriestDescription)).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(action).dy + 8),
      );
      expect(
        tester
            .getSemantics(action)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
      await tester.tapAt(tester.getBottomLeft(action) + const Offset(8, -8));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(draft!.submitImmediately, isTrue);
      expect(draft!.mode, AstrologyMode.western);
      expect(draft!.transit, isNull);
      expect(
        draft!.question,
        'Nhà 8 ở cung Ma Kết có các hành tinh Sao Kim, Nút Bắc, Sao Diêm Vương '
        'đang làm nổi bật điều gì ở bản đồ sao của tôi?',
      );
      expect(draft!.quote, contains('Nhà 8'));
      expect(draft!.quote, contains('Ma Kết'));
      expect(draft!.quote, contains('Nút Bắc'));
      expect(router.canPop(), isFalse);
      expect(find.byKey(ChartKey.houseDetail), findsNothing);
      expect(draft!.quote, contains('API house description 8 (vi).'));
      semantics.dispose();
    },
  );

  for (final (planets, occupants) in [
    (<PartnerChartPlanet>[], 'không có hành tinh cư ngụ'),
    (null, 'chưa có dữ liệu hành tinh'),
  ]) {
    testWidgets('Priest question distinguishes $occupants', (tester) async {
      ConversationDraftArgs? draft;
      await pumpHouseDetail(
        tester,
        detail: LifeMapHouseDetail(
          mode: AstrologyMode.western,
          number: 8,
          sign: ZodiacSign.capricorn,
          planets: planets,
        ),
        onDraft: (value) => draft = value,
      );
      await tester.ensureVisible(find.byKey(ChartKey.houseAskPriest));
      await tester.tap(find.byKey(ChartKey.houseAskPriest));
      await tester.pumpAndSettle();
      expect(
        draft!.question,
        'Nhà 8 ở cung Ma Kết $occupants đang làm nổi bật điều gì '
        'ở bản đồ sao của tôi?',
      );
      expect(draft!.question, isNot(contains('null')));
    });
  }

  testWidgets('centers a single occupant in its entire section', (
    tester,
  ) async {
    await pumpHouseDetail(
      tester,
      detail: const LifeMapHouseDetail(
        mode: AstrologyMode.western,
        number: 1,
        sign: ZodiacSign.aries,
        planets: [WesternPartnerChartPlanet(planet: AstrologyPlanet.sun)],
      ),
    );
    expect(
      tester.getCenter(find.byKey(ChartKey.housePlanetArt('sun'))).dx,
      closeTo(
        tester.getCenter(find.byKey(ChartKey.houseDetailPlanets)).dx,
        0.1,
      ),
    );
  });

  for (final planets in [<PartnerChartPlanet>[], null]) {
    testWidgets('hides the entire occupant section for $planets', (
      tester,
    ) async {
      await pumpHouseDetail(
        tester,
        detail: LifeMapHouseDetail(mode: AstrologyMode.vedic, planets: planets),
      );
      expect(find.byKey(ChartKey.houseDetailZodiac), findsNothing);
      expect(find.byKey(ChartKey.houseDetailSign), findsNothing);
      expect(find.byKey(ChartKey.houseDetailPlanets), findsNothing);
      expect(find.byKey(ChartKey.zodiacMeaning), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'wraps long occupant lists without cropping or horizontal scrolling',
    (tester) async {
      await pumpHouseDetail(
        tester,
        size: const Size(320, 640),
        scale: 1.5,
        detail: LifeMapHouseDetail(
          mode: AstrologyMode.western,
          planets: [
            for (final planet in AstrologyPlanet.values)
              WesternPartnerChartPlanet(planet: planet),
          ],
        ),
      );
      final first = find.byKey(ChartKey.housePlanet('sun'));
      final last = find.byKey(ChartKey.housePlanet('unknown'));
      expect(
        tester.getTopLeft(last).dy,
        greaterThan(tester.getTopLeft(first).dy),
      );
      for (final planet in AstrologyPlanet.values) {
        final rect = tester.getRect(
          find.byKey(ChartKey.housePlanetName(planet.name)),
        );
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(320));
      }
      await tester.ensureVisible(find.byKey(ChartKey.houseAskPriest));
      expect(tester.takeException(), isNull);
    },
  );

  for (final (size, scale, locale) in [
    (const Size(320, 640), 1.5, const Locale('vi')),
    (const Size(390, 844), 1.0, const Locale('en')),
    (const Size(430, 932), 1.0, const Locale('vi')),
    (const Size(844, 390), 2.0, const Locale('en')),
    (const Size(1024, 768), 1.0, const Locale('vi')),
  ]) {
    testWidgets('detail adapts at $size, scale $scale, locale $locale', (
      tester,
    ) async {
      await pumpHouseDetail(tester, size: size, scale: scale, locale: locale);
      await tester.ensureVisible(find.byKey(ChartKey.houseAskPriest));
      await tester.pumpAndSettle();
      expect(
        find
            .byKey(ChartKey.houseAskPriest)
            .hitTestable(at: const Alignment(-0.9, -0.9)),
        findsOneWidget,
        reason:
            'action ${tester.getRect(find.byKey(ChartKey.houseAskPriest))}, '
            'scroll ${tester.getRect(find.byKey(ChartKey.houseDetailScroll))}',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('renders all twelve houses with their actual zodiac artwork', (
    tester,
  ) async {
    final signs = ZodiacSign.values
        .where((sign) => sign.iconAsset != null)
        .toList();
    final keywords = <String?>{};
    for (var index = 0; index < signs.length; index++) {
      final sign = signs[(index + 3) % signs.length];
      final number = index + 1;
      await pumpHouseDetail(
        tester,
        detail: LifeMapHouseDetail(
          mode: AstrologyMode.western,
          number: number,
          sign: sign,
        ),
      );
      final context = tester.element(find.byKey(ChartKey.houseDetail));
      final l10n = AppLocalizations.of(context)!;
      expect(
        _text(tester, AppBarWrapperKey.title),
        l10n.lifeMapHouseNumber(number),
      );
      expect(
        _text(tester, ChartKey.houseDetailSign),
        sign.displayName(l10n, mode: AstrologyMode.western),
      );
      final art = tester.widget<SvgPicture>(
        find.byKey(ChartKey.houseDetailZodiac),
      );
      expect(
        (art.bytesLoader as SvgAssetLoader).assetName,
        'assets/icons/zodiac/lifemap/${sign.name}.svg',
      );
      keywords.add(_text(tester, ChartKey.houseDetailSubtitle));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    expect(keywords, hasLength(12));
  });
}

String? _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data;

Future<GoRouter> pumpHouseDetail(
  WidgetTester tester, {
  LifeMapHouseDetail detail = houseDetailFixture,
  Locale locale = const Locale('vi'),
  Size size = const Size(390, 844),
  double scale = 1,
  ValueChanged<ConversationDraftArgs>? onDraft,
  FakeLifeMapBasicInfoRepository? basicInfoRepository,
}) async {
  final basicInfo = LifeMapBasicInfoCubit(
    basicInfoRepository ??
        FakeLifeMapBasicInfoRepository(language: locale.languageCode),
  );
  addTearDown(basicInfo.close);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 44, bottom: 34)
    ..viewPadding = const FakeViewPadding(top: 44, bottom: 34);
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: Routes.lifeMapHouseDetail,
    routes: [
      GoRoute(
        path: Routes.lifeMapHouseDetail,
        builder: (_, _) => BlocProvider.value(
          value: basicInfo,
          child: LifeMapHouseDetailScreen(detail: detail),
        ),
      ),
      GoRoute(
        path: Routes.conversationList,
        builder: (_, _) => const Scaffold(),
      ),
      GoRoute(
        path: Routes.conversationDraft,
        builder: (_, state) {
          onDraft?.call(state.extra! as ConversationDraftArgs);
          return const Scaffold();
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  if (basicInfoRepository?.pendingHouses != null) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
  return router;
}
