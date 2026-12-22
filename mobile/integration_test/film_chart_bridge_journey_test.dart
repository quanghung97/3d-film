import 'dart:async';
import 'dart:io';

import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/film/film_manifest.dart';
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
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../test/support/fake_lifemap_chart_repository.dart';
import '../test/support/test_auth_bloc.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Film loads once and recovers a transient manifest bridge error', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final user = UserEntity(
      id: 'film-bridge-journey',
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
    final releaseChart = Completer<void>();
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(chart: _westernChart)
        ..pendingLoad = releaseChart.future,
    )..add(const LifeMapChartEvent.started());
    final film = _FilmRepository();
    addTearDown(auth.close);
    addTearDown(chart.close);
    addTearDown(() {
      if (!releaseChart.isCompleted) releaseChart.complete();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FilmScreen(
                chartIdentity: filmChartIdentity(user),
                isActive: true,
                repository: film,
              ),
            ),
          ),
        ),
      ),
    );
    final view = find.byKey(FilmKey.webView);
    await _until(tester, () async => view.evaluate().isNotEmpty);
    final web = WebViewController.fromPlatform(
      tester.widget<WebViewWidget>(view).platform.params.controller,
    );
    await _until(tester, () => _has(web, '!!window.AstaraFilm?.setChart'));
    // WKWebView reports a thrown JavaScript exception to Flutter. Exercise the
    // native recovery path while keeping actual voice synthesis out of this test.
    await web.runJavaScript('''
      (() => {
        const api = window.AstaraFilm;
        const send = window.AstaraFilmChannel.postMessage.bind(window.AstaraFilmChannel);
        window.bridgeJourney = { charts: 0, manifests: 0, prepared: false, rejected: false };
        const state = window.bridgeJourney;
        const setChart = api.setChart;
        api.setChart = (...args) => {
          if (++state.charts === 1) {
            send('ready');
            send('ready');
          }
          return setChart(...args);
        };
        const setManifest = api.setManifest;
        api.setManifest = (...args) => {
          state.manifests++;
          if (${Platform.isIOS} && state.manifests === 1) throw new Error('Transient bridge test');
          return setManifest(...args);
        };
        window.AstaraFilmChannel = { postMessage: raw => {
          if (raw.startsWith('{')) {
            const message = JSON.parse(raw);
            if (message.type === 'film.manifestRejected') state.rejected = true;
            if (message.type === 'narration.prepare' && message.filmId === 'bridge-journey') {
              state.prepared = true;
              return;
            }
          }
          send(raw);
        }};
      })();
    ''');
    releaseChart.complete();
    await _until(tester, () => _has(web, 'window.bridgeJourney.prepared'));
    expect(await _has(web, 'window.bridgeJourney.charts === 1'), isTrue);
    expect(
      await _has(
        web,
        'window.bridgeJourney.manifests === ${Platform.isIOS ? 2 : 1}',
      ),
      isTrue,
    );
    expect(await _has(web, '!window.bridgeJourney.rejected'), isTrue);
    expect(film.requests, 1);
    expect(find.byKey(FilmKey.loadError), findsNothing);
    expect(find.byKey(FilmKey.loading), findsNothing);
    if (const bool.fromEnvironment('CAPTURE_FILM_BRIDGE') && Platform.isIOS) {
      await _capture(web, tester);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'native ONNX Film resumes after renderer loss at the opening cut',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final user = UserEntity(
        id: 'film-renderer-recovery-journey',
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
      final auth = TestAuthBloc(user: user);
      final chart = LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: _westernChart),
      )..add(const LifeMapChartEvent.started());
      final manifestReady = Completer<void>();
      final film = _FilmRepository(waitForManifest: manifestReady.future);
      addTearDown(auth.close);
      addTearDown(chart.close);
      addTearDown(() {
        if (!manifestReady.isCompleted) manifestReady.complete();
      });
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<LifeMapChartBloc>.value(value: chart),
          ],
          child: ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.western,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: FilmScreen(
                  chartIdentity: filmChartIdentity(user),
                  isActive: true,
                  nativeChrome: true,
                  repository: film,
                ),
              ),
            ),
          ),
        ),
      );
      final view = find.byKey(FilmKey.webView);
      await _until(tester, () async => view.evaluate().isNotEmpty);
      final original = tester
          .widget<WebViewWidget>(view)
          .platform
          .params
          .controller;
      final web = WebViewController.fromPlatform(original);
      await _until(tester, () => _has(web, '!!window.AstaraFilm?.setChart'));
      await web.runJavaScript('''
      (() => {
        const api = window.AstaraFilm;
        const install = api.setNarrationPlan;
        const send = window.AstaraFilmChannel.postMessage.bind(window.AstaraFilmChannel);
        window.nativeFilmRendererCalls = 0;
        api.synthesizeVoice = () => { window.nativeFilmRendererCalls++; };
        api.setNarrationPlan = plan => { window.nativeFilmPlan = plan; install(plan); };
        window.AstaraFilmChannel = { postMessage: raw => {
          if (raw.startsWith('{')) {
            const event = JSON.parse(raw);
            if (event.type === 'film.playback') window.recoveryCheckpoint = event;
            if (event.type === 'film.ui') window.recoveryUi = event;
          }
          send(raw);
        }};
      })();
    ''');
      manifestReady.complete();
      await _until(
        tester,
        () => _has(
          web,
          'window.nativeFilmPlan?.voiceEngine === "kitten-tts-2-nano-int4" && '
          'window.nativeFilmPlan.segments.length >= 4 && '
          'window.recoveryUi?.playStatus === "ready"',
        ),
      );
      expect(await _has(web, 'window.nativeFilmRendererCalls === 0'), isTrue);
      final antialias = await _has(web, _canvasAntialias);
      if (const bool.fromEnvironment('CAPTURE_FILM_BRIDGE') && Platform.isIOS) {
        await _capture(web, tester, state: 'overview-before-renderer-loss');
      }
      await tester.tap(find.byKey(FilmKey.play));
      await _until(
        tester,
        () => _has(
          web,
          'window.recoveryCheckpoint?.opening === true && '
          'window.recoveryCheckpoint.seconds >= 22',
        ),
      );
      if (const bool.fromEnvironment('CAPTURE_FILM_BRIDGE') && Platform.isIOS) {
        await _capture(web, tester, state: 'before-renderer-loss');
      }
      try {
        await web.runJavaScript('''
        document.querySelector(".film-canvas canvas, canvas.film-canvas, canvas")
          ?.dispatchEvent(new Event("webglcontextlost", { cancelable: true }));
      ''');
      } on PlatformException {
        // The callback may remove the simulated lost renderer during evaluation.
      }
      await _until(
        tester,
        () async =>
            view.evaluate().isNotEmpty &&
            !identical(
              tester.widget<WebViewWidget>(view).platform.params.controller,
              original,
            ),
      );
      final recovered = WebViewController.fromPlatform(
        tester.widget<WebViewWidget>(view).platform.params.controller,
      );
      final recoveryTime = Stopwatch()..start();
      await _until(
        tester,
        () async => find.byKey(FilmKey.readingCaption).evaluate().isNotEmpty,
      );
      expect(recoveryTime.elapsed, lessThan(const Duration(seconds: 23)));
      expect(film.requests, 1);
      expect(find.byKey(FilmKey.loadError), findsNothing);
      expect(
        await _has(recovered, 'location.search.includes("recovery=1")'),
        isTrue,
      );
      if (const bool.fromEnvironment('CAPTURE_FILM_BRIDGE') && Platform.isIOS) {
        await _capture(recovered, tester, state: 'after-renderer-recovery');
      }
      final overview = find.byKey(FilmKey.viewOverview);
      await _until(
        tester,
        () async => overview.hitTestable().evaluate().isNotEmpty,
      );
      await tester.tap(overview);
      await _until(
        tester,
        () async => find.byKey(FilmKey.overview).evaluate().isNotEmpty,
      );
      if (const bool.fromEnvironment('CAPTURE_FILM_BRIDGE') && Platform.isIOS) {
        await _capture(
          recovered,
          tester,
          state: 'overview-after-renderer-recovery',
        );
      }
      expect(
        await _has(recovered, _canvasAntialias),
        antialias,
        reason: 'Recovery must preserve the original WebGL antialiasing.',
      );
      await _until(tester, () => _has(recovered, _canvasAtPreferredResolution));
      if (const bool.fromEnvironment('CAPTURE_FILM_BRIDGE') && Platform.isIOS) {
        await _capture(
          recovered,
          tester,
          state: 'overview-restored-resolution',
        );
      }
      expect(film.requests, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}

