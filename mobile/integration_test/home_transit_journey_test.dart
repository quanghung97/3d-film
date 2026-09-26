import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/transit/apis/transit_api.dart';
import 'package:lifelight/data/transit/repositories/transit_repository_impl.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_overview.dart';

import '../test/support/fake_transit_api.dart';

/// Home's transit section end to end: real Retrofit response envelope → real
/// `fromJson` → real repository → real bloc → real widgets, with only the
/// HTTP call itself faked.
///
/// The widget tests cover copy per mode against a repository double. This
/// journey exists for the layers those skip — envelope unwrapping, JSON
/// mapping, and DI resolution — which is where the "loads fine, renders
/// empty" bug actually lived.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Registers the production repository over a faked API, so everything
  /// below `TransitApi` is the real implementation.
  Future<FakeTransitApi> register(FakeTransitApi api) async {
    await sl.reset();
    sl
      ..registerSingleton<TransitApi>(api)
      ..registerLazySingleton<ITransitRepository>(
        () => TransitRepositoryImpl(sl<TransitApi>()),
      )
      ..registerFactory<HomeTransitBloc>(
        () => HomeTransitBloc(sl<ITransitRepository>()),
      );
    addTearDown(sl.reset);
    return api;
  }

  testWidgets('renders event and aspect rows from a real backend payload', (
    tester,
  ) async {
    await register(FakeTransitApi());

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(
      find.byKey(HomeKey.transitOverviewBanner),
      findsOneWidget,
      reason: 'the section stays once the feed lands',
    );
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(
      find.byKey(HomeKey.transitAspectCard(_oppositionId)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTitle(_oppositionId)),
          )
          .data,
      'Moon opposite Mercury',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTiming(_oppositionId)),
          )
          .data,
      startsWith('Peak at'),
      reason: 'western never calls a drishti timing "exact"',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens a transit detail from the decoded backend payload, then '
      'returns to the same Home row', (tester) async {
    final api = await register(FakeTransitApi());
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(HomeKey.transitCard('evt-moon')));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitDetailSheet), findsOneWidget);
    final reading = tester
        .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
        .data!;
    expect(reading, contains('Moon'));
    expect(reading, contains('Taurus'));
    expect(reading, isNot(contains('nakshatra')));
    expect(reading.toLowerCase(), isNot(contains('western')));
    expect(reading.toLowerCase(), isNot(contains('calculated')));
    expect(api.callCount, 1, reason: 'opening detail must reuse the Home feed');
    expect(api.lastRequestedMode, AstrologyMode.western);

    await tester.tap(find.byKey(HomeKey.transitDetailClose));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitDetailSheet), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
  });

  testWidgets('still renders when the backend predates the derived aspect '
      'field, instead of blanking the section', (tester) async {
    // The shipped regression: a required enum threw inside fromJson, the
    // repository rethrew it as ApiException, and the bloc hid everything.
    await register(
      FakeTransitApi(
        payload: FakeTransitApi.latestPayload(
          aspects: [
            FakeTransitApi.aspectJson(westernEquivalentAspectType: null),
          ],
        ),
      ),
    );

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(
      find.byKey(HomeKey.transitAspectCard(_oppositionId)),
      findsOneWidget,
      reason: 'the aspect row survives an absent display label',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTitle(_oppositionId)),
          )
          .data,
      'Moon aspects Mercury',
      reason: 'western falls back to neutral wording it can defend',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('names the drishti house in vedic mode from the same payload', (
    tester,
  ) async {
    await register(FakeTransitApi());

    await tester.pumpWidget(_harness(theme: AppTheme.vedic));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTitle(_oppositionId)),
          )
          .data,
      "Moon's 7th aspect on Mercury",
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTiming(_oppositionId)),
          )
          .data,
      startsWith('Exact at'),
      reason: 'vedic may say exact — it is the engine\'s own meaning',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders Vietnamese planet and sign names end to end', (
    tester,
  ) async {
    await register(FakeTransitApi());

    await tester.pumpWidget(_harness(locale: const Locale('vi')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTitle(_oppositionId)),
          )
          .data,
      'Mặt Trăng đối đỉnh Sao Thủy',
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-moon')))
          .data,
      contains('Mặt Trăng'),
      reason: 'the wire spelling "Moon" must never reach a Vietnamese screen',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty feed can be retried into rendered rows', (
    tester,
  ) async {
    final api = await register(
      FakeTransitApi(
        payload: FakeTransitApi.latestPayload(events: [], aspects: []),
      ),
    );

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
      'No transits to show right now. Try loading again later.',
    );
    api.payload = FakeTransitApi.latestPayload();
    await tester.tap(find.byKey(HomeKey.transitRetryButton));
    await tester.pumpAndSettle();

    expect(api.callCount, 2);
    expect(find.byKey(HomeKey.transitStatusMessage), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('failed network read can be retried through real mapping', (
    tester,
  ) async {
    final api = await register(
      FakeTransitApi(error: ApiException.customError(errorMessage: 'boom')),
    );

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
      "We couldn't load the transit overview. Please try again.",
    );
    api.error = null;
    await tester.tap(find.byKey(HomeKey.transitRetryButton));
    await tester.pumpAndSettle();

    expect(api.callCount, 2);
    expect(find.byKey(HomeKey.transitStatusMessage), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('reads the feed once per mount, not once per rebuild', (
    tester,
  ) async {
    final api = await register(FakeTransitApi());

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    await tester.pump();

    expect(api.callCount, 1);
  });
}

/// `pairKey:exactAtUtc` — the identity the aspect rows are keyed by.
const _oppositionId = 'Moon:Mercury:7th House:2026-09-21T02:50:00.000Z';

Widget _harness({ThemeData? theme, Locale? locale}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: theme ?? AppTheme.western,
    locale: locale ?? const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    navigatorKey: rootNavigatorKey,
    home: Scaffold(
      body: SingleChildScrollView(
        child: BlocProvider<HomeTransitBloc>(
          create: (_) =>
              sl<HomeTransitBloc>()
                ..add(const HomeTransitEvent.started(AstrologyMode.western)),
          child: const HomeTransitOverview(mode: AstrologyMode.western),
        ),
      ),
    ),
  ),
);
