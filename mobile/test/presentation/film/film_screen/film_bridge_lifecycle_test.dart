import 'dart:async';

import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_chart_identity.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
// Fakes for the existing webview_flutter platform implementation.
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import '../../../support/fake_lifemap_chart_repository.dart';
import '../../../support/test_auth_bloc.dart';

void main() {
  testWidgets('a superseded cached chart send cannot fail a refreshed film', (
    tester,
  ) async {
    final remote = Completer<void>();
    final refreshed = _chart('12°00′');
    final repository = FakeLifeMapChartRepository(chart: refreshed)
      ..cachedChart = (chart: _chart('10°00′'))
      ..pendingLoad = remote.future;
    final film = _FilmRepository();
    try {
      final web = await _open(tester, repository, film);
      web.ready();
      await _until(tester, () => web.chartAttempts.length == 1);

      remote.complete();
      await _until(
        tester,
        () => identical(
          tester
              .element(find.byKey(FilmKey.screen))
              .read<LifeMapChartBloc>()
              .state
              .chart,
          refreshed,
        ),
      );
      await tester.pump();
      web.chartAttempts.first.completeError(
        PlatformException(code: 'FWFEvaluateJavaScriptError'),
      );
      await _until(tester, () => web.chartAttempts.length == 2);
      web.chartAttempts.last.complete();
      await _until(tester, () => web.manifestAttempts == 1);

      expect(find.byKey(FilmKey.loadError), findsNothing);
      expect(find.byKey(FilmKey.loading), findsNothing);
      expect(film.requests, 1);
    } finally {
      if (!remote.isCompleted) remote.complete();
      await _close(tester);
    }
  });

  testWidgets(
    'duplicate WebView readiness does not reinstall a pending chart',
    (tester) async {
      final film = _FilmRepository();
      final web = await _open(
        tester,
        FakeLifeMapChartRepository(chart: _chart('10°00′')),
        film,
      );
      web.ready();
      await _until(tester, () => web.chartAttempts.length == 1);
      web.message('ready');
      web.message('ready');
      await tester.pump();
      web.completeSubsequentChartSends = true;
      web.chartAttempts.first.complete();
      await _until(tester, () => web.manifestAttempts == 1);

      expect(web.chartAttempts, hasLength(1));
      expect(film.requests, 1);
      expect(find.byKey(FilmKey.loadError), findsNothing);
      await _close(tester);
    },
  );

  testWidgets('retries the current chart send before requesting Film', (
    tester,
  ) async {
    final film = _FilmRepository();
    final web = await _open(
      tester,
      FakeLifeMapChartRepository(chart: _chart('10°00′')),
      film,
    );
    web.ready();
    await _until(tester, () => web.chartAttempts.length == 1);
    web.chartAttempts.first.completeError(
      PlatformException(code: 'FWFEvaluateJavaScriptError'),
    );
    await _until(tester, () => web.chartAttempts.length == 2);
    expect(film.requests, 0);
    web.chartAttempts.last.complete();
    await _until(tester, () => web.manifestAttempts == 1);
    expect(film.requests, 1);
    expect(find.byKey(FilmKey.loadError), findsNothing);
    await _close(tester);
  });

  testWidgets('a refresh with the same Film payload reuses the pending send', (
    tester,
  ) async {
    final remote = Completer<void>();
    final refreshed = _chart('10°00′', meaning: 'Refreshed house meaning');
    final repository = FakeLifeMapChartRepository(chart: refreshed)
      ..cachedChart = (chart: _chart('10°00′'))
      ..pendingLoad = remote.future;
    final film = _FilmRepository();
    try {
      final web = await _open(tester, repository, film);
      web.ready();
      await _until(tester, () => web.chartAttempts.length == 1);
      remote.complete();
      await _until(
        tester,
        () => identical(
          tester
              .element(find.byKey(FilmKey.screen))
              .read<LifeMapChartBloc>()
              .state
              .chart,
          refreshed,
        ),
      );
      web.completeSubsequentChartSends = true;
      web.chartAttempts.first.complete();
      await _until(tester, () => web.manifestAttempts == 1);
      expect(web.chartAttempts, hasLength(1));
      expect(film.requests, 1);
      expect(find.byKey(FilmKey.loadError), findsNothing);
    } finally {
      if (!remote.isCompleted) remote.complete();
      await _close(tester);
    }
  });

  for (final cached in [false, true]) {
    testWidgets(
      'retries a transient ${cached ? 'cached' : 'fresh'} manifest send',
      (tester) async {
        final film = _FilmRepository();
        final cache = cached ? _ManifestCache() : null;
        final web = await _open(
          tester,
          FakeLifeMapChartRepository(chart: _chart('10°00′')),
          film,
          cache: cache,
        );
        web.manifestFailures = 1;
        web.ready();
        await _until(tester, () => web.chartAttempts.length == 1);
        web.chartAttempts.first.complete();
        await _until(tester, () => web.manifestAttempts > 0);
        await tester.pump();

        expect(web.manifestAttempts, 2);
        expect(film.requests, cached ? 0 : 1);
        expect(find.byKey(FilmKey.loadError), findsNothing);
        expect(find.byKey(FilmKey.loading), findsNothing);
        await _close(tester);
      },
    );
  }

  testWidgets('a persistent bridge failure exposes the existing Retry action', (
    tester,
  ) async {
    final film = _FilmRepository();
    final web = await _open(
      tester,
      FakeLifeMapChartRepository(chart: _chart('10°00′')),
      film,
    );
    web.manifestFailures = 3;
    web.ready();
    await _until(tester, () => web.chartAttempts.length == 1);
    web.chartAttempts.first.complete();
    await _until(
      tester,
      () => find.byKey(FilmKey.loadError).evaluate().isNotEmpty,
    );
    expect(web.manifestAttempts, 2);
    expect(film.requests, 1);
    expect(find.byKey(FilmKey.retryButton), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a terminated renderer is replaced and reuses the validated Film', (
    tester,
  ) async {
    final film = _FilmRepository();
    final web = await _open(
      tester,
      FakeLifeMapChartRepository(chart: _chart('10°00′')),
      film,
    );
    final platform = WebViewPlatform.instance as _FakeWebViewPlatform;
    web.ready();
    await _until(tester, () => web.chartAttempts.length == 1);
    web.chartAttempts.first.complete();
    await _until(tester, () => web.manifestAttempts == 1);
    web.message(
      '{"type":"narration.prepare","filmId":"film-bridge",'
      '"chartKey":"film-bridge","readings":[],"readingDetails":[]}',
    );
    await tester.pump();
    web.terminate();
    await _until(tester, () => !identical(platform.controller, web));
    final recovered = platform.controller!;
    await _until(tester, () => recovered.requestLoaded);
    expect(recovered.uri.queryParameters['recovery'], '1');
    expect(find.byKey(FilmKey.loadError), findsNothing);
    recovered.ready();
    await _until(tester, () => recovered.chartAttempts.length == 1);
    recovered.chartAttempts.first.complete();
    await _until(tester, () => recovered.manifestAttempts == 1);
    expect(film.requests, 1);
    web.terminate(); // A late native callback from the old document is ignored.
    await tester.pump();
    expect(identical(platform.controller, recovered), isTrue);
    expect(find.byKey(FilmKey.loadError), findsNothing);
    recovered.terminate();
    await _until(
      tester,
      () => find.byKey(FilmKey.loadError).evaluate().isNotEmpty,
    );
    expect(find.byKey(FilmKey.retryButton), findsOneWidget);
    expect(identical(platform.controller, recovered), isTrue);
    await tester.tap(find.byKey(FilmKey.retryButton));
    await _until(tester, () => !identical(platform.controller, recovered));
    final manual = platform.controller!;
    await _until(tester, () => manual.requestLoaded);
    expect(manual.uri.queryParameters['recovery'], '1');
    manual.ready();
    await _until(tester, () => manual.chartAttempts.length == 1);
    manual.chartAttempts.first.complete();
    await _until(tester, () => manual.manifestAttempts == 1);
    expect(film.requests, 1);
    expect(find.byKey(FilmKey.loadError), findsNothing);
    await _close(tester);
  });

  testWidgets(
    'renderer recovery does not wait for an abandoned JavaScript evaluation',
    (tester) async {
      final film = _FilmRepository();
      final web = await _open(
        tester,
        FakeLifeMapChartRepository(chart: _chart('10°00′')),
        film,
      );
      final platform = WebViewPlatform.instance as _FakeWebViewPlatform;
      web.ready();
      await _until(tester, () => web.chartAttempts.length == 1);
      // The terminated platform view never answers this setChart operation.
      web.terminate();
      await _until(tester, () => !identical(platform.controller, web));
      final replacement = platform.controller!;
      await _until(tester, () => replacement.requestLoaded);
      replacement.ready();
      await _until(tester, () => replacement.chartAttempts.length == 1);
      replacement.chartAttempts.first.complete();
      await _until(tester, () => replacement.manifestAttempts == 1);
      expect(film.requests, 1);
      expect(find.byKey(FilmKey.loadError), findsNothing);
      web.chartAttempts.first
          .complete(); // A very late old evaluation is harmless.
      await tester.pump();
      expect(film.requests, 1);
      await _close(tester);
    },
  );
}

WesternPartnerChartResult _chart(String degree, {String? meaning}) =>
    WesternPartnerChartResult(
      ascendant: const WesternPartnerChartAscendant(sign: ZodiacSign.libra),
      houses: [
        WesternPartnerChartHouse(
          house: 1,
          sign: ZodiacSign.libra,
          houseLord: AstrologyPlanet.venus,
          meaning: meaning,
          planets: [
            WesternPartnerChartPlanet(
              planet: AstrologyPlanet.moon,
              sign: ZodiacSign.libra,
              degree: degree,
              lunarMansion: 'The Coral',
              mansionQuarter: 3,
            ),
          ],
        ),
      ],
    );

final _user = UserEntity(
  id: 'film-bridge-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  mode: AstrologyMode.western,
  accessMode: AccessMode.lifeMap,
  birthDate: DateTime(1990),
  birthHour: 6,
  birthMinute: 30,
  birthTimezone: 'UTC',
);

final _manifest = FilmManifest(
  filmId: 'film-bridge',
  locale: 'en',
  mode: AstrologyMode.western,
  chartRevision: 'revision',
  dashaAsOf: '2026-12-22',
  registryVersion: '1.0',
  policyVersion: '1.0',
  knowledgeVersion: 'test',
  readings: [],
);

Future<_FakeController> _open(
  WidgetTester tester,
  FakeLifeMapChartRepository chartRepository,
  _FilmRepository film, {
  _ManifestCache? cache,
}) async {
  final previous = WebViewPlatform.instance;
  final platform = _FakeWebViewPlatform();
  WebViewPlatform.instance = platform;
  addTearDown(() {
    if (previous != null) WebViewPlatform.instance = previous;
  });
  final auth = TestAuthBloc(user: _user);
  final chart = LifeMapChartBloc(chartRepository)
    ..add(const LifeMapChartEvent.started());
  addTearDown(auth.close);
  addTearDown(chart.close);
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<LifeMapChartBloc>.value(value: chart),
      ],
      child: RepositoryProvider<IFilmPlaybackCache?>.value(
        value: cache,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FilmScreen(
                chartIdentity: filmChartIdentity(_user),
                isActive: true,
                repository: film,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await _until(
    tester,
    () => platform.loaded.isCompleted && chart.state.chart != null,
  );
  return platform.controller!;
}

Future<void> _until(WidgetTester tester, bool Function() condition) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    if (condition()) return;
    // Let the real loopback server complete its I/O as the test pumps frames.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 10));
  }
  fail('Film bridge did not reach the expected state');
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
}