const _canvasSelector = '.film-canvas canvas, canvas.film-canvas';
const _canvasAntialias =
    'document.querySelector("$_canvasSelector")?.getContext("webgl2")'
    '?.getContextAttributes()?.antialias === true';
const _canvasAtPreferredResolution =
    '''
  (() => {
    const canvas = document.querySelector("$_canvasSelector");
    const preferred = Math.min(2, Math.max(1, window.devicePixelRatio));
    return canvas?.clientWidth > 0 && canvas.width >= canvas.clientWidth * preferred - 2;
  })()
''';

Future<void> _capture(
  WebViewController web,
  WidgetTester tester, {
  String state = 'after-bridge-recovery',
}) async {
  await web.runJavaScript('''
    window.bridgeCaptureReady = false;
    requestAnimationFrame(() => requestAnimationFrame(() => {
      window.bridgeCaptureReady = true;
    }));
  ''');
  await _until(tester, () => _has(web, 'window.bridgeCaptureReady'));
  final stamp = DateTime.now()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll('-', '')
      .replaceAll(':', '')
      .replaceFirst('T', '-');
  final name = 'film--$state--iphone-18-pro-max--en--western--$stamp';
  final directory = await getApplicationDocumentsDirectory();
  final bytes = await IntegrationTestWidgetsFlutterBinding.instance
      .takeScreenshot(name);
  await File('${directory.path}/$name.png').writeAsBytes(bytes, flush: true);
}

