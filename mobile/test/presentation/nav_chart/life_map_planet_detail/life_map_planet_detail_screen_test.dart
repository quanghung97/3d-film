import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/life_map_basic_info.dart';
import 'package:astara/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

import '../../../support/fake_life_map_basic_info_repository.dart';

const vedicSunFixture = LifeMapPlanetDetail(
  mode: AstrologyMode.vedic,
  house: 9,
  planet: VedicPartnerChartPlanet(
    planet: AstrologyPlanet.sun,
    sign: ZodiacSign.leo,
    degree: '12°10′',
    nakshatra: 'Magha',
    pada: 2,
    motion: PartnerChartPlanetMotion.direct,
    status: 'own_sign',
  ),
);

const westernRahuFixture = LifeMapPlanetDetail(
  mode: AstrologyMode.western,
  house: 2,
  planet: WesternPartnerChartPlanet(
    planet: AstrologyPlanet.rahu,
    sign: ZodiacSign.leo,
    degree: '3°',
    lunarMansion: 'Al-Zubana',
    mansionQuarter: 3,
    motion: PartnerChartPlanetMotion.retrograde,
    status: 'direct',
  ),
);

const _vedicRoles = ['sign', 'degree', 'house', 'nakshatra', 'pada', 'status'];
const _westernRoles = [
  'sign',
  'degree',
  'house',
  'lunarMansion',
  'quarter',
  'status',
];

