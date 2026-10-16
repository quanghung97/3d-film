// Controlled native capture of the production screen, without network/user data.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen.dart';

import '../support/fake_life_map_basic_info_repository.dart';

void main() {
  final router = GoRouter(
    initialLocation: Routes.lifeMapPlanetDetail,
    routes: [
      GoRoute(
        path: Routes.lifeMapPlanetDetail,
        builder: (_, _) => BlocProvider(
          create: (_) => LifeMapBasicInfoCubit(_PlanetCatalog()),
          child: const LifeMapPlanetDetailScreen(
            detail: LifeMapPlanetDetail(
              mode: AstrologyMode.western,
              house: 12,
              planet: WesternPartnerChartPlanet(
                planet: AstrologyPlanet.moon,
                sign: ZodiacSign.aquarius,
                degree: '15°05′',
                lunarMansion: 'The Healer',
                mansionQuarter: 3,
                motion: PartnerChartPlanetMotion.direct,
              ),
            ),
          ),
        ),
      ),
      GoRoute(path: Routes.lifeMap, builder: (_, _) => const Scaffold()),
      GoRoute(
        path: Routes.conversationList,
        builder: (_, _) => const Scaffold(),
      ),
    ],
  );
  runApp(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
}

class _PlanetCatalog extends FakeLifeMapBasicInfoRepository {
  @override
  Future<LifeMapBasicInfoCatalog<AstrologyPlanet>> loadPlanets({
    required AstrologyMode mode,
  }) async => LifeMapBasicInfoCatalog(
    mode: mode,
    language: 'vi',
    items: const [
      LifeMapBasicInfo(
        id: AstrologyPlanet.moon,
        name: 'Moon',
        meaning:
            'Mặt Trăng tượng trưng cho cảm xúc, phản ứng bản năng và sự an toàn nội tâm. '
            'Hành tinh này mô tả điều đem lại an ủi và cách một người tìm sự chăm sóc, gắn bó.',
      ),
    ],
  );
}