final class _FilmRepository implements IFilmRepository {
  int requests = 0;

  @override
  Stream<FilmManifest> watch({
    required AstrologyMode mode,
    required String locale,
    bool retry = false,
  }) {
    requests++;
    return Stream.value(_manifest);
  }
}

final class _ManifestCache implements IFilmPlaybackCache {
  @override
  Future<FilmManifest?> readManifest(
    String owner,
    String slot,
    String chart,
  ) async => _manifest;

  @override
  Future<void> writeManifest(
    String owner,
    String slot,
    String chart,
    FilmManifest manifest,
  ) async {}

  @override
  Future<Uint8List?> readNarration(String owner, String slot) async => null;

  @override
  Future<void> writeNarration(
    String owner,
    String slot,
    Uint8List bytes,
  ) async {}

  @override
  Future<void> clearOwner({required String ownerUserId}) async {}
}

final class _FakeWebViewPlatform extends WebViewPlatform {
  final loaded = Completer<void>();
  _FakeController? controller;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => controller = _FakeController(params, loaded);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => _FakeNavigation(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _FakeWidget(params);
}

final class _FakeController extends PlatformWebViewController {
  _FakeController(super.params, this.loaded) : super.implementation();

  final Completer<void> loaded;
  final chartAttempts = <Completer<void>>[];
  int manifestAttempts = 0;
  int manifestFailures = 0;
  bool completeSubsequentChartSends = false;
  late JavaScriptChannelParams _channel;
  late _FakeNavigation _navigation;
  late Uri _uri;
  bool requestLoaded = false;
  Uri get uri => _uri;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async {
    _channel = params;
  }

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {
    _navigation = handler as _FakeNavigation;
  }

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    _uri = params.uri;
    requestLoaded = true;
    if (!loaded.isCompleted) loaded.complete();
  }

