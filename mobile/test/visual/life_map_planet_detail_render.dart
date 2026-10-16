import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/widgets/life_map_planet_detail_background.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen.dart';

import '../support/fake_life_map_basic_info_repository.dart';

const _boundary = ValueKey<String>('planetDetail.capture');

const _vedicSun = LifeMapPlanetDetail(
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

const _westernRahu = LifeMapPlanetDetail(
  mode: AstrologyMode.western,
  house: 2,
  planet: WesternPartnerChartPlanet(
    planet: AstrologyPlanet.rahu,
    sign: ZodiacSign.leo,
    degree: '3°41′',
    lunarMansion: 'Al-Zubana',
    mansionQuarter: 3,
    motion: PartnerChartPlanetMotion.retrograde,
    status: 'direct',
  ),
);

const _missingFacts = LifeMapPlanetDetail(
  mode: AstrologyMode.vedic,
  planet: VedicPartnerChartPlanet(planet: AstrologyPlanet.moon),
);

/// Representative API prose per fixture, long enough to show wrapping.
const _prose = {
  AstrologyPlanet.sun:
      'Mặt Trời tượng trưng cho bản ngã, sức sống và mục đích sống. Đây là '
      'nguồn năng lượng cốt lõi giúp bạn tỏa sáng, thể hiện bản thân và '
      'định hướng con đường phát triển của mình.',
  AstrologyPlanet.rahu:
      'The North Node points toward the experiences your soul is reaching '
      'for in this lifetime. It describes unfamiliar territory that brings '
      'growth when approached with curiosity rather than fear.',
  AstrologyPlanet.moon:
      'Mặt Trăng phản ánh cảm xúc, bản năng và nhu cầu được nuôi dưỡng.',
};

enum _Info { loaded, loading, failed, reference }

void main() {
  setUpAll(() async {
    final loader = FontLoader('Lora')
      ..addFont(
        File(
          'assets/fonts/Lora-Variable.ttf',
        ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
      );
    await loader.load();
  });

  testWidgets('capture controlled planet detail states', (tester) async {
    final digits = DateTime.now()
        .toIso8601String()
        .replaceAll(RegExp('[^0-9]'), '')
        .substring(0, 14);
    final timestamp = '${digits.substring(0, 8)}-${digits.substring(8)}';
    final directory = Directory(
      '../.ui-workspace/lifemap-planet-detail/app_screenshots',
    )..createSync(recursive: true);
    for (final (size, scale, device, locale, detail, info, state) in [
      (
        const Size(390, 877),
        1.0,
        'figma-390x877',
        const Locale('en'),
        const LifeMapPlanetDetail(
          mode: AstrologyMode.western,
          house: 12,
          planet: WesternPartnerChartPlanet(
            planet: AstrologyPlanet.moon,
            sign: ZodiacSign.aquarius,
            degree: '15’05',
            lunarMansion: 'The Healer',
            mansionQuarter: 3,
            motion: PartnerChartPlanetMotion.direct,
          ),
        ),
        _Info.reference,
        'moon-figma-reference',
      ),
      (
        const Size(390, 844),
        1.0,
        'iphone-14',
        const Locale('vi'),
        _vedicSun,
        _Info.loaded,
        'sun-loaded',
      ),
      (
        const Size(430, 932),
        1.0,
        'iphone-14-pro-max',
        const Locale('en'),
        _westernRahu,
        _Info.loaded,
        'north-node-loaded',
      ),
      (
        const Size(320, 640),
        1.5,
        'narrow-large-text',
        const Locale('vi'),
        _vedicSun,
        _Info.loaded,
        'sun-loaded',
      ),
      (
        const Size(390, 844),
        1.0,
        'iphone-14',
        const Locale('vi'),
        _vedicSun,
        _Info.loading,
        'sun-description-loading',
      ),
      (
        const Size(390, 844),
        1.0,
        'iphone-14',
        const Locale('en'),
        _vedicSun,
        _Info.failed,
        'sun-description-failed',
      ),
      (
        const Size(390, 844),
        1.0,
        'iphone-14',
        const Locale('vi'),
        _missingFacts,
        _Info.loaded,
        'moon-missing-facts',
      ),
    ]) {
      final language = locale.languageCode;
      final pending = Completer<LifeMapBasicInfoCatalog<AstrologyPlanet>>();
      final repository = FakeLifeMapBasicInfoRepository(language: language)
        ..failPlanets = info == _Info.failed
        ..pendingPlanets = info == _Info.failed ? null : pending;
      final basicInfo = LifeMapBasicInfoCubit(repository);
      tester.view
        ..devicePixelRatio = 3
        ..physicalSize = size * 3
        ..padding = FakeViewPadding(
          top: 132,
          bottom: info == _Info.reference ? 0 : 102,
        )
        ..viewPadding = FakeViewPadding(
          top: 132,
          bottom: info == _Info.reference ? 0 : 102,
        );
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: locale,
            localizationsDelegates: [
              if (info == _Info.reference)
                const _ReferenceLocalizationsDelegate(),
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: RepaintBoundary(
              key: _boundary,
              child: BlocProvider.value(
                value: basicInfo,
                child: LifeMapPlanetDetailScreen(detail: detail),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      if (info == _Info.loaded || info == _Info.reference) {
        final planet = detail.planet.planet!;
        pending.complete(
          LifeMapBasicInfoCatalog(
            mode: detail.mode,
            language: language,
            items: [
              LifeMapBasicInfo(
                id: planet,
                name: planet.name,
                meaning: info == _Info.reference
                    ? 'Mặt trăng tượng trưng cho cảm xúc, phản ứng bản năng và sự an toàn nội tâm. Hành tinh này mô tả điều đem lại an ủi và cách một người tìm sự chăm sóc, gắn bó.'
                    : _prose[planet]!,
              ),
            ],
          ),
        );
      }
      final context = tester.element(find.byKey(ChartKey.planetDetail));
      await tester.runAsync(
        () => Future.wait([
          precacheImage(
            Assets.images.transitOrbit.backgroundMoon.provider(),
            context,
          ),
          for (final asset in [
            Assets.images.lifemap.planetDetailBackground,
            Assets.images.lifemap.planetDetailMoon,
            Assets.images.lifemap.houseThemeStar,
            Assets.images.conversationComposeEmpty,
            Assets.images.transitOrbit.planetSun,
            Assets.images.transitOrbit.planetMoon,
            Assets.images.transitOrbit.planetRahu,
          ])
            precacheImage(asset.provider(), context),
        ]),
      );
      // The loading shimmer never settles; a fixed pump frames it.
      if (info == _Info.loading) {
        await tester.pump(const Duration(milliseconds: 400));
      } else {
        await tester.pumpAndSettle();
      }
      Future<void> capture(String part) async {
        final image = tester
            .renderObject<RenderRepaintBoundary>(find.byKey(_boundary))
            .toImageSync(pixelRatio: 3);
        await tester.runAsync(() async {
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '${directory.path}/planet-detail--$state-$part--$device--$language--${detail.mode.name}--$timestamp.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      await capture('top');
      if (info == _Info.reference) {
        final placements = find.byKey(ChartKey.planetPlacements);
        debugPrint(
          'Reference geometry: hero=${tester.getRect(find.byKey(ChartKey.planetDetailArt))}; pills=${tester.getRect(find.byKey(ChartKey.planetDetailSubtitle))}; about=${tester.getRect(find.byKey(ChartKey.planetAbout))}; prose=${tester.getRect(find.byKey(ChartKey.planetMeaning))}; divider=${tester.getRect(find.byKey(ChartKey.planetDivider))}; placements=${tester.getRect(placements)}; priest=${tester.getRect(find.byKey(ChartKey.planetAskPriest))}',
        );
      }
      if (info == _Info.loaded) {
        await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
        await tester.pumpAndSettle();
        await capture('placements-and-priest');
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await basicInfo.close();
    }
    tester.view.reset();
  });

  testWidgets('capture the isolated source sky and overlay star', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(1170, 2631);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: _boundary,
          child: LifeMapPlanetDetailBackground(),
        ),
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        Assets.images.lifemap.planetDetailBackground.provider(),
        tester.element(find.byKey(_boundary)),
      ),
    );
    await tester.pumpAndSettle();
    final image = tester
        .renderObject<RenderRepaintBoundary>(find.byKey(_boundary))
        .toImageSync(pixelRatio: 3);
    await tester.runAsync(() async {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(RegExp('[^0-9]'), '')
          .substring(0, 14);
      File(
        '../.ui-workspace/lifemap-planet-detail/app_screenshots/planet-background--source-layers--390x877--en--western--$timestamp.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    image.dispose();
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });
}

// Only this controlled fixture reproduces the prototype's mixed-language copy.
class _ReferenceLocalizations extends AppLocalizationsEn {
  @override
  String planetDetailKeywords(String planet) =>
      'Identity • Appearance • Life Path';

  @override
  String planetDetailAskPriestDescription(String planet) =>
      'Ask about House 1 in your chart and receive guidance from the Priest';
}

class _ReferenceLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _ReferenceLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      _ReferenceLocalizations();

  @override
  bool shouldReload(_ReferenceLocalizationsDelegate old) => false;
}