void main() {
  testWidgets('node artwork uses the replacement Figma square exports', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final planet in [AstrologyPlanet.rahu, AstrologyPlanet.ketu]) {
        final data = await rootBundle.load(planet.orbitArt!.image.path);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 660, reason: planet.name);
        expect(frame.image.height, 660, reason: planet.name);
        frame.image.dispose();
        codec.dispose();
      }
    });
  });

  testWidgets('centers the planet above keyword pills and unframed API prose', (
    tester,
  ) async {
    final repository = FakeLifeMapBasicInfoRepository();
    await pumpPlanetDetail(tester, basicInfoRepository: repository);
    final l10n = _l10n(tester);

    final scaffold = tester.widget<AppScaffold>(
      find.byKey(ChartKey.planetDetail),
    );
    expect(scaffold.hasAppBar, isTrue);
    expect(_text(tester, AppBarWrapperKey.title), 'Mặt Trời');
    final keywords = l10n.planetDetailKeywords('sun').split(' • ');
    for (final (role, keyword) in [
      'primary',
      'secondary',
      'tertiary',
    ].indexed) {
      expect(_text(tester, ChartKey.planetKeyword(keyword)), keywords[role]);
    }
    expect(
      l10n.planetDetailKeywords('venus'),
      'Sự hài hòa • Tình yêu • Giá trị',
    );
    expect(find.byKey(ChartKey.lifeMapTabs), findsNothing);

    final art = tester.widget<Image>(find.byKey(ChartKey.planetDetailArt));
    expect(
      (art.image as AssetImage).assetName,
      AstrologyPlanet.sun.orbitArt!.image.path,
    );
    final artRect = tester.getRect(find.byKey(ChartKey.planetDetailArt));
    final pillsRect = tester.getRect(find.byKey(ChartKey.planetDetailSubtitle));
    expect(artRect.size, const Size(200, 200));
    expect(artRect.center.dx, 390 / 2);
    expect(pillsRect.top - artRect.bottom, 16);
    expect(
      tester.getTopLeft(find.byKey(AppBarWrapperKey.title)).dx,
      closeTo(64, 0.1),
    );

    expect(
      _text(tester, ChartKey.planetAbout),
      l10n.planetDetailAbout('Mặt Trời'),
    );
    expect(
      _text(tester, ChartKey.planetMeaning),
      'API planet description sun (vi).',
    );
    expect(_text(tester, ChartKey.planetPlacementsTitle), 'Vị trí của bạn');
    expect(_text(tester, ChartKey.planetPlacement('status')), 'Thuận hành');
    final meaningContext = tester.element(find.byKey(ChartKey.planetMeaning));
    final meaning = tester.widget<Text>(find.byKey(ChartKey.planetMeaning));
    expect(meaning.style?.color, meaningContext.appColors.text.base.white);
    expect(
      meaning.style?.fontSize,
      meaningContext.textTheme.body.text4Intrinsic.fontSize,
    );
    expect(meaning.style?.height, 1.28);
    expect(meaning.style?.fontWeight, FontWeight.w400);
    final about = tester.widget<Text>(find.byKey(ChartKey.planetAbout));
    expect(about.style?.fontSize, 16);
    expect(about.style?.fontWeight, FontWeight.w400);
    expect(tester.getTopLeft(find.byKey(ChartKey.planetAbout)).dx, 24);
    expect(tester.getTopLeft(find.byKey(ChartKey.planetMeaning)).dx, 24);
    expect(find.byKey(ChartKey.planetAboutSurface), findsNothing);
    final divider = tester.getRect(find.byKey(ChartKey.planetDivider));
    expect(
      divider.top,
      greaterThan(tester.getBottomLeft(find.byKey(ChartKey.planetMeaning)).dy),
    );
    expect(
      divider.bottom,
      lessThan(
        tester.getTopLeft(find.byKey(ChartKey.planetPlacementsTitle)).dy,
      ),
    );
    expect(find.byKey(ChartKey.planetDividerStar), findsOneWidget);
    for (final role in _vedicRoles) {
      final label = tester.widget<Text>(
        find.byKey(ChartKey.planetPlacementLabel(role)),
      );
      expect(label.style?.color, meaningContext.appColors.text.base.white);
      expect(label.style?.height, 1.28);
    }
    expect(repository.planetCalls, [AstrologyMode.vedic]);
    expect(repository.houseCalls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the exact decorative sky fixed while the detail scrolls', (
    tester,
  ) async {
    await pumpPlanetDetail(tester, size: const Size(390, 877));
    final background = find.byKey(ChartKey.planetBackground);
    final star = find.byKey(ChartKey.planetBackgroundStar);
    expect(background, findsOneWidget);
    expect(star, findsOneWidget);
    expect(tester.getRect(background), const Rect.fromLTWH(-24, 0, 438, 878));
    expect(tester.getRect(star), const Rect.fromLTWH(320, 220, 4, 4));
    final image = tester.widget<Image>(background);
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/lifemap/planet_detail_background.webp',
    );
    final before = tester.getRect(star);
    await tester.drag(
      find.byKey(ChartKey.planetDetailScroll),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(star), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lists Vedic placement facts with the symbolic mansion label', (
    tester,
  ) async {
    await pumpPlanetDetail(tester, locale: const Locale('en'));
    final l10n = _l10n(tester);

    expect(
      tester.getTopLeft(find.byKey(ChartKey.planetPlacements)).dy,
      greaterThan(tester.getTopLeft(find.byKey(ChartKey.planetMeaning)).dy),
    );
    final expected = {
      'sign': ZodiacSign.leo.displayName(l10n, mode: AstrologyMode.vedic),
      'degree': '12°10′',
      'house': '9',
      'nakshatra': 'Magha (Royalty & Ancestry)',
      'pada': '2',
      'status': l10n.houseDetailDirect,
    };
    expect(l10n.planetDetailSign, 'Zodiac sign');
    final labels = {
      'sign': l10n.planetDetailSign,
      'degree': l10n.planetDetailDegree,
      'house': l10n.planetDetailHouse,
      'nakshatra': l10n.planetDetailNakshatra,
      'pada': l10n.planetDetailPada,
      'status': l10n.planetDetailStatus,
    };
    for (final role in _vedicRoles) {
      expect(_text(tester, ChartKey.planetPlacement(role)), expected[role]);
      expect(_text(tester, ChartKey.planetPlacementLabel(role)), labels[role]);
    }
    for (final role in ['lunarMansion', 'quarter']) {
      expect(find.byKey(ChartKey.planetPlacement(role)), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  for (final mode in AstrologyMode.values) {
    testWidgets(
      'keeps Sanskrit mansion identity with meaning in ${mode.name}',
      (tester) async {
        final planet = mode == AstrologyMode.vedic
            ? const VedicPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                nakshatra: 'Ashwini',
              )
            : const WesternPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                lunarMansion: 'Ashwini',
              );
        await pumpPlanetDetail(
          tester,
          locale: const Locale('en'),
          detail: LifeMapPlanetDetail(mode: mode, planet: planet),
        );
        final role = mode == AstrologyMode.vedic ? 'nakshatra' : 'lunarMansion';
        expect(
          _text(tester, ChartKey.planetPlacement(role)),
          'Ashwini (Healing & Renewal)',
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('lists Western lunar mansion, quarter and node names', (
    tester,
  ) async {
    final repository = FakeLifeMapBasicInfoRepository(language: 'en');
    await pumpPlanetDetail(
      tester,
      detail: westernRahuFixture,
      locale: const Locale('en'),
      basicInfoRepository: repository,
    );
    final l10n = _l10n(tester);

    expect(_text(tester, AppBarWrapperKey.title), 'North Node');
    expect(
      _text(tester, ChartKey.planetKeyword('primary')),
      l10n.planetDetailKeywords('rahu').split(' • ').first,
    );
    expect(
      _text(tester, ChartKey.planetPlacement('sign')),
      ZodiacSign.leo.displayName(l10n, mode: AstrologyMode.western),
    );
    expect(_text(tester, ChartKey.planetPlacement('house')), '2');
    expect(
      _text(tester, ChartKey.planetPlacementLabel('lunarMansion')),
      l10n.planetDetailLunarMansion,
    );
    expect(
      _text(tester, ChartKey.planetPlacement('lunarMansion')),
      'Al-Zubana',
    );
    expect(
      _text(tester, ChartKey.planetPlacementLabel('quarter')),
      l10n.planetDetailQuarter,
    );
    expect(_text(tester, ChartKey.planetPlacement('quarter')), '3');
    expect(
      _text(tester, ChartKey.planetPlacement('status')),
      l10n.houseDetailRetrograde,
    );
    for (final role in ['nakshatra', 'pada']) {
      expect(find.byKey(ChartKey.planetPlacement(role)), findsNothing);
    }
    expect(
      _text(tester, ChartKey.planetMeaning),
      'API planet description rahu (en).',
    );
    expect(repository.planetCalls, [AstrologyMode.western]);
  });

  for (final detail in [
    const LifeMapPlanetDetail(
      mode: AstrologyMode.vedic,
      planet: VedicPartnerChartPlanet(planet: AstrologyPlanet.moon),
    ),
    const LifeMapPlanetDetail(
      mode: AstrologyMode.western,
      planet: WesternPartnerChartPlanet(planet: AstrologyPlanet.moon),
    ),
  ]) {
    testWidgets('shows an em dash for each missing ${detail.mode.name} fact', (
      tester,
    ) async {
      await pumpPlanetDetail(tester, detail: detail);
      final roles = detail.mode == AstrologyMode.vedic
          ? _vedicRoles
          : _westernRoles;
      for (final role in roles) {
        expect(_text(tester, ChartKey.planetPlacement(role)), '—');
      }
      expect(find.byKey(ChartKey.planetDetailArt), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows a loading description until the catalog arrives', (
    tester,
  ) async {
    final pending = Completer<LifeMapBasicInfoCatalog<AstrologyPlanet>>();
    final repository = FakeLifeMapBasicInfoRepository()
      ..pendingPlanets = pending;
    await pumpPlanetDetail(tester, basicInfoRepository: repository);

    expect(find.byKey(ChartKey.basicInfoLoading('planets')), findsOneWidget);
    expect(find.byKey(ChartKey.planetMeaning), findsNothing);
    expect(
      _text(tester, ChartKey.planetPlacement('nakshatra')),
      'Magha (Vương quyền & Tổ tiên)',
    );
    pending.complete(
      const LifeMapBasicInfoCatalog(
        mode: AstrologyMode.vedic,
        language: 'vi',
        items: [
          LifeMapBasicInfo(
            id: AstrologyPlanet.sun,
            name: 'Sun',
            meaning: 'Actual API planet paragraph',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.basicInfoLoading('planets')), findsNothing);
    expect(
      _text(tester, ChartKey.planetMeaning),
      'Actual API planet paragraph',
    );
  });

  testWidgets('a failed description can be retried in place', (tester) async {
    final repository = FakeLifeMapBasicInfoRepository()..failPlanets = true;
    await pumpPlanetDetail(tester, basicInfoRepository: repository);

    expect(find.byKey(ChartKey.basicInfoStatus('planets')), findsOneWidget);
    expect(find.byKey(ChartKey.planetMeaning), findsNothing);
    expect(_text(tester, ChartKey.planetPlacement('sign')), isNotEmpty);
    repository.failPlanets = false;
    await tester.tap(find.byKey(ChartKey.basicInfoRetry('planets')));
    await tester.pumpAndSettle();
    expect(
      _text(tester, ChartKey.planetMeaning),
      'API planet description sun (vi).',
    );
    expect(repository.planetCalls, hasLength(2));
  });

  testWidgets('Priest card sends the selected planet question immediately', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    ConversationDraftArgs? draft;
    final router = await pumpPlanetDetail(
      tester,
      onDraft: (value) => draft = value,
    );
    final l10n = _l10n(tester);

    expect(
      _text(tester, ChartKey.planetPriestDescription),
      contains('Mặt Trời'),
    );
    expect(find.byKey(ChartKey.planetPriestArt), findsOneWidget);
    expect(find.byKey(ChartKey.planetPriestFrame), findsNothing);
    final action = find.byKey(ChartKey.planetAskPriest);
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(action).dy,
      greaterThan(
        tester.getBottomLeft(find.byKey(ChartKey.planetPlacements)).dy,
      ),
    );
    expect(tester.getSize(action).height, greaterThanOrEqualTo(52));
    expect(
      tester.getTopLeft(find.byKey(ChartKey.planetPriestDescription)).dy,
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
    expect(draft!.mode, AstrologyMode.vedic);
    expect(draft!.transit, isNull);
    expect(
      draft!.question,
      l10n.planetDetailAskPriestQuestion(
        'Mặt Trời',
        'Simha',
        'Nhà 9',
        'Nakshatra Magha (Vương quyền & Tổ tiên)',
        'Pada 2',
      ),
    );
    expect(draft!.quote, contains('Magha'));
    expect(draft!.quote, contains('Nhà 9'));
    expect(router.canPop(), isFalse);
    expect(find.byKey(ChartKey.planetDetail), findsNothing);
    expect(draft!.quote, contains('API planet description sun (vi).'));
    semantics.dispose();
  });

  testWidgets('Western Priest question keeps lunar mansion and quarter', (
    tester,
  ) async {
    ConversationDraftArgs? draft;
    await pumpPlanetDetail(
      tester,
      detail: westernRahuFixture,
      locale: const Locale('en'),
      onDraft: (value) => draft = value,
    );
    await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
    await tester.tap(find.byKey(ChartKey.planetAskPriest));
    await tester.pumpAndSettle();
    expect(draft!.submitImmediately, isTrue);
    expect(draft!.mode, AstrologyMode.western);
    expect(
      draft!.question,
      'How is North Node in Leo in House 2, at Lunar mansion Al-Zubana, '
      'Quarter 3, influencing my birth chart?',
    );
    expect(draft!.question, isNot(contains('Nakshatra')));
    expect(draft!.quote, contains('Al-Zubana'));
  });

  testWidgets('missing planetary facts stay unavailable in the question', (
    tester,
  ) async {
    ConversationDraftArgs? draft;
    await pumpPlanetDetail(
      tester,
      detail: const LifeMapPlanetDetail(
        mode: AstrologyMode.vedic,
        planet: VedicPartnerChartPlanet(planet: AstrologyPlanet.moon),
      ),
      onDraft: (value) => draft = value,
    );
    await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
    await tester.tap(find.byKey(ChartKey.planetAskPriest));
    await tester.pumpAndSettle();
    expect(
      draft!.question,
      'Mặt Trăng ở cung — nằm trong Nhà — và đang ở Nakshatra —, '
      'Pada — đang tác động gì ở bản đồ sao của tôi?',
    );
    expect(draft!.question, isNot(contains('null')));
  });

  testWidgets('back returns to Life Map when opened without history', (
    tester,
  ) async {
    final router = await pumpPlanetDetail(tester);
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.lifeMap);
    expect(find.byKey(ChartKey.planetDetail), findsNothing);
  });

  for (final (size, scale, locale) in [
    (const Size(320, 640), 1.5, const Locale('vi')),
    (const Size(320, 640), 2.0, const Locale('en')),
    (const Size(390, 844), 1.0, const Locale('en')),
    (const Size(430, 932), 1.0, const Locale('vi')),
    (const Size(844, 390), 2.0, const Locale('en')),
    (const Size(1024, 768), 1.0, const Locale('vi')),
  ]) {
    testWidgets('detail adapts at $size, scale $scale, locale $locale', (
      tester,
    ) async {
      await pumpPlanetDetail(
        tester,
        detail: westernRahuFixture,
        size: size,
        scale: scale,
        locale: locale,
      );
      final subtitle = tester.getRect(
        find.byKey(ChartKey.planetDetailSubtitle),
      );
      final art = tester.getRect(find.byKey(ChartKey.planetDetailArt));
      expect(subtitle.top, greaterThanOrEqualTo(art.bottom + 16));
      expect(art.center.dx, closeTo(size.width / 2, 0.1));
      expect(art.right, lessThanOrEqualTo(size.width));
      for (final role in _westernRoles) {
        final value = tester.getRect(
          find.byKey(ChartKey.planetPlacement(role)),
        );
        expect(value.left, greaterThanOrEqualTo(0));
        expect(value.right, lessThanOrEqualTo(size.width));
      }
      await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
      await tester.pumpAndSettle();
      expect(
        find
            .byKey(ChartKey.planetAskPriest)
            .hitTestable(at: const Alignment(-0.9, -0.9)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('each classic planet has its own art and keywords', (
    tester,
  ) async {
    final keywords = <String?>{};
    for (final planet in [
      AstrologyPlanet.sun,
      AstrologyPlanet.moon,
      AstrologyPlanet.mercury,
      AstrologyPlanet.venus,
      AstrologyPlanet.mars,
      AstrologyPlanet.jupiter,
      AstrologyPlanet.saturn,
      AstrologyPlanet.rahu,
      AstrologyPlanet.ketu,
    ]) {
      await pumpPlanetDetail(
        tester,
        detail: LifeMapPlanetDetail(
          mode: AstrologyMode.vedic,
          planet: VedicPartnerChartPlanet(planet: planet),
        ),
      );
      final l10n = _l10n(tester);
      expect(
        _text(tester, AppBarWrapperKey.title),
        planet.displayName(l10n, mode: AstrologyMode.vedic),
      );
      final art = tester.widget<Image>(find.byKey(ChartKey.planetDetailArt));
      expect(
        (art.image as AssetImage).assetName,
        planet == AstrologyPlanet.moon
            ? 'assets/images/lifemap/planet_detail_moon.webp'
            : planet.orbitArt!.image.path,
      );
      keywords.add(_text(tester, ChartKey.planetKeyword('primary')));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    expect(keywords, hasLength(9));
  });

  testWidgets('a body without artwork keeps its facts and no placeholder', (
    tester,
  ) async {
    await pumpPlanetDetail(
      tester,
      detail: const LifeMapPlanetDetail(
        mode: AstrologyMode.western,
        house: 7,
        planet: WesternPartnerChartPlanet(planet: AstrologyPlanet.pluto),
      ),
    );
    expect(find.byKey(ChartKey.planetDetailArt), findsNothing);
    expect(_text(tester, ChartKey.planetKeyword('primary')), isNotEmpty);
    expect(_text(tester, ChartKey.planetPlacement('house')), '7');
    expect(tester.takeException(), isNull);
  });
}

String? _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data;

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byKey(ChartKey.planetDetail)))!;

Future<GoRouter> pumpPlanetDetail(
  WidgetTester tester, {
  LifeMapPlanetDetail detail = vedicSunFixture,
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
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: Routes.lifeMapPlanetDetail,
    routes: [
      GoRoute(
        path: Routes.lifeMapPlanetDetail,
        builder: (_, _) => BlocProvider.value(
          value: basicInfo,
          child: LifeMapPlanetDetailScreen(detail: detail),
        ),
      ),
      GoRoute(path: Routes.lifeMap, builder: (_, _) => const Scaffold()),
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
  if (basicInfoRepository?.pendingPlanets != null) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
  return router;
}
