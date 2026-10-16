import 'package:lifelight/presentation/nav_chart/life_map_screen.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import '../support/fake_lifemap_chart_repository.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import '../support/fake_life_map_basic_info_repository.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_house_detail_screen.dart';

const _boundary = ValueKey<String>('houseDetail.capture');
const _fixture = LifeMapHouseDetail(
  mode: AstrologyMode.western,
  number: 8,
  sign: ZodiacSign.capricorn,
  planets: [
    WesternPartnerChartPlanet(
      planet: AstrologyPlanet.venus,
      degree: '26°08′',
      sign: ZodiacSign.capricorn,
      motion: PartnerChartPlanetMotion.direct,
    ),
    WesternPartnerChartPlanet(
      planet: AstrologyPlanet.mars,
      degree: '17°49′',
      sign: ZodiacSign.capricorn,
      motion: PartnerChartPlanetMotion.direct,
    ),
    WesternPartnerChartPlanet(
      planet: AstrologyPlanet.saturn,
      degree: '0°25′',
      sign: ZodiacSign.capricorn,
      motion: PartnerChartPlanetMotion.direct,
    ),
    WesternPartnerChartPlanet(
      planet: AstrologyPlanet.rahu,
      degree: '20°14′',
      sign: ZodiacSign.capricorn,
      motion: PartnerChartPlanetMotion.retrograde,
    ),
  ],
);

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

  testWidgets('capture controlled house detail states', (tester) async {
    final digits = DateTime.now()
        .toIso8601String()
        .replaceAll(RegExp('[^0-9]'), '')
        .substring(0, 14);
    final timestamp = '${digits.substring(0, 8)}-${digits.substring(8)}';
    final directory = Directory(
      '../.ui-workspace/lifemap-house-figma/app_screenshots',
    )..createSync(recursive: true);
    for (final (size, scale, name, locale, detail) in [
      (
        const Size(390, 959),
        1.0,
        'figma-phone',
        const Locale('en'),
        const LifeMapHouseDetail(
          mode: AstrologyMode.western,
          number: 1,
          sign: ZodiacSign.gemini,
          planets: [
            WesternPartnerChartPlanet(planet: AstrologyPlanet.rahu),
            WesternPartnerChartPlanet(planet: AstrologyPlanet.mars),
            WesternPartnerChartPlanet(planet: AstrologyPlanet.mercury),
          ],
        ),
      ),
      (
        const Size(390, 959),
        1.0,
        'lifemap-palette',
        const Locale('en'),
        _fixture,
      ),
      (const Size(390, 844), 1.0, 'phone', const Locale('vi'), _fixture),
      (
        const Size(320, 640),
        1.5,
        'narrow-large-text',
        const Locale('vi'),
        _fixture,
      ),
      (const Size(430, 932), 1.0, 'large-phone', const Locale('en'), _fixture),
      (
        const Size(390, 844),
        1.0,
        'phone',
        const Locale('vi'),
        const LifeMapHouseDetail(
          mode: AstrologyMode.western,
          number: 1,
          sign: ZodiacSign.aries,
          planets: [
            WesternPartnerChartPlanet(planet: AstrologyPlanet.sun),
            WesternPartnerChartPlanet(planet: AstrologyPlanet.mercury),
          ],
        ),
      ),
      (
        const Size(390, 844),
        1.0,
        'empty-house',
        const Locale('vi'),
        const LifeMapHouseDetail(
          mode: AstrologyMode.western,
          number: 1,
          planets: [],
        ),
      ),
    ]) {
      final basicInfo = LifeMapBasicInfoCubit(
        name == 'figma-phone'
            ? _FigmaBasicInfoRepository()
            : FakeLifeMapBasicInfoRepository(language: locale.languageCode),
      );
      tester.view
        ..devicePixelRatio = 3
        ..physicalSize = size * 3
        ..padding = const FakeViewPadding(top: 132, bottom: 102)
        ..viewPadding = const FakeViewPadding(top: 132, bottom: 102);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: _captureTheme(),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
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
                child: name == 'lifemap-palette'
                    ? BlocProvider(
                        create: (_) => LifeMapChartBloc(
                          FakeLifeMapChartRepository(
                            chart: WesternPartnerChartResult(
                              houses: [
                                for (final (index, sign)
                                    in ZodiacSign.values
                                        .where(
                                          (s) =>
                                              s != ZodiacSign.unknown &&
                                              s !=
                                                  ZodiacSign
                                                      .purvaBhadrapadaNakshatra,
                                        )
                                        .indexed)
                                  WesternPartnerChartHouse(
                                    house: index + 1,
                                    sign: sign,
                                  ),
                              ],
                            ),
                          ),
                        )..add(const LifeMapChartEvent.started()),
                        child: const LifeMapScreen(),
                      )
                    : LifeMapHouseDetailScreen(detail: detail),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(
        find.byKey(
          name == 'lifemap-palette'
              ? ChartKey.lifeMapScreen
              : ChartKey.houseDetail,
        ),
      );
      await tester.runAsync(
        () => Future.wait([
          precacheImage(
            Assets.images.transitOrbit.backgroundMoon.provider(),
            context,
          ),
          for (final asset in [
            Assets.images.lifemap.houseThemeStar,
            Assets.images.transitOrbit.planetSun,
            Assets.images.transitOrbit.planetMercury,
            Assets.images.transitOrbit.planetVenus,
            Assets.images.transitOrbit.planetMars,
            Assets.images.transitOrbit.planetSaturn,
            Assets.images.transitOrbit.planetRahu,
          ])
            precacheImage(asset.provider(), context),
        ]),
      );
      await tester.pumpAndSettle();
      Future<void> capture(String state) async {
        final image = tester
            .renderObject<RenderRepaintBoundary>(find.byKey(_boundary))
            .toImageSync(pixelRatio: 3);
        await tester.runAsync(() async {
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '${directory.path}/house-${detail.number}-detail--$state--$name--${locale.languageCode}--western--$timestamp.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      await capture('after-overview');
      await tester.ensureVisible(
        find.byKey(
          name == 'lifemap-palette'
              ? ChartKey.lifeMapHouse(12)
              : ChartKey.houseAskPriest,
        ),
      );
      await tester.pumpAndSettle();
      await capture('after-planets-and-priest');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await basicInfo.close();
    }
    tester.view.reset();
  });
}

class _FigmaBasicInfoRepository extends FakeLifeMapBasicInfoRepository {
  @override
  Future<LifeMapBasicInfoCatalog<AstrologyHouse>> loadHouses({
    required AstrologyMode mode,
  }) async => LifeMapBasicInfoCatalog(
    mode: mode,
    language: 'en',
    items: const [
      LifeMapBasicInfo(
        id: AstrologyHouse.first,
        name: 'House 1',
        meaning:
            'Nhà 1 tượng trưng cho bản sắc, phong thái và ấn tượng ban đầu. Nhà này mô tả cách một người tiếp cận trải nghiệm mới và thể hiện bản thân.',
      ),
    ],
  );
  @override
  Future<LifeMapBasicInfoCatalog<ZodiacSign>> loadSigns({
    required AstrologyMode mode,
  }) async => LifeMapBasicInfoCatalog(
    mode: mode,
    language: 'en',
    items: const [
      LifeMapBasicInfo(
        id: ZodiacSign.gemini,
        name: 'Gemini',
        meaning:
            'Song Ngư tượng trưng cho trí tưởng tượng, sự đồng cảm và nhạy cảm với tổng thể. Cung này phát triển khi đưa cảm hứng vào khuôn khổ thực tế và giữ ranh giới mềm mại rõ ràng.',
      ),
    ],
  );
}

ThemeData _captureTheme() => AppTheme.western;