  void ready() {
    _navigation.finished(_uri.toString());
    message('ready');
  }

  void message(String value) =>
      _channel.onMessageReceived(JavaScriptMessage(message: value));

  void terminate() => _navigation.error(
    const WebResourceError(
      errorCode: 2,
      description: 'Web content process terminated',
      errorType: WebResourceErrorType.webContentProcessTerminated,
      isForMainFrame: true,
    ),
  );

  @override
  Future<void> runJavaScript(String script) async {
    if (script.contains('AstaraFilm.setChart(')) {
      final attempt = Completer<void>();
      chartAttempts.add(attempt);
      if (completeSubsequentChartSends && chartAttempts.length > 1) {
        attempt.complete();
      }
      await attempt.future;
      message('chartRendered');
    } else if (script.contains('AstaraFilm?.setManifest?.(')) {
      manifestAttempts++;
      if (manifestFailures > 0) {
        manifestFailures--;
        throw PlatformException(code: 'FWFEvaluateJavaScriptError');
      }
    }
  }
}

final class _FakeNavigation extends PlatformNavigationDelegate {
  _FakeNavigation(super.params) : super.implementation();

  late PageEventCallback finished;
  late WebResourceErrorCallback error;

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async {}

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {
    finished = onPageFinished;
  }

  @override
  Future<void> setOnWebResourceError(
    WebResourceErrorCallback onWebResourceError,
  ) async {
    error = onWebResourceError;
  }
}

final class _FakeWidget extends PlatformWebViewWidget {
  _FakeWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