Future<bool> _has(WebViewController web, String condition) async =>
    (await web.runJavaScriptReturningResult(
      'Boolean($condition)',
    )).toString() ==
    'true';

Future<void> _until(
  WidgetTester tester,
  Future<bool> Function() condition,
) async {
  final timer = Stopwatch()..start();
  while (timer.elapsed < const Duration(seconds: 40)) {
    if (await condition()) return;
    await tester.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('Timed out waiting for the Film bridge');
}

final class _FilmRepository implements IFilmRepository {
  _FilmRepository({this.waitForManifest});

  final Future<void>? waitForManifest;
  int requests = 0;

  @override
  Stream<FilmManifest> watch({
    required AstrologyMode mode,
    required String locale,
    bool retry = false,
  }) async* {
    requests++;
    await waitForManifest;
    yield _manifest;
  }
}

const _westernChart = WesternPartnerChartResult(
  ascendant: WesternPartnerChartAscendant(
    sign: ZodiacSign.pisces,
    degree: '14°00′',
  ),
  houses: [
    WesternPartnerChartHouse(
      house: 1,
      sign: ZodiacSign.pisces,
      houseLord: AstrologyPlanet.jupiter,
    ),
    WesternPartnerChartHouse(
      house: 5,
      sign: ZodiacSign.cancer,
      planets: [
        WesternPartnerChartPlanet(
          planet: AstrologyPlanet.jupiter,
          sign: ZodiacSign.cancer,
          degree: '8°00′',
        ),
        WesternPartnerChartPlanet(
          planet: AstrologyPlanet.moon,
          sign: ZodiacSign.cancer,
          degree: '25°00′',
          lunarMansion: 'The Serpent Coil',
          mansionQuarter: 3,
        ),
      ],
    ),
  ],
);

const _placement = {'planet': 'jupiter', 'house': 5, 'sign': 'cancer'};
const _moon = {'planet': 'moon', 'nakshatra': 'Ashlesha', 'pada': 3};
final _manifest = FilmManifest(
  filmId: 'bridge-journey',
  locale: 'en',
  mode: AstrologyMode.western,
  chartRevision: 'revision',
  dashaAsOf: '2026-12-22',
  registryVersion: '1.0',
  policyVersion: '1.0',
  knowledgeVersion: 'test',
  readings: [
    _reading('sky', 'intro', 'intro', 'SKY', const {}),
    _reading('asc', 'intro', 'intro', 'ASC', const {
      'house': 1,
      'sign': 'pisces',
    }),
    _reading('lord', 'intro', 'intro', 'HOUSE_LORD', const {
      'ruledHouse': 1,
      'ruledSign': 'pisces',
      'lordPlanet': 'jupiter',
      'occupiedHouse': 5,
      'occupiedSign': 'cancer',
    }),
    _reading('moon', 'intro', 'intro', 'PLANET_HOUSE_SIGN', const {
      'planet': 'moon',
      'house': 5,
      'sign': 'cancer',
    }),
    for (final slot in ['identity', 'personality', 'strengths', 'weaknesses'])
      _reading(slot, 'overview', slot, 'PLANET_NAKSHATRA', _moon),
    _reading(
      'theme',
      'current_dasha',
      'dasha_theme',
      'PLANET_HOUSE_SIGN',
      _placement,
    ),
    _reading(
      'opportunities',
      'current_dasha',
      'dasha_opportunities',
      'SKY',
      const {},
    ),
    _reading(
      'challenges',
      'current_dasha',
      'dasha_challenges',
      'SKY',
      const {},
    ),
    _reading('outro', 'outro', 'outro', 'SKY', const {}),
  ],
);

FilmManifestReading _reading(
  String id,
  String section,
  String slot,
  String scene,
  Map<String, Object?> params,
) => FilmManifestReading(
  readingId: id,
  section: section,
  slot: slot,
  configurationId: 'cfg-$id',
  sceneType: scene,
  sceneParams: params,
  markdown: 'Your sky offers a new perspective.',
  evidenceIds: const [],
);
