// Controlled visual fixture; production screens and navigation, no network.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/auth/entities/access_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/chart_screen.dart';
import 'package:lifelight/presentation/nav_chart/life_map_screen.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import '../support/fake_life_map_basic_info_repository.dart';
import 'package:lifelight/presentation/nav_chart/life_map_house_detail_screen.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import '../support/fake_lifemap_chart_repository.dart';
import '../support/fake_rectification_repository.dart';
import '../support/test_auth_bloc.dart';

void main() => runApp(const LifeCyclesCaptureApp());

class LifeCyclesCaptureApp extends StatefulWidget {
  const LifeCyclesCaptureApp({this.repository, super.key});

  final ILifeMapChartRepository? repository;

  @override
  State<LifeCyclesCaptureApp> createState() => _LifeCyclesCaptureAppState();
}

class _LifeCyclesCaptureAppState extends State<LifeCyclesCaptureApp> {
  late final TestAuthBloc _auth;
  late final Map<InterpretationDomain, InterpretationDeepDiveBloc> _readings;
  late final GoRouter _router;
  final _basicInfo = LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository());
  final _selectedDomain = ValueNotifier(InterpretationDomain.summary);
  late final _repository =
      widget.repository ??
      (FakeLifeMapChartRepository(
          chart: VedicPartnerChartResult(
            lifePeriods: [
              for (var major = 0; major < 9; major++)
                ChartLifePeriod(
                  planet: AstrologyPlanet.values[major],
                  start: DateTime.utc(2010 + major * 10),
                  end: DateTime.utc(2020 + major * 10),
                  meaning: {
                    'vi': major.isEven
                        ? 'Một giai đoạn để quan sát nhịp sống và chăm sóc bản thân.'
                        : '**Định hướng của chu kỳ**\n\n'
                              'Dành thời gian cho những lựa chọn có ý nghĩa.\n\n'
                              '- Lắng nghe nhu cầu của bạn.\n'
                              '- Giữ nhịp sinh hoạt phù hợp.',
                  },
                  children: [
                    for (var sub = 0; sub < 9; sub++)
                      ChartLifePeriod(
                        planet: AstrologyPlanet.values[sub],
                        start: DateTime.utc(2010 + major * 10 + sub),
                        end: DateTime.utc(
                          2010 + major * 10 + (sub == 8 ? 10 : sub + 1),
                        ),
                        meaning: {
                          'vi':
                              'Nhịp ngắn hạn: **chú tâm** vào điều đang diễn ra.',
                        },
                      ),
                  ],
                ),
            ],
            houses: [
              for (var number = 1; number <= 12; number++)
                VedicPartnerChartHouse(
                  house: number,
                  sign: ZodiacSign.values[(number + 1) % 12],
                  meaning: _meanings[number - 1],
                  planets: [
                    if (number <= 9)
                      VedicPartnerChartPlanet(
                        planet: AstrologyPlanet.values[number - 1],
                        sign: ZodiacSign.values[(number + 1) % 12],
                        degree: '12°33′',
                        nakshatra: 'Revati',
                        pada: 3,
                      ),
                  ],
                ),
            ],
          ),
        )
        ..minorPeriods = [
          for (var minor = 0; minor < 9; minor++)
            ChartLifePeriod(
              planet: AstrologyPlanet.values[minor],
              start: DateTime.utc(2026).add(Duration(days: minor * 40)),
              end: minor == 8
                  ? DateTime.utc(2027)
                  : DateTime.utc(2026).add(Duration(days: (minor + 1) * 40)),
              meaning: {'vi': 'Chọn một bước nhỏ để bắt đầu hôm nay.'},
            ),
        ]);

  @override
  void initState() {
    super.initState();
    _auth = TestAuthBloc(
      user: const UserEntity(
        id: 'visual-chart-fixture',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        accessMode: AccessMode.lifeMap,
      ),
    );
    _readings = {
      for (final domain in InterpretationDomain.values)
        domain: InterpretationDeepDiveBloc(
          _EmptyReadings(),
          domain,
          const NoopAnalyticsService(),
        ),
    };
    _router = GoRouter(
      initialLocation: '/chart-fixture',
      routes: [
        GoRoute(
          path: '/chart-fixture',
          builder: (_, _) => HomeScaffold(
            selectedIndex: AppBottomNavDestination.chart.index,
            onNavigationTap: (_) {},
            body: ChartScreen(
              deepDiveBlocs: _readings,
              currentDomainNotifier: _selectedDomain,
              createRectificationEntry: () =>
                  RectificationEntryCubit(FakeRectificationRepository()),
              createLifeMapChart: () => LifeMapChartBloc(_repository),
              lifeCyclesNow: () => DateTime(2026, 6, 15, 10),
              onSynastryTap: () {},
            ),
          ),
        ),
        GoRoute(
          path: Routes.lifeMapHouseDetail,
          builder: (_, state) => BlocProvider.value(
            value: _basicInfo,
            child: LifeMapHouseDetailScreen(
              detail: state.extra! as LifeMapHouseDetail,
            ),
          ),
        ),
        GoRoute(
          path: Routes.lifeMap,
          builder: (_, _) => BlocProvider<LifeMapChartBloc>(
            create: (_) =>
                LifeMapChartBloc(_repository)
                  ..add(const LifeMapChartEvent.started()),
            child: const LifeMapScreen(),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _basicInfo.close();
    _auth.close();
    _selectedDomain.dispose();
    for (final reader in _readings.values) {
      reader.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (_, _) => BlocProvider<AuthBloc>.value(
      value: _auth,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    ),
  );
}

const _meanings = [
  'Bản thân / Cá tính',
  'Tài chính / Gia đình',
  'Giao tiếp / Anh chị em',
  'Nhà cửa / Nội tâm',
  'Sáng tạo / Con cái',
  'Công việc / Sức khỏe',
  'Hôn nhân / Đối tác',
  'Chuyển hóa / Bí mật',
  'Tri thức / Tâm linh',
  'Sự nghiệp / Vị thế',
  'Bạn bè / Mạng lưới',
  'Tiềm thức / Giải thoát',
];

final class _EmptyReadings implements IInterpretationRepository {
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
