// Controlled capture of the production detail screens without live user data.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/transit_orbit_detail_screen.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_backdrop.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:lifelight/presentation/nav_chart/life_map_house_detail_screen.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen.dart';

import '../support/fake_life_map_basic_info_repository.dart';

void main() {
  final router = GoRouter(
    initialLocation: Routes.lifeMap,
    routes: [
      GoRoute(
        path: '/node-transit',
        builder: (_, _) => Scaffold(
          body: HomeTransitOrbitScope(
            sections: [
              for (final planet in [AstrologyPlanet.rahu, AstrologyPlanet.ketu])
                TransitEvent(
                  id: '${planet.name}-capture',
                  planet: planet,
                  type: TransitEventType.signChange,
                  sign: ZodiacSign.leo,
                  nakshatra: 'Magha',
                  occursAt: DateTime(2026, 10, 17),
                  title: 'A changing rhythm',
                  description: 'A controlled transit fixture for node artwork.',
                ),
            ],
            child: Stack(
              fit: StackFit.expand,
              children: [
                const HomeTransitOrbitBackdrop(),
                Builder(
                  builder: (context) => HomeTransitOrbit(
                    onViewDetail: (event) => Navigator.of(
                      context,
                    ).push(TransitOrbitDetailScreen.route(event)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.lifeMap,
        builder: (context, _) => Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final planet in [
                  AstrologyPlanet.rahu,
                  AstrologyPlanet.ketu,
                ])
                  TextButton(
                    onPressed: () => context.push<void>(
                      Routes.lifeMapPlanetDetail,
                      extra: LifeMapPlanetDetail(
                        mode: AstrologyMode.western,
                        house: 8,
                        planet: WesternPartnerChartPlanet(
                          planet: planet,
                          sign: ZodiacSign.capricorn,
                          degree: '20°14′',
                          lunarMansion: 'Al-Zubana',
                          mansionQuarter: 3,
                        ),
                      ),
                    ),
                    child: Text('Open ${planet.name}'),
                  ),
                TextButton(
                  onPressed: () =>
                      context.push<void>(Routes.lifeMapHouseDetail),
                  child: const Text('Open house'),
                ),
                TextButton(
                  onPressed: () => context.push<void>('/node-transit'),
                  child: const Text('Open node transit'),
                ),
              ],
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.lifeMapPlanetDetail,
        builder: (_, state) => BlocProvider(
          create: (_) =>
              LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository()),
          child: LifeMapPlanetDetailScreen(
            detail: state.extra! as LifeMapPlanetDetail,
          ),
        ),
      ),
      GoRoute(
        path: Routes.lifeMapHouseDetail,
        builder: (_, _) => BlocProvider(
          create: (_) =>
              LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository()),
          child: const LifeMapHouseDetailScreen(
            detail: LifeMapHouseDetail(
              mode: AstrologyMode.western,
              number: 8,
              sign: ZodiacSign.capricorn,
              planets: [
                WesternPartnerChartPlanet(planet: AstrologyPlanet.rahu),
                WesternPartnerChartPlanet(planet: AstrologyPlanet.ketu),
              ],
            ),
          ),
        ),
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
