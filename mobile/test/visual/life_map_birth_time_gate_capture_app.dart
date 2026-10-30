// Controlled production Chart -> Rectification UI, with no external services.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/scaffold/home_scaffold.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/chart_screen.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/rectification/intro/rectification_intro_screen.dart';

import '../support/fake_lifemap_chart_repository.dart';
import '../support/fake_rectification_repository.dart';
import '../support/test_auth_bloc.dart';

void main() {
  final fixture = LifeMapBirthTimeGateFixture();
  const captureState = String.fromEnvironment(
    'BIRTH_TIME_GATE_CAPTURE_STATE',
    defaultValue: 'summary',
  );
  if (captureState == 'career' || captureState == 'intro') {
    fixture.selectedDomain.value = InterpretationDomain.career;
  }
  runApp(LifeMapBirthTimeGateCaptureApp(fixture: fixture));
  if (captureState == 'intro') {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fixture.router.push(Routes.rectification);
    });
  }
}

/// Owns the real feature blocs/router and test-only external boundaries.
final class LifeMapBirthTimeGateFixture {
  LifeMapBirthTimeGateFixture()
    : auth = TestAuthBloc(
        user: const UserEntity(
          id: 'birth-time-gate-fixture',
          isNewUser: false,
          hasCompletedOnboarding: true,
          accessMode: AccessMode.lifeMap,
          mode: AstrologyMode.western,
          language: 'vi',
          // A stale answer must not grant access without actual hour/minute.
          birthTimeKnowledge: BirthTimeKnowledge.known,
          interests: [InterpretationDomain.career],
        ),
        ignoreStartup: true,
      ) {
    readings = {
      for (final domain in InterpretationDomain.values)
        domain: InterpretationDeepDiveBloc(
          interpretations,
          domain,
          const NoopAnalyticsService(),
        ),
    };
    router = GoRouter(
      initialLocation: chartLocation,
      routes: [
        GoRoute(
          path: chartLocation,
          builder: (_, _) => HomeScaffold(
            selectedIndex: AppBottomNavDestination.chart.index,
            onNavigationTap: (_) {},
            body: ChartScreen(
              deepDiveBlocs: readings,
              currentDomainNotifier: selectedDomain,
              createRectificationEntry: () =>
                  RectificationEntryCubit(FakeRectificationRepository()),
              createLifeMapChart: () => LifeMapChartBloc(chartRepository),
              lifeCyclesNow: () => DateTime(2026, 10, 29),
              onSynastryTap: () {},
            ),
          ),
        ),
        GoRoute(
          path: Routes.rectification,
          builder: (_, _) => const RectificationIntroScreen(),
        ),
        GoRoute(
          path: Routes.paywall,
          builder: (_, _) {
            paywallVisits++;
            return const Scaffold();
          },
        ),
      ],
    );
  }

  static const chartLocation = '/birth-time-gate-chart';

  final TestAuthBloc auth;
  final chartRepository = FakeLifeMapChartRepository();
  final interpretations = BirthTimeGateInterpretationRepository();
  final selectedDomain = ValueNotifier(InterpretationDomain.summary);
  late final Map<InterpretationDomain, InterpretationDeepDiveBloc> readings;
  late final GoRouter router;
  int paywallVisits = 0;

  Future<void> dispose() async {
    router.dispose();
    selectedDomain.dispose();
    await Future.wait([
      auth.close(),
      ...readings.values.map((bloc) => bloc.close()),
    ]);
  }
}

class LifeMapBirthTimeGateCaptureApp extends StatelessWidget {
  const LifeMapBirthTimeGateCaptureApp({required this.fixture, super.key});

  final LifeMapBirthTimeGateFixture fixture;

  @override
  Widget build(BuildContext context) => ScreenUtilPlusInit(
    // This is the app's design canvas, not a widget dimension to scale.
    designSize: const Size(390, 844),
    minTextAdapt: true,
    autoRebuild: false,
    builder: (_, _) => BlocProvider<AuthBloc>.value(
      value: fixture.auth,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: fixture.router,
      ),
    ),
  );
}

final class BirthTimeGateInterpretationRepository
    implements IInterpretationRepository {
  int getCalls = 0;
  int streamCalls = 0;

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) {
    getCalls++;
    throw StateError('Unknown birth-time fixture must not request a reading.');
  }

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) {
    streamCalls++;
    return const Stream.empty();
  }
}
