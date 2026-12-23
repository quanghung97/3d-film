import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:astara/app/router/app_router.dart' show rootNavigatorKey;
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/common/scaffold/home_scaffold.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/data/film/film_playback_file_cache.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen.dart';
import 'package:astara/presentation/film/film_onnx_voice.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_chart_identity.dart';
import 'package:astara/presentation/nav_home/home_shell/widgets/home_sidebar.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:audio_session/audio_session.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../test/support/fake_lifemap_chart_repository.dart';
import '../test/support/test_auth_bloc.dart';

const _testVoiceLocale = String.fromEnvironment('FILM_VOICE_DEVICE_LOCALE');
const _filmFocus = '[data-film-focus-toggle]';
const _ashleshaArticle =
    'Ashlesha is the star of embrace, hidden wisdom, binding energy, and transformation. '
    'It is symbolized by a coiled serpent and associated with the power to inflict poison, '
    'dissolve poison, bind, release, and penetrate deeply.';
const _clearFilmSpace =
    '''
(() => {
  const viewport = document.querySelector('.stage').getBoundingClientRect();
  const exit = document.querySelector('$_filmFocus');
  if (exit?.getAttribute('aria-pressed') !== 'true') return false;
  const upper = exit.getBoundingClientRect();
  const transport = [...document.querySelectorAll('[data-film-focus-control]')]
    .find(button => button.getClientRects().length > 0);
  const lower = transport?.getBoundingClientRect();
  const hasBottomControl = lower && lower.top > viewport.height / 2;
  const clearTop = Math.max(upper.bottom, hasBottomControl ? 0 : lower?.bottom ?? 0);
  const clearBottom = hasBottomControl ? lower.top : viewport.bottom;
  return (clearBottom - clearTop) / viewport.height > 0.8 &&
    document.querySelector('.film-brand').getClientRects().length === 0 &&
    (document.querySelector('.film-view-segmented-control')?.getClientRects().length ?? 0) === 0;
})()
''';
const _voiceCases = [
  (
    'vi',
    'Giọng đọc',
    'tiny-voca-vi',
    24000,
    'Cung Mọc Song Ngư gợi mở một góc nhìn khác. Ngày 15 tháng 10, hãy nhìn lên bầu trời.',
  ),
  (
    'en',
    'Voice',
    'kitten-tts-2-nano-int4',
    24000,
    'Saoirse, your Moon is in Ashwini at 29°49′ in Pisces. Zyvar sees Mars at 1°01′ in Aries.',
  ),
  (
    'es',
    'Voz',
    'paradee',
    24000,
    'Tu ascendente está en Piscis. El 15 de octubre, mira el cielo.',
  ),
  (
    'fr',
    'Voix',
    'paradee',
    24000,
    'Votre ascendant est en Poissons. Le 15 octobre, observez le ciel.',
  ),
  ('zh', '旁白', 'piper-chaowen', 22050, '你的上升星座是双鱼座。10月15日，抬头看看天空中的木星。'),
  ('ja', '音声', 'tiny-voca-ja', 24000, 'あなたの上昇星座は魚座です。10月15日、夜空に木星を探しましょう。'),
  ('ko', '음성', 'ppaso', 22050, '당신의 상승궁은 물고기자리입니다. 10월 15일 밤하늘에서 목성을 찾아보세요.'),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a finished Film reopens and plays without its API or voice pack',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final directory = await Directory.systemTemp.createTemp(
        'film-replay-test',
      );
      final secure = _FilmCacheKeyStore();
      FilmPlaybackFileCache cache() => FilmPlaybackFileCache(
        () async => directory,
        ConversationCacheCipher(
          secure,
          keyPrefix: FilmPlaybackFileCache.keyPrefix,
        ),
      );
      final user = UserEntity(
        id: 'film-offline-replay',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        mode: AstrologyMode.western,
        accessMode: AccessMode.lifeMap,
        birthDate: DateTime(1990, 12, 2),
        birthHour: 6,
        birthMinute: 30,
        birthTimezone: 'America/Los_Angeles',
      );
      final auth = TestAuthBloc(user: user);
      addTearDown(auth.close);
      addTearDown(() => directory.delete(recursive: true));

      Future<WebViewController> open(
        _FilmRepository film,
        FilmVoicePackStore voice,
      ) async {
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: auth),
              BlocProvider<LifeMapChartBloc>(
                create: (_) => LifeMapChartBloc(
                  FakeLifeMapChartRepository(chart: _westernSunChart),
                )..add(const LifeMapChartEvent.started()),
              ),
              RepositoryProvider<IFilmPlaybackCache>.value(value: cache()),
            ],
            child: ScreenUtilPlusInit(
              designSize: const Size(390, 844),
              builder: (_, _) => MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.western,
                locale: const Locale('vi'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: FilmScreen(
                    nativeChrome: true,
                    isActive: true,
                    chartIdentity: filmChartIdentity(user),
                    repository: film,
                    voicePack: voice,
                    voiceBridgeFactory: FilmOnnxVoice.new,
                  ),
                ),
              ),
            ),
          ),
        );
        final key = find.byKey(FilmKey.webView);
        await _until(
          tester,
          'mounted the Film scene',
          () async => key.evaluate().isNotEmpty,
        );
        return WebViewController.fromPlatform(
          tester.widget<WebViewWidget>(key).platform.params.controller,
        );
      }

      Future<void> playExploreReading(WebViewController web) async {
        await web.runJavaScript('''
          const setSingle = window.AstaraFilm.setSingleNarrationPlan;
          window.AstaraFilm.setSingleNarrationPlan = plan => {
            window.offlineExploreReading = plan.readingId;
            setSingle(plan);
          };
        ''');
        await tester.tap(find.byKey(FilmKey.allReadings));
        final sun = find.byKey(FilmKey.readingEntry('body-sun'));
        await _until(tester, 'lists the Sun in Explore', () async {
          return sun.evaluate().isNotEmpty;
        });
        await tester.ensureVisible(sun);
        await tester.tap(sun);
        final play = find.byKey(FilmKey.play);
        await _until(tester, 'opens the Sun reading with Play', () async {
          return find.byKey(FilmKey.reading).evaluate().isNotEmpty &&
              play.hitTestable().evaluate().isNotEmpty;
        });
        await tester.tap(play);
        await _until(tester, 'starts the Sun reading', () {
          return _has(web, "window.offlineExploreReading === 'body-sun'");
        });
      }

      final film = _FilmRepository(_westernSunManifest);
      final web = await open(
        film,
        _PendingVietnameseVoicePack()..download.complete(),
      );
      await _until(
        tester,
        'requested the initial Film',
        () async => film.requests == 1,
      );
      final pcm = base64Encode(Uint8List(24000 * 2));
      await web.runJavaScript('''
      const originalClock = window.AstaraFilm.setNarrationClock;
      window.AstaraFilm.setNarrationClock = (...args) => {
        if (args[3]) window.exploreFinished = true;
        originalClock(...args);
      };
      window.AstaraFilm.synthesizeVoice = (id, locale, text) => {
        window.AstaraFilmChannel.postMessage(JSON.stringify({
          type: 'narration.voiceResult', id, sampleRate: 24000, pcm: '$pcm'
        }));
      };
      const setPlan = window.AstaraFilm.setNarrationPlan;
      window.AstaraFilm.setNarrationPlan = plan => {
        if (!plan.streaming) window.initialFilmId = plan.filmId;
        setPlan(plan);
      };
    ''');
      film.deliver.complete();
      await _until(
        tester,
        'cached the completed initial Film',
        () async =>
            await _has(web, "window.initialFilmId === 'western-sun-film'") &&
            await cache().readNarration(user.id, 'western.vi') != null,
      );
      await playExploreReading(web);
      await _until(
        tester,
        'finishes the first reading before closing Film',
        () async {
          return find.byKey(FilmKey.readingCaption).evaluate().isEmpty &&
              await _has(web, 'window.exploreFinished === true');
        },
      );
      await tester.pumpWidget(const SizedBox.shrink());

      final offline = _FilmRepository()..failFirstRequest = true;
      final unavailableVoice = _PendingVietnameseVoicePack();
      final replay = await open(offline, unavailableVoice);
      await _until(tester, 'restored Film without preparation', () async {
        final play = find.byKey(FilmKey.play);
        return play.hitTestable().evaluate().isNotEmpty &&
            find.byKey(FilmKey.playLoading).evaluate().isEmpty &&
            find.byKey(FilmKey.playStatus).evaluate().isEmpty &&
            await _has(replay, 'Boolean(window.AstaraFilm?.nativeAction)');
      });
      await replay.runJavaScript('''
        window.exploreOfflineSynthesis = 0;
        window.AstaraFilm.synthesizeVoice = () => {
          window.exploreOfflineSynthesis++;
        };
      ''');
      await playExploreReading(replay);
      expect(
        await _has(replay, 'window.exploreOfflineSynthesis === 0'),
        isTrue,
      );
      await tester.tap(find.byKey(FilmKey.viewOverview));
      await _until(tester, 'returns to Your Sky', () async {
        return find.byKey(FilmKey.overview).evaluate().isNotEmpty &&
            find.byKey(FilmKey.play).hitTestable().evaluate().isNotEmpty;
      });
      await replay.runJavaScript('''
        const setClock = window.AstaraFilm.setNarrationClock;
        window.AstaraFilm.setNarrationClock = (seconds, playing, ...rest) => {
          if (playing && seconds > 24.9) window.offlineFilmAudioStarted = true;
          setClock(seconds, playing, ...rest);
        };
      ''');
      await tester.tap(find.byKey(FilmKey.play));
      await _until(tester, 'plays the cached Film with audio', () async {
        return find.byKey(FilmKey.reading).evaluate().isNotEmpty &&
            await _has(replay, 'window.offlineFilmAudioStarted === true');
      });
      expect(offline.requests, 0);
      expect(unavailableVoice.downloadRequests, 0);
      await _captureNativeFilm('offline-replay', locale: 'vi');
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Birth chart downloads the default voice and plays locally', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    const voiceKey = 'film.voice.film-local-overview';
    final preferences = SharedPreferencesAsync();
    await preferences.remove(voiceKey);
    addTearDown(() => preferences.remove(voiceKey));
    final user = UserEntity(
      id: 'film-local-overview',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
      mode: AstrologyMode.western,
      accessMode: AccessMode.lifeMap,
      birthDate: DateTime(1990, 12, 2),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'America/Los_Angeles',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(chart: _westernSunChart),
    )..add(const LifeMapChartEvent.started());
    addTearDown(auth.close);
    addTearDown(chart.close);
    final film = _FilmRepository()..failFirstRequest = true;
    final voice = _PendingVietnameseVoicePack();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FilmScreen(
                nativeChrome: true,
                localOverview: true,
                isActive: true,
                chartIdentity: filmChartIdentity(user),
                repository: film,
                voicePack: voice,
                voiceBridgeFactory: FilmOnnxVoice.new,
              ),
            ),
          ),
        ),
      ),
    );

    final play = find.byKey(FilmKey.play);
    final status = find.byKey(FilmKey.playStatus);
    await _until(tester, 'prepares the on-device voice', () async {
      return play.hitTestable().evaluate().isNotEmpty &&
          status.evaluate().isNotEmpty &&
          tester.widget<Text>(status).data == 'Đang chuẩn bị lời dẫn…';
    });
    expect(film.requests, 0);
    await _until(tester, 'starts installing the default voice', () async {
      return voice.downloadRequests > 0;
    });
    expect(voice.downloadRequests, 1);
    final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
    final web = WebViewController.fromPlatform(view.platform.params.controller);
    await _until(tester, 'loads the first two planet models before Play', () {
      return _has(web, '''
        (() => {
          const assets = performance.getEntriesByType('resource')
            .map(({name}) => new URL(name).pathname);
          return assets.includes('/models/sun-hero.glb') &&
            assets.includes('/models/moon.glb');
        })()
      ''');
    });
    final pcm = base64Encode(Uint8List(24000 * 2 * 3));
    await web.runJavaScript('''
      window.__overviewVoices = [];
      window.AstaraFilm.synthesizeVoice = (id, locale, text) => {
        window.__overviewVoices.push({locale, text});
        window.AstaraFilmChannel.postMessage(JSON.stringify({
          type: 'narration.voiceResult', id, sampleRate: 24000, pcm: '$pcm'
        }));
      };
    ''');
    await tester.tap(play);
    expect(find.byKey(FilmKey.reading), findsNothing);
    await _captureNativeFilm('default-voice-preparing', locale: 'vi');
    voice.download.complete();

    final caption = find.byKey(FilmKey.readingCaption);
    await _until(tester, 'plays Vietnamese captions after one tap', () async {
      return caption.evaluate().isNotEmpty &&
          (tester.widget<Text>(caption).data ?? '').contains('Lá số của bạn');
    });
    expect(
      await _has(web, '''
        window.__overviewVoices.length === 4 &&
        window.__overviewVoices.every(({locale}) => locale === 'vi') &&
        window.__overviewVoices[2].text.includes('Mặt Trời') &&
        window.__overviewVoices[3].text.includes('Mặt Trăng')
      '''),
      isTrue,
    );
    expect(find.byKey(FilmKey.englishFallback), findsNothing);
    await _captureNativeFilm('local-overview-playing', locale: 'vi');
    await _until(tester, 'reaches the solar close-up', () async {
      final title = find.byKey(FilmKey.readingTitle);
      return title.evaluate().isNotEmpty &&
          tester.widget<Text>(title).data == 'Mặt Trời ở Sư Tử' &&
          await _has(
            web,
            "document.querySelector('.film-transition-solar') !== null",
          );
    });
    expect(
      await _has(
        web,
        "document.querySelector('.film-sun-closeup video') === null",
      ),
      isTrue,
      reason:
          'The portrait solar close-up uses the 3D scene without cropping a landscape video',
    );
    if (const bool.fromEnvironment('CAPTURE_FILM_HOME')) {
      await _until(tester, 'presents the solar close-up after its flare', () {
        return _has(web, '''
          document.querySelector('.film-transition-solar')?.getAnimations()
            .some(animation => animation.playState === 'finished') === true
        ''');
      });
      await _captureNativeFilm('sun-zoom', locale: 'vi');
    }
    await _until(tester, 'continues from the Sun to the Moon', () async {
      final title = find.byKey(FilmKey.readingTitle);
      return title.evaluate().isNotEmpty &&
          tester.widget<Text>(title).data == 'Mặt Trăng ở Cự Giải';
    });
    await _captureNativeFilm('after-moon', locale: 'vi');
    await tester.tap(find.byKey(FilmKey.viewOverview));
    await _until(tester, 'returns to Your Sky', () async {
      return find.byKey(FilmKey.overview).evaluate().isNotEmpty &&
          find.byKey(FilmKey.reading).evaluate().isEmpty;
    });
    await _captureNativeFilm('local-overview-returned', locale: 'vi');
    expect(film.requests, 0);
    expect(voice.downloadRequests, 1);
    expect(await preferences.getString(voiceKey), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Film explains generation and manifest failures while keeping Retry',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final user = UserEntity(
        id: 'film-generation-errors',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        mode: AstrologyMode.western,
        accessMode: AccessMode.lifeMap,
        birthDate: DateTime(1990, 12, 2),
        birthHour: 6,
        birthMinute: 30,
        birthTimezone: 'America/Los_Angeles',
      );
      final auth = TestAuthBloc(user: user);
      final chart = LifeMapChartBloc(
        FakeLifeMapChartRepository(chart: _westernChart),
      )..add(const LifeMapChartEvent.started());
      addTearDown(auth.close);
      addTearDown(chart.close);
      final source = _westernManifest;
      final film = _FilmRepository(
        FilmManifest(
          filmId: source.filmId,
          locale: 'vi',
          mode: source.mode,
          chartRevision: source.chartRevision,
          dashaAsOf: source.dashaAsOf,
          registryVersion: source.registryVersion,
          policyVersion: source.policyVersion,
          knowledgeVersion: source.knowledgeVersion,
          readings: [],
        ),
      )..firstFailure = const AppFailure(AppFailureReason.filmGenerationFailed);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<LifeMapChartBloc>.value(value: chart),
          ],
          child: ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp(
              navigatorKey: rootNavigatorKey,
              theme: AppTheme.western,
              debugShowCheckedModeBanner: false,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: FilmScreen(
                  nativeChrome: true,
                  isActive: true,
                  chartIdentity: filmChartIdentity(user),
                  repository: film,
                ),
              ),
            ),
          ),
        ),
      );
      final status = find.byKey(FilmKey.playStatus);
      final toast = find.byKey(FilmKey.generationErrorToast);
      Future<void> expectFailure(String label, String capture) async {
        await _until(
          tester,
          'shows $label with Retry',
          () async =>
              toast.evaluate().isNotEmpty &&
              tester.widget<Text>(toast).data!.contains(label) &&
              status.evaluate().isNotEmpty &&
              tester.widget<Text>(status).data == 'Thử tạo phim lại',
        );
        expect(toast, findsOneWidget);
        await _captureNativeFilm(capture, locale: 'vi');
      }

      await expectFailure('không tạo được Film', 'generation-error');
      await _until(
        tester,
        'dismisses the first error toast',
        () async => toast.evaluate().isEmpty,
      );
      await tester.tap(find.byKey(FilmKey.play));
      film.deliver.complete();
      await expectFailure('không khớp với lá số', 'invalid-manifest-error');
      expect(film.requests, 2);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Pending Film shows generation progress and explains Play', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final user = UserEntity(
      id: 'film-generation-progress',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
      mode: AstrologyMode.western,
      accessMode: AccessMode.lifeMap,
      birthDate: DateTime(1990, 12, 2),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'America/Los_Angeles',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(chart: _westernChart),
    )..add(const LifeMapChartEvent.started());
    addTearDown(auth.close);
    addTearDown(chart.close);
    // The manifest is never delivered, so Core generation stays pending.
    final film = _FilmRepository(_westernManifest);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            navigatorKey: rootNavigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FilmScreen(
                nativeChrome: true,
                isActive: true,
                chartIdentity: filmChartIdentity(user),
                repository: film,
                voicePack: _InstalledEnglishVoicePack(),
                voiceBridgeFactory: FilmOnnxVoice.new,
              ),
            ),
          ),
        ),
      ),
    );

    final play = find.byKey(FilmKey.play);
    final status = find.byKey(FilmKey.playStatus);
    final progress = find.byKey(FilmKey.playProgress);
    await _until(
      tester,
      'shows Film generation progress under its status',
      () async =>
          film.requests == 1 &&
          play.hitTestable().evaluate().isNotEmpty &&
          status.evaluate().isNotEmpty &&
          tester.widget<Text>(status).data == 'Đang tạo phim…' &&
          find.byKey(FilmKey.playLoading).evaluate().isNotEmpty &&
          progress.evaluate().isNotEmpty,
    );
    expect(tester.widget<LinearProgressIndicator>(progress).value, isNull);
    expect(
      tester.getTopLeft(progress).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(status).dy),
    );

    await tester.tap(play);
    final toast = find.byKey(FilmKey.playbackToast);
    await _until(
      tester,
      'explains that Film is still generating',
      () async =>
          toast.evaluate().isNotEmpty &&
          tester.widget<Text>(toast).data ==
              'Film đang được tạo. Film sẽ tự phát khi sẵn sàng.',
    );
    await _captureNativeFilm('generation-pending-progress', locale: 'vi');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Vietnamese Film retry rejects an English response', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    const voiceKey = 'film.voice.film-locale-mismatch';
    final preferences = SharedPreferencesAsync();
    await preferences.setString(voiceKey, 'vi');
    addTearDown(() => preferences.remove(voiceKey));
    final user = UserEntity(
      id: 'film-locale-mismatch',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
      mode: AstrologyMode.western,
      accessMode: AccessMode.lifeMap,
      birthDate: DateTime(1990, 12, 2),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'America/Los_Angeles',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(chart: _westernChart),
    )..add(const LifeMapChartEvent.started());
    addTearDown(auth.close);
    addTearDown(chart.close);
    // Simulate a backend returning the wrong language on Retry.
    final film = _FilmRepository(_westernManifest)..failFirstRequest = true;

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorKey: rootNavigatorKey,
            home: Scaffold(
              body: FilmScreen(
                nativeChrome: true,
                downloadMissingVoicePack: true,
                isActive: true,
                chartIdentity: filmChartIdentity(user),
                repository: film,
                voicePack: _InstalledEnglishVoicePack(),
                voiceBridgeFactory: FilmOnnxVoice.new,
              ),
            ),
          ),
        ),
      ),
    );

    final play = find.byKey(FilmKey.play);
    final fallback = find.byKey(FilmKey.englishFallback);
    await _until(
      tester,
      'shows the retry control after the Vietnamese request fails',
      () async {
        final status = find.byKey(FilmKey.playStatus);
        return film.requests == 1 &&
            play.hitTestable().evaluate().isNotEmpty &&
            status.evaluate().isNotEmpty &&
            tester.widget<Text>(status).data == 'Thử tạo phim lại';
      },
    );
    expect(film.locale, 'vi');
    expect(fallback, findsNothing);
    final error = find.byKey(FilmKey.generationErrorToast);
    await _until(
      tester,
      'dismisses the initial service error before retrying',
      () async => error.evaluate().isEmpty,
    );
    final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
    final web = WebViewController.fromPlatform(view.platform.params.controller);
    await web.runJavaScript('''
      window.localeMismatchSynthesisCalls = 0;
      window.AstaraFilm.synthesizeVoice = () => window.localeMismatchSynthesisCalls++;
    ''');
    await tester.tap(play);
    await _until(tester, 'starts a single Vietnamese retry', () async {
      return film.requests == 2 && film.retried && film.locale == 'vi';
    });
    film.deliver.complete();
    await _until(
      tester,
      'reports the language mismatch without playback',
      () async {
        return error.evaluate().isNotEmpty &&
            tester.widget<Text>(error).data ==
                AppLocalizations.of(tester.element(error))!.filmInvalidManifest;
      },
    );
    expect(find.byKey(FilmKey.englishFallback), findsNothing);
    expect(find.byKey(FilmKey.reading), findsNothing);
    expect(film.requests, 2);
    expect(
      await _has(web, 'window.localeMismatchSynthesisCalls === 0'),
      isTrue,
    );
    await _captureNativeFilm('mismatched-language-rejected', locale: 'vi');
    await _until(
      tester,
      'dismisses the language mismatch toast',
      () async => error.evaluate().isEmpty,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Native Vietnamese Explore keeps full Film playback on Your Sky', (
    tester,
  ) async {
    const realVoice = bool.fromEnvironment('FILM_VOICE_DEVICE_TEST');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final user = UserEntity(
      id: 'film-replay-journey',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
      mode: AstrologyMode.western,
      accessMode: AccessMode.lifeMap,
      birthDate: DateTime(1990, 12, 2),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'America/Los_Angeles',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(chart: _westernSunChart),
    )..add(const LifeMapChartEvent.started());
    final film = _FilmRepository(_westernSunManifest);
    final fakeVoice = _PendingVietnameseVoicePack()..download.complete();
    addTearDown(auth.close);
    addTearDown(chart.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FilmScreen(
                nativeChrome: true,
                isActive: true,
                chartIdentity: filmChartIdentity(user),
                repository: film,
                voicePack: realVoice ? FilmVoicePackStore() : fakeVoice,
                voiceBridgeFactory: realVoice ? null : FilmOnnxVoice.new,
                downloadMissingVoicePack: true,
              ),
            ),
          ),
        ),
      ),
    );
    await _until(
      tester,
      'mounted Film',
      () async =>
          find.byKey(FilmKey.webView).evaluate().isNotEmpty &&
          film.requests == 1,
    );
    final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
    final web = WebViewController.fromPlatform(view.platform.params.controller);
    final pcm = base64Encode(Uint8List(22050 * 2));
    await web.runJavaScript('''
        (() => {
          const channel = window.AstaraFilmChannel;
          const post = channel.postMessage.bind(channel);
          window.filmTestPlayedReadings = new Set();
          window.filmTestFullStarts = 0;
          window.filmTestStops = 0;
          window.filmTestSynthesisCalls = 0;
          window.AstaraFilmChannel = { postMessage: message => {
            if (message.startsWith('{')) {
              const state = JSON.parse(message);
              if (state.type === 'narration.playOpening' || state.type === 'narration.playFilm') window.filmTestFullStarts++;
              if (state.type === 'narration.stop') window.filmTestStops++;
              if (state.type === 'film.ui') {
                window.filmTestPlayback = state;
                if (state.reading) {
                  window.filmTestLastReading = [state.reading.id, state.playing];
                  if (state.playing && state.locked) window.filmTestPlayedReadings.add(state.reading.id);
                }
              }
            }
            post(message);
          }};
          const api = window.AstaraFilm;
          const setClock = api.setNarrationClock;
          api.setNarrationClock = (seconds, playing, rate, completed, ...args) => {
            const end = window.filmTestPlan?.totalDuration;
            if (end && window.filmTestPlayback?.view === 'closing' &&
                (completed || seconds >= end - 0.5)) {
              if (completed) window.filmTestClosingCompleted = true;
              // Simulate a platform clock that stops just before the planned end.
              setClock(end - 0.25, false, rate, completed);
            } else {
              setClock(seconds, playing, rate, completed, ...args);
            }
          };
          const setPlan = api.setNarrationPlan;
          api.setNarrationPlan = plan => { window.filmTestPlan = plan; setPlan(plan); };
          const retryNarration = api.retryNarration;
          api.retryNarration = () => {
            window.filmTestRetriedVoice = true;
            retryNarration();
          };
          const setSingle = api.setSingleNarrationPlan;
          api.setSingleNarrationPlan = plan => { window.__replayPlan = plan; setSingle(plan); };
          if (!$realVoice) api.synthesizeVoice = (id, locale, text) => {
            window.filmTestSynthesisCalls++;
            const reply = () => window.AstaraFilmChannel.postMessage(JSON.stringify({
              type: 'narration.voiceResult', id, sampleRate: 22050, pcm: '$pcm'
            }));
            if (window.testSentences && window.filmTestSynthesisCalls === 2) window.releaseSentence = reply;
            else if (window.filmTestVoiceBlocked) window.filmTestPendingVoice = reply;
            else reply();
          };
        })();
      ''');
    film.deliver.complete();
    await _until(
      tester,
      'prepared Vietnamese Film narration',
      () => _has(
        web,
        "window.filmTestPlan?.voiceEngine === 'tiny-voca-vi' && window.filmTestPlan.streaming !== true",
      ),
    );
    await web.runJavaScript(
      'window.filmTestSynthesisCalls = 0; window.testSentences = true;',
    );
    await tester.tap(find.byKey(FilmKey.allReadings));
    final selectedReading = find.byKey(FilmKey.readingEntry('body-moon'));
    await _until(tester, 'lists the Moon reading in Explore', () async {
      return selectedReading.evaluate().isNotEmpty;
    });
    await tester.ensureVisible(selectedReading);
    await tester.tap(selectedReading);
    await _until(
      tester,
      'showed the reading and its main Play control',
      () async =>
          find.byKey(FilmKey.reading).evaluate().isNotEmpty &&
          find.byKey(FilmKey.play).hitTestable().evaluate().isNotEmpty,
    );
    await _until(tester, 'has selected the Moon before going to the Sun', () {
      return _has(web, "window.filmTestPlayback?.reading?.id === 'body-moon'");
    });
    if (!realVoice) {
      await _until(tester, 'prepares the Moon', () {
        return _has(web, 'window.filmTestSynthesisCalls === 1');
      });
      await web.runJavaScript('window.filmTestSynthesisCalls = 0;');
    }
    await tester.tap(find.byKey(FilmKey.nextReading));
    await _until(tester, 'moves to the Sun with Next', () {
      return _has(web, "window.filmTestPlayback?.reading?.id === 'body-sun'");
    });
    expect(find.byKey(FilmKey.replayReading), findsNothing);
    if (!realVoice) {
      await _until(tester, 'started voice synthesis before tapping Play', () {
        return _has(web, 'window.filmTestSynthesisCalls === 1');
      });
      expect(await _has(web, '!window.filmTestPlayback?.playing'), isTrue);
    }
    await _captureNativeFilm('reading-without-replay', locale: 'vi');
    await web.runJavaScript('window.filmTestStops = 0;');
    await tester.tap(find.byKey(FilmKey.play));
    await _until(
      tester,
      'played the selected reading using its prepared audio',
      () => _has(web, "window.__replayPlan?.readingId === 'body-sun'"),
    );
    if (!realVoice) {
      await _until(
        tester,
        'starts sentence one while sentence two is blocked',
        () {
          return _has(
            web,
            '''
          window.filmTestPlayback?.playing &&
          window.filmTestPlayback?.reading?.caption && !!window.releaseSentence''',
          );
        },
      );
      await web.runJavaScript('''
        window.firstCaption = window.filmTestPlayback.reading.caption;
        window.testSentences = false;
        window.releaseSentence();
      ''');
      await _until(tester, 'continues to the next spoken sentence', () {
        return _has(web, '''
          window.filmTestPlayback?.playing &&
          window.filmTestPlayback?.reading?.caption &&
          window.filmTestPlayback.reading.caption !== window.firstCaption''');
      });
    }
    await _until(tester, 'restored the same reading after its audio ended', () {
      return _has(web, '''
            window.filmTestStops === 1 && window.filmTestPlayback?.view === 'reading' &&
            window.filmTestPlayback?.reading?.id === 'body-sun' &&
            window.filmTestPlayback?.reading?.caption === undefined &&
            window.filmTestPlayback?.playing === false
          ''');
    });
    await _captureNativeFilm('single-reading-returned-to-start', locale: 'vi');
    await tester.tap(find.byKey(FilmKey.viewOverview));
    final info = find.byKey(FilmKey.imageInformation);
    await _until(
      tester,
      'returns to the chart with image information',
      () async =>
          find.byKey(FilmKey.overview).evaluate().isNotEmpty &&
          info.hitTestable().evaluate().isNotEmpty,
    );
    await tester.tap(info);
    final close = find.byKey(FilmKey.creditsClose);
    await _until(
      tester,
      'shows the native image information header',
      () async =>
          find.byKey(FilmKey.creditsTitle).evaluate().isNotEmpty &&
          close.hitTestable().evaluate().isNotEmpty,
    );
    await tester.tap(close);
    await _until(
      tester,
      'dismisses the credits',
      () async => find.byKey(FilmKey.creditsSheet).evaluate().isEmpty,
    );
    await tester.tap(find.byKey(FilmKey.allReadings));
    final explore = find.byKey(FilmKey.exploreSheet);
    final exploreClose = find.byKey(FilmKey.exploreClose);
    await _until(
      tester,
      'opens Explore with the personal chart readings',
      () async =>
          explore.hitTestable().evaluate().isNotEmpty &&
          find.byKey(FilmKey.exploreFirstGroupTitle).evaluate().isNotEmpty,
    );
    expect(find.byKey(FilmKey.exploreOverviewFilm), findsNothing);
    expect(find.byKey(FilmKey.readingEntry('overview')), findsNothing);
    expect(find.byKey(FilmKey.play).hitTestable(), findsNothing);
    await _captureNativeFilm('explore-categories', locale: 'vi');
    await tester.tap(exploreClose);
    await _until(tester, 'returns to Your Sky with its Play button', () async {
      return explore.evaluate().isEmpty &&
          find.byKey(FilmKey.play).hitTestable().evaluate().isNotEmpty;
    });
    await web.runJavaScript('''
          const api = window.AstaraFilm;
          window.filmTestVoiceBlocked = true;
          api.setNarrationError('Voice unavailable', window.filmTestPlan.filmId);
          api.nativeAction('reading', 'body-sun');
          window.filmTestFullStarts = 0;
        ''');
    await _until(tester, 'showed the selected reading without voice', () async {
      return find.byKey(FilmKey.reading).evaluate().isNotEmpty &&
          await _has(web, '''
                  window.filmTestLastReading?.[0] === 'body-sun' &&
                  window.filmTestPlayback?.playStatus === 'voiceFailed'
                ''');
    });
    await tester.tap(find.byKey(FilmKey.play));
    await _until(tester, 'requests a voice retry without playing silently', () {
      return _has(web, '''
            window.filmTestRetriedVoice === true &&
            ($realVoice || typeof window.filmTestPendingVoice === 'function')
          ''');
    });
    expect(
      await web.runJavaScriptReturningResult('window.filmTestFullStarts'),
      0,
      reason: 'A reading without narration must not start the full Film',
    );
    expect(
      await _has(web, 'window.filmTestLastReading?.[1] === true'),
      isFalse,
      reason: 'A reading without narration must not play silently',
    );
    expect(find.byKey(FilmKey.reading), findsOneWidget);
    await _captureNativeFilm('single-reading-voice-retry', locale: 'vi');
    await tester.tap(find.byKey(FilmKey.viewOverview));
    await _until(tester, 'returned from the selected reading', () async {
      return find.byKey(FilmKey.overview).evaluate().isNotEmpty;
    });
    await web.runJavaScript(
      'window.filmTestVoiceBlocked = false; window.filmTestPendingVoice?.();',
    );
    await _until(
      tester,
      'prepared narration again before starting the Film',
      () => _has(web, "window.filmTestPlayback?.playStatus === 'ready'"),
    );
    await _until(
      tester,
      'became visible for the animated opening',
      () => _has(web, '!document.hidden'),
    );
    await web.runJavaScript('window.filmTestPlayedReadings.clear();');
    await _captureNativeFilm('edge-your-sky', locale: 'vi');
    await _startFilmFrameAudit(web);
    await tester.tap(find.byKey(FilmKey.play));
    final planetaryTitle = find.byKey(FilmKey.readingTitle);
    await _until(
      tester,
      'played past the Sun when started from the main chart',
      () async =>
          planetaryTitle.evaluate().isNotEmpty &&
          tester.widget<Text>(planetaryTitle).data == 'Mặt Trăng ở Cự Giải' &&
          find.byKey(FilmKey.readingPlacement).evaluate().isNotEmpty &&
          await _has(web, '''
                window.filmTestPlayback?.reading?.id === 'personality' &&
                [...window.filmTestPlayedReadings].join(',').includes('identity,personality')
              '''),
    );
    final reading = find.byKey(FilmKey.reading);
    final stage = tester.getRect(find.byKey(FilmKey.webView));
    expect(tester.getBottomLeft(reading), stage.bottomLeft);
    expect(tester.getBottomRight(reading), stage.bottomRight);
    final placement = tester.widget<Text>(find.byKey(FilmKey.readingPlacement));
    expect(placement.data, contains('Nhà 5'));
    expect(placement.style?.fontFamily, 'IBM Plex Mono');
    expect(
      tester.widget<InkWell>(find.byKey(FilmKey.nextReading)).onTap,
      isNull,
    );
    final controls = find.byKey(FilmKey.imageInformation);
    final safeBottom = MediaQuery.viewPaddingOf(tester.element(reading)).bottom;
    expect(controls.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(controls).dy,
      lessThanOrEqualTo(stage.bottom - safeBottom),
    );
    await _captureNativeFilm('full-film-past-sun', locale: 'vi');
    // Measure uninterrupted playback. The ordinary journey checks pause/resume.
    if (!_auditFilmFrames) {
      final play = find.byKey(FilmKey.play);
      final caption = find.byKey(FilmKey.readingCaption);
      final ask = find.byKey(FilmKey.ask);
      final playingBounds = tester.getRect(reading);
      final playingAsk = tester.getRect(ask);
      await tester.tap(play);
      await _until(tester, 'pauses on the same reading', () async {
        return await _has(web, '''
              window.filmTestPlayback?.reading?.id === 'personality' &&
              window.filmTestPlayback?.playing === false
            ''') &&
            tester.widget<InkWell>(find.byKey(FilmKey.nextReading)).onTap !=
                null;
      });
      expect(caption.hitTestable(), findsOneWidget);
      expect(tester.getRect(reading), playingBounds);
      expect(tester.getRect(ask), playingAsk);
      await _captureNativeFilm('planet-reading-paused', locale: 'vi');

      await tester.tap(play);
      await _until(tester, 'resumes on the same reading', () async {
        return await _has(web, '''
              window.filmTestPlayback?.reading?.id === 'personality' &&
              window.filmTestPlayback?.playing === true
            ''') &&
            tester.widget<InkWell>(find.byKey(FilmKey.nextReading)).onTap ==
                null;
      });
      expect(tester.getRect(reading), playingBounds);
      expect(tester.getRect(ask), playingAsk);
      await _captureNativeFilm('planet-reading-resumed', locale: 'vi');
    }
    await _until(
      tester,
      'shows the closing shot with its transport controls',
      () async =>
          find.byKey(FilmKey.reading).evaluate().isEmpty &&
          find.byKey(FilmKey.overview).evaluate().isEmpty &&
          find.byKey(FilmKey.play).hitTestable().evaluate().isNotEmpty &&
          await _has(web, "window.filmTestPlayback?.view === 'closing'"),
    );
    expect(tester.getSize(find.byKey(FilmKey.play)).height, lessThan(60));
    await _captureNativeFilm('closing-compact', locale: 'vi');
    await _until(
      tester,
      'returned to the chart after the full Film closing',
      () async {
        return find.byKey(FilmKey.overview).evaluate().isNotEmpty &&
            await _has(web, 'window.filmTestClosingCompleted === true');
      },
    );
    await _saveFilmFrameAudit(web);
    await _captureNativeFilm('full-film-returned-to-chart', locale: 'vi');
    await tester.tap(find.byKey(FilmKey.play));
    await _until(tester, 'started a new opening without regenerating Film', () {
      return _has(web, "window.filmTestPlayback?.view === 'opening'");
    });
    expect(film.requests, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('native Film controls open readings in the same scene WebView', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final preferences = SharedPreferencesAsync();
    const settingsKeys = [
      'film.narrator.native-film.en',
      'film.lineStyle.native-film',
    ];
    for (final key in settingsKeys) {
      await preferences.remove(key);
    }
    addTearDown(() async {
      for (final key in settingsKeys) {
        await preferences.remove(key);
      }
    });
    final user = UserEntity(
      id: 'native-film',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      mode: AstrologyMode.western,
      accessMode: AccessMode.lifeMap,
      birthDate: DateTime(1990, 12, 2),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'America/Los_Angeles',
      email: 'reader@example.test',
    );
    final auth = TestAuthBloc(user: user);
    final film = _FilmRepository(_westernManifest);
    final choiceDirectory = await (await getTemporaryDirectory()).createTemp(
      'built_in_english_picker_',
    );
    addTearDown(() => choiceDirectory.delete(recursive: true));
    final choice = FilmVoicePackStore(
      locale: 'en',
      directory: () async => choiceDirectory,
    );
    final sky = _SkyRepository();
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(
        chart: WesternPartnerChartResult(
          ascendant: _westernChart.ascendant,
          houses: [
            ..._westernChart.houses!,
            const WesternPartnerChartHouse(
              house: 2,
              sign: ZodiacSign.libra,
              planets: [
                WesternPartnerChartPlanet(
                  planet: AstrologyPlanet.mars,
                  sign: ZodiacSign.libra,
                  degree: '10°15′',
                ),
              ],
              aspectedBy: [PartnerChartAspect(planet: AstrologyPlanet.jupiter)],
            ),
          ],
        ),
      ),
    )..add(const LifeMapChartEvent.started());
    addTearDown(auth.close);
    addTearDown(chart.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              drawer: HomeSidebar(
                selected: AppBottomNavDestination.film,
                onSelected: (_) {},
              ),
              body: Builder(
                builder: (context) => FilmScreen(
                  nativeChrome: true,
                  isActive: true,
                  onOpenSidebar: Scaffold.of(context).openDrawer,
                  chartIdentity: filmChartIdentity(user),
                  repository: film,
                  skyRepository: sky,
                  upcomingRepository: _UpcomingRepository(sky),
                  voicePack: choice,
                  voiceBridgeFactory: FilmOnnxVoice.new,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _until(
      tester,
      'shows Flutter overview',
      () async => find.byKey(FilmKey.overview).evaluate().isNotEmpty,
    );
    final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
    final web = WebViewController.fromPlatform(view.platform.params.controller);
    await web.runJavaScript('window.__filmJourneyRetained = true;');
    expect(
      await _has(
        web,
        "document.querySelector('.film-header, .film-dock') === null",
      ),
      isTrue,
    );
    await _until(
      tester,
      'renders the canvas and labels',
      () => _has(
        web,
        "Boolean(document.querySelector('.film-canvas canvas') && document.querySelector('.plabel'))",
      ),
    );
    await tester.tap(find.byKey(HomeKey.openSidebar));
    await tester.pump();
    await _until(tester, 'opens the sidebar fully', () async {
      final drawer = find.byKey(HomeKey.sidebar);
      return drawer.evaluate().isNotEmpty &&
          tester.getTopLeft(drawer).dx.abs() < 1;
    });
    await _captureNativeFilm('sidebar');
    await tester.tap(find.byKey(HomeKey.sidebarDestination('film')));
    await tester.pump();
    await _until(
      tester,
      'closes the sidebar',
      () async => find.byKey(HomeKey.sidebar).evaluate().isEmpty,
    );
    await tester.tap(find.byKey(FilmKey.allReadings));
    await _until(
      tester,
      'opens the Explore sheet',
      () async => find.byKey(FilmKey.exploreSheet).evaluate().isNotEmpty,
    );
    await _captureNativeFilm('explore');
    expect(find.byKey(FilmKey.exploreTools), findsNothing);
    expect(find.byKey(FilmKey.exploreClose).hitTestable(), findsOneWidget);
    await _until(
      tester,
      'lists the Mars reading',
      () async =>
          find.byKey(FilmKey.readingEntry('body-mars')).evaluate().isNotEmpty,
    );
    await tester.ensureVisible(find.byKey(FilmKey.readingEntry('body-mars')));
    await tester.tap(find.byKey(FilmKey.readingEntry('body-mars')));
    await _until(
      tester,
      'shows Flutter reading',
      () async => find.byKey(FilmKey.reading).evaluate().isNotEmpty,
    );
    final readingView = tester.widget<WebViewWidget>(
      find.byKey(FilmKey.webView),
    );
    final readingWeb = WebViewController.fromPlatform(
      readingView.platform.params.controller,
    );
    expect(
      await _has(readingWeb, 'window.__filmJourneyRetained === true'),
      isTrue,
    );
    await _captureNativeFilm('reading');
    await tester.tap(find.byKey(FilmKey.viewOverview));
    await _until(
      tester,
      'returns to Flutter overview',
      () async => find.byKey(FilmKey.overview).evaluate().isNotEmpty,
    );
    await web.runJavaScript('''
      (() => {
        const channel = window.AstaraFilmChannel;
        const send = channel.postMessage.bind(channel);
        window.AstaraFilmChannel = {postMessage: message => {
          if (message.startsWith('{')) {
            const event = JSON.parse(message);
            if (event.type === 'film.ui') window.__testAspectState = event.showAspects;
          }
          send(message);
        }};
      })();
    ''');
    final toggle = find.byKey(FilmKey.aspectToggle);
    final toggleSemantics = tester.ensureSemantics();
    expect(tester.getSemantics(toggle).label, 'View Aspect');
    await _captureNativeFilm('aspect-lines-hidden');
    await tester.tap(toggle);
    await _until(tester, 'shows the aspect lines in Your Sky', () async {
      return tester.getSemantics(toggle).label == 'Hide aspect' &&
          await _has(web, 'window.__testAspectState === true');
    });
    expect(find.byKey(FilmKey.exploreSheet), findsNothing);
    await _captureNativeFilm('aspect-lines-visible');
    await tester.tap(toggle);
    await _until(tester, 'hides the aspect lines in Your Sky', () async {
      return tester.getSemantics(toggle).label == 'View Aspect' &&
          await _has(web, 'window.__testAspectState === false');
    });
    toggleSemantics.dispose();
    expect(find.byKey(FilmKey.exploreSheet), findsNothing);

    Future<void> closeCredits() async {
      final close = find.byKey(FilmKey.creditsClose);
      if (close.hitTestable().evaluate().isEmpty) {
        final list = find.byKey(FilmKey.creditsList);
        await tester.dragUntilVisible(close, list, const Offset(0, -160));
      }
      await tester.tap(close);
      await _until(
        tester,
        'closes the Film credits sheet',
        () async => find.byKey(FilmKey.creditsSheet).evaluate().isEmpty,
      );
    }

    final credits = find.byKey(FilmKey.creditsSheet);
    Future<void> waitForCredits() => _until(
      tester,
      'finishes opening the Film credits',
      () async =>
          credits.evaluate().isNotEmpty &&
          ModalRoute.of(tester.element(credits))?.animation?.status ==
              AnimationStatus.completed,
    );
    await tester.tap(find.byKey(FilmKey.imageInformation));
    await waitForCredits();
    expect(find.byKey(FilmKey.creditsTitle), findsOneWidget);
    expect(find.byKey(FilmKey.creditsClose).hitTestable(), findsOneWidget);
    final fullCreditsHeight = tester.getSize(credits).height;
    await _captureNativeFilm('credits-full');
    await closeCredits();
    await web.runJavaScript('''
      window.AstaraFilmChannel.postMessage(JSON.stringify({
        type: 'film.credits', entries: [{ title: 'Sun', creator: 'Example artist' }]
      }));
    ''');
    await waitForCredits();
    await _captureNativeFilm('credits-short');
    expect(tester.getSize(credits).height, lessThan(fullCreditsHeight));
    expect(find.byKey(FilmKey.creditsClose).hitTestable(), findsOneWidget);
    await closeCredits();

    await web.runJavaScript('window.AstaraFilm.nativeAction("sky");');
    await _until(
      tester,
      'shows Flutter sky',
      () async =>
          find.byKey(FilmKey.skyPanel).evaluate().isNotEmpty &&
          await _has(web, "document.querySelector('[data-sky-body]') !== null"),
    );
    await _captureNativeFilm('sky');
    await web.runJavaScript('window.AstaraFilm.nativeAction("upcoming");');
    await _until(
      tester,
      'shows Flutter upcoming',
      () async =>
          find.byKey(FilmKey.upcomingPanel).evaluate().isNotEmpty &&
          find.byKey(FilmKey.eventEntry('ingress')).evaluate().isNotEmpty,
    );
    await _captureNativeFilm('upcoming');
    await tester.tap(find.byKey(FilmKey.upcomingBack));
    await _until(
      tester,
      'returns to Flutter sky',
      () async => find.byKey(FilmKey.skyPanel).evaluate().isNotEmpty,
    );
    await web.runJavaScript('window.AstaraFilm.nativeAction("chart");');
    await _until(
      tester,
      'returns from sky to overview',
      () async => find.byKey(FilmKey.overview).evaluate().isNotEmpty,
    );
    await web.runJavaScript('window.AstaraFilm.nativeAction("focus", true);');
    await _until(
      tester,
      'shows focus controls',
      () async => find.byKey(FilmKey.exitFocus).evaluate().isNotEmpty,
    );
    await _captureNativeFilm('focus');
    await tester.tap(find.byKey(FilmKey.exitFocus));
    await _until(
      tester,
      'returns from focus',
      () async => find.byKey(FilmKey.overview).evaluate().isNotEmpty,
    );
    await _captureNativeFilm('overview');
    // Keep the original manifest and prepare its audio only after selecting a
    // narrator, so the journey controls the download and PCM independently.
    await web.runJavaScript('''
      const originalChannel = window.AstaraFilmChannel;
      const originalPost = originalChannel.postMessage.bind(originalChannel);
      window.AstaraFilmChannel = {postMessage: message => {
        if (message.startsWith('{')) {
          const event = JSON.parse(message);
          if (event.type === 'film.ui') window.testVoiceUi = event;
          if (event.type === 'narration.prepare' && !window.testEnableNarration) {
            window.testPrepare = message;
            return;
          }
        }
        originalPost(message);
      }};
    ''');
    await _until(tester, 'shows that the Film is being prepared', () async {
      final status = find.byKey(FilmKey.playStatus);
      return status.evaluate().isNotEmpty &&
          tester.widget<Text>(status).data == 'Preparing film…';
    });
    await _captureNativeFilm('after-play-pending');
    await tester.tap(find.byKey(FilmKey.play));
    await tester.tap(find.byKey(FilmKey.play));
    expect(film.requests, 1);
    film.deliver.complete();
    await _until(
      tester,
      'keeps playback pending until the intercepted narration is supplied',
      () async =>
          find.byKey(FilmKey.overview).evaluate().isNotEmpty &&
          await _has(web, 'typeof window.testPrepare === "string"'),
    );
    expect(find.byKey(FilmKey.header), findsOneWidget);
    expect(find.byKey(FilmKey.reading), findsNothing);
    expect(tester.widget<InkWell>(find.byKey(FilmKey.play)).onTap, isNotNull);
    await _captureNativeFilm('waiting-for-narration');
    Future<void> waitForRoute(Key key) =>
        _until(tester, 'finishes presenting $key', () async {
          final control = find.byKey(key).hitTestable();
          return control.evaluate().isNotEmpty &&
              ModalRoute.of(tester.element(control))?.animation?.status ==
                  AnimationStatus.completed;
        });
    await tester.tap(find.byKey(FilmKey.tools));
    await waitForRoute(FilmKey.settingsStyle);
    await _captureNativeFilm('settings');
    await tester.tap(find.byKey(FilmKey.settingsStyle));
    await waitForRoute(FilmKey.preferenceChange);
    await _captureNativeFilm('video-style');
    await tester.drag(
      find.byKey(FilmKey.preferenceCarousel),
      const Offset(-120, 0),
    );
    await _until(tester, 'centers the white style', () async {
      final option = find.byKey(FilmKey.preferenceOption('white'));
      return option.evaluate().isNotEmpty &&
          tester.widget<Semantics>(option).properties.selected == true;
    });
    await web.runJavaScript('''
      const setLineStyle = window.AstaraFilm.setLineStyle;
      window.AstaraFilm.setLineStyle = id => {
        window.__testLineStyle = id;
        setLineStyle(id);
      };
    ''');
    await tester.tap(find.byKey(FilmKey.preferenceChange));
    await _until(
      tester,
      'applies the style to the retained WebView',
      () => _has(web, "window.__testLineStyle === 'white'"),
    );
    expect(await preferences.getString(settingsKeys[1]), 'white');
    await _until(
      tester,
      'closes line style',
      () async => find.byKey(FilmKey.preferenceChange).evaluate().isEmpty,
    );

    await tester.tap(find.byKey(FilmKey.settingsVoice));
    await waitForRoute(FilmKey.preferenceChange);
    final sheet = find.byKey(FilmKey.preferenceSheet);
    final backdrop = find.byKey(FilmKey.preferenceBackdrop);
    expect(backdrop, findsOneWidget);
    expect(
      tester.getBottomRight(sheet),
      tester.getBottomRight(find.byKey(FilmKey.settings)),
    );
    expect(find.byKey(FilmKey.preferenceOption('es')), findsNothing);
    await tester.tapAt(tester.getTopLeft(sheet) + const Offset(50, -24));
    await _until(
      tester,
      'dismisses the voice picker outside the sheet',
      () async {
        return sheet.evaluate().isEmpty;
      },
    );
    await tester.tap(find.byKey(FilmKey.settingsVoice));
    await waitForRoute(FilmKey.preferenceChange);
    await _captureFilmVoice('en', 'picker-eleanor', mode: 'western');
    final irisOption = find.byKey(FilmKey.preferenceOption('en-isabella'));
    await _until(
      tester,
      'shows the adjacent English voice',
      () async => irisOption.evaluate().isNotEmpty,
    );
    final visibleIris = tester
        .getRect(irisOption)
        .intersect(tester.getRect(find.byKey(FilmKey.preferenceCarousel)));
    expect(visibleIris.isEmpty, isFalse);
    await tester.tapAt(visibleIris.center);
    await _until(tester, 'centers another English voice', () async {
      return irisOption.evaluate().isNotEmpty &&
          tester.widget<Semantics>(irisOption).properties.selected == true;
    });
    await _captureNativeFilm('reading-voice');
    await _captureFilmVoice('en', 'picker-iris', mode: 'western');

    final pcm = base64Encode(Uint8List(22050 * 2 * 3));
    await web.runJavaScript('''
      const api = window.AstaraFilm;
      const setNarrationPlan = api.setNarrationPlan;
      api.setNarrationPlan = plan => {
        window.testNarratorPlan = plan;
        setNarrationPlan(plan);
      };
      api.synthesizeVoice = (id, locale, text, speaker) => {
        window.testNarrator = {locale, text, speaker};
        window.AstaraFilmChannel.postMessage(JSON.stringify({
          type: 'narration.voiceResult', id, sampleRate: 22050, pcm: '$pcm'
        }));
      };
    ''');
    expect(await choice.isInstalled(), isTrue);
    expect(choice.downloadBytes, 0);
    await tester.tap(find.byKey(FilmKey.preferenceChange));
    await waitForRoute(FilmKey.settingsBack);
    expect(find.byKey(FilmKey.preferenceProgress), findsNothing);
    expect(await preferences.getString(settingsKeys[0]), 'en-isabella');
    expect(film.requests, 1);
    expect(film.locale, 'en');
    expect(await _has(web, 'window.__filmJourneyRetained === true'), isTrue);
    await tester.tap(find.byKey(FilmKey.settingsBack));
    await _until(tester, 'reactivates the Film after settings', () {
      return _has(web, 'window.testVoiceUi?.active === true');
    });
    await web.runJavaScript('''
      window.AstaraFilm.resetNarrationForVoice();
      window.testEnableNarration = true;
      if (window.testPrepare) window.AstaraFilmChannel.postMessage(window.testPrepare);
    ''');
    await _until(tester, 'prepares the selected English speaker', () {
      return _has(
        web,
        "Boolean(window.testNarratorPlan?.voiceEngine && window.testNarrator?.locale === 'en' && window.testNarrator.speaker === 1 && window.testVoiceUi?.view === 'overview' && window.testVoiceUi.playStatus === 'ready')",
      );
    });
    await waitForRoute(FilmKey.play);
    await tester.tap(find.byKey(FilmKey.play));
    await _until(
      tester,
      'keeps English subtitles for the new narrator',
      () async {
        final caption = find.byKey(FilmKey.readingCaption);
        return caption.evaluate().isNotEmpty &&
            tester.widget<Text>(caption).data == 'The sky is yours to read.';
      },
    );
    await _captureNativeFilm('after-playing-short-caption');
    final panel = find.byKey(FilmKey.reading);
    expect(
      tester.getSize(panel).height,
      lessThan(tester.getSize(find.byKey(FilmKey.screen)).height * .4),
    );
    expect(find.byKey(FilmKey.ask).hitTestable(), findsOneWidget);
    expect(find.byKey(FilmKey.imageInformation).hitTestable(), findsOneWidget);
    final backToSky = find.byKey(FilmKey.viewOverview);
    expect(backToSky.hitTestable(), findsOneWidget);
    await _captureNativeFilm('reading-back');
    await tester.tap(backToSky);
    await _until(
      tester,
      'returns directly to Your Sky during playback',
      () async =>
          find.byKey(FilmKey.overview).evaluate().isNotEmpty &&
          find.byKey(FilmKey.reading).evaluate().isEmpty &&
          find.byKey(FilmKey.exploreSheet).evaluate().isEmpty &&
          await _has(web, 'window.__filmJourneyRetained === true'),
    );
    await _captureNativeFilm('returned-to-your-sky');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Film chart taps open readings without playing the Film', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final user = UserEntity(
      id: 'film-chart-readings',
      hasCompletedOnboarding: true,
      isNewUser: false,
      language: 'en',
      mode: AstrologyMode.vedic,
      accessMode: AccessMode.lifeMap,
      birthDate: DateTime(1993, 8, 22),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'Asia/Ho_Chi_Minh',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(
        chart: VedicPartnerChartResult(
          ascendant: _chart.ascendant,
          houses: [
            ..._chart.houses!,
            const VedicPartnerChartHouse(
              house: 9,
              sign: ZodiacSign.scorpio,
              aspectedBy: [PartnerChartAspect(planet: AstrologyPlanet.jupiter)],
            ),
            const VedicPartnerChartHouse(
              house: 11,
              sign: ZodiacSign.capricorn,
              aspectedBy: [PartnerChartAspect(planet: AstrologyPlanet.jupiter)],
            ),
          ],
        ),
      ),
    )..add(const LifeMapChartEvent.started());
    final film = _FilmRepository();
    addTearDown(auth.close);
    addTearDown(chart.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LifeMapChartBloc>.value(value: chart),
        ],
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.vedic,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FilmScreen(
              chartIdentity: filmChartIdentity(user),
              isActive: true,
              repository: film,
            ),
          ),
        ),
      ),
    );
    await _until(tester, 'mounted the chart WebView', () async {
      return find.byKey(FilmKey.webView).evaluate().length == 1;
    });
    final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
    final web = WebViewController.fromPlatform(view.platform.params.controller);
    await _until(tester, 'showed the visible planet and All readings', () {
      return _has(web, '''
        document.querySelector('[data-film-all-readings]') !== null &&
        [...document.querySelectorAll('.plabel')].some(label => label.textContent === 'Jupiter')
      ''');
    });
    film.deliver.complete();
    await _until(tester, 'offered playback for the committed Film', () {
      return _has(web, '''
        document.querySelector('[aria-label="Play film"]:enabled, [aria-label="Play without narration"]:enabled') !== null
      ''');
    });

    await web.runJavaScript('''
      window.filmChartPlaybackRequests = [];
      const send = window.AstaraFilmChannel.postMessage.bind(window.AstaraFilmChannel);
      window.AstaraFilmChannel.postMessage = message => {
        if (message.startsWith('{') && JSON.parse(message).type?.startsWith('narration.play')) {
          window.filmChartPlaybackRequests.push(message);
        }
        send(message);
      };
      const label = [...document.querySelectorAll('.plabel')].find(label => label.textContent === 'Jupiter');
      const layer = label.closest('.layer');
      const stage = layer.closest('.stage');
      const frame = layer.getBoundingClientRect();
      const scale = frame.width / layer.offsetWidth;
      const position = new DOMMatrixReadOnly(label.style.transform);
      const tap = {
        pointerType: 'touch', pointerId: 42,
        clientX: frame.left + (position.m41 - 16) * scale,
        clientY: frame.top + (position.m42 + 26) * scale,
      };
      const capture = stage.setPointerCapture;
      stage.setPointerCapture = () => {};
      try {
        stage.dispatchEvent(new PointerEvent('pointerdown', tap));
        stage.dispatchEvent(new PointerEvent('pointerup', tap));
      } finally {
        stage.setPointerCapture = capture;
      }
    ''');
    Future<void> showsReading(String title) => _until(
      tester,
      'showed the reading for $title',
      () => _has(
        web,
        "document.querySelector('#film-reading-title')?.textContent === ${jsonEncode(title)}",
      ),
    );
    Future<void> capture(String state, {int afterMs = 0}) async {
      if (!Platform.isIOS ||
          !const bool.fromEnvironment('FILM_CAPTURE_CHART_READINGS')) {
        return;
      }
      await web.runJavaScript(
        'window.filmChartCaptureAfter = performance.now() + $afterMs;',
      );
      await _until(tester, 'rendered the $state camera', () {
        return _has(web, 'performance.now() >= window.filmChartCaptureAfter');
      });
      final localTime = DateTime.now().toLocal().toIso8601String();
      final stamp =
          '${localTime.substring(0, 10).replaceAll('-', '')}-'
          '${localTime.substring(11, 19).replaceAll(':', '')}';
      await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
        'film--$state--iphone-18-pro-max--en--vedic--$stamp',
      );
    }

    await showsReading('Jupiter in Cancer');
    await capture('after-planet-approach', afterMs: 2100);
    await showsReading('Jupiter to House 9');
    await capture('after-first-aspect', afterMs: 2000);
    await showsReading('Jupiter to House 11');
    await capture('after-second-aspect', afterMs: 2000);
    await showsReading('Jupiter in Cancer');
    await capture('after-planet-close-up', afterMs: 2700);

    await web.runJavaScript('''
      document.querySelector('[data-film-reading-action="sky"]').click();
    ''');
    await _until(tester, 'returned to the complete chart', () {
      return _has(
        web,
        "document.querySelector('[data-film-all-readings]') !== null",
      );
    });
    await web.runJavaScript(
      "document.querySelector('[data-film-all-readings]').click()",
    );
    await _until(tester, 'opened the All readings drawer', () {
      return _has(web, "document.querySelector('.drawer') !== null");
    });
    expect(
      await _has(web, r'''
        [...document.querySelectorAll('.drawer h3')]
          .some(heading => heading.textContent === 'Nakshatra' &&
            heading.parentElement.querySelectorAll('button').length === 27 &&
            !/[\u0900-\u097f]/.test(heading.parentElement.textContent)) &&
        !document.querySelector('.drawer').textContent.includes('GOING DEEPER')
      '''),
      isTrue,
    );
    expect(
      await _has(web, '''
        [...document.querySelectorAll('.drawer h3')].some(heading =>
          heading.textContent === 'ZODIAC SIGNS' &&
          heading.parentElement.querySelectorAll('.chip').length === 12)
      '''),
      isTrue,
      reason: 'All twelve signs have their own Explore readings.',
    );
    await web.runJavaScript('''
      [...document.querySelectorAll('.drawer h3')]
        .find(heading => heading.textContent === 'Nakshatra').scrollIntoView();
    ''');
    await capture('after-nakshatra-collection', afterMs: 150);
    await web.runJavaScript('''
      [...document.querySelectorAll('.drawer .chip')]
        .find(button => button.querySelector('span')?.textContent === 'Ashlesha').click();
    ''');
    await showsReading('Ashlesha');
    await capture('after-nakshatra-oblique', afterMs: 2500);
    await capture('after-nakshatra-close-up', afterMs: 6400);
    await _expectAshleshaArticle(tester, web, 'vedic');
    expect(
      await _has(web, '''
        window.filmChartPlaybackRequests.length === 0 &&
        document.querySelector('.film-opening-controls, [aria-label="Pause film"]') === null
      '''),
      isTrue,
    );
    await web.runJavaScript('''
      document.querySelector('[data-film-reading-action="sky"]').click();
    ''');
    await _until(tester, 'returned to the chart to choose a sign', () {
      return _has(
        web,
        "document.querySelector('[data-film-all-readings]') !== null",
      );
    });
    await web.runJavaScript(
      "document.querySelector('[data-film-all-readings]').click()",
    );
    await _until(tester, 'listed the independent signs', () {
      return _has(web, '''
        [...document.querySelectorAll('.drawer .chip')]
          .some(button => button.querySelector('span')?.textContent === 'Scorpio')
      ''');
    });
    await web.runJavaScript('''
      [...document.querySelectorAll('.drawer .chip')]
        .find(button => button.querySelector('span')?.textContent === 'Scorpio').click();
    ''');
    await showsReading('Scorpio');
    expect(
      await _has(web, 'window.filmChartPlaybackRequests.length === 0'),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Film sky toggle plays a loaded Lahiri window and returns to the chart',
    // Use the native WebView projection for both the tap and the camera check.
    (tester) async {
      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final user = UserEntity(
        id: 'film-sky',
        hasCompletedOnboarding: true,
        isNewUser: false,
        language: 'vi',
        mode: AstrologyMode.vedic,
        accessMode: AccessMode.lifeMap,
        birthDate: DateTime(1993, 8, 22),
        birthHour: 6,
        birthMinute: 30,
        birthTimezone: 'Asia/Ho_Chi_Minh',
      );
      final auth = TestAuthBloc(user: user);
      final chart = LifeMapChartBloc(FakeLifeMapChartRepository(chart: _chart))
        ..add(const LifeMapChartEvent.started());
      final sky = _SkyRepository();
      final upcoming = _UpcomingRepository(sky);
      addTearDown(auth.close);
      addTearDown(chart.close);
      final active = ValueNotifier(true);
      addTearDown(active.dispose);
      final narrow = ValueNotifier(false);
      addTearDown(narrow.dispose);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<LifeMapChartBloc>.value(value: chart),
          ],
          child: ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.vedic,
              debugShowCheckedModeBanner: false,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: ValueListenableBuilder(
                valueListenable: narrow,
                child: ValueListenableBuilder(
                  valueListenable: active,
                  builder: (_, isActive, _) => FilmScreen(
                    chartIdentity: filmChartIdentity(user),
                    isActive: isActive,
                    skyRepository: sky,
                    upcomingRepository: upcoming,
                  ),
                ),
                builder: (_, narrow, film) => HomeScaffold(
                  selectedIndex: AppBottomNavDestination.film.index,
                  onNavigationTap: (_) {},
                  body: Center(
                    child: SizedBox(
                      width: narrow ? 320 : double.infinity,
                      height: narrow ? 580 : double.infinity,
                      child: film,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await _until(tester, 'mounted the Film sky journey', () async {
        return find.byKey(FilmKey.webView).evaluate().isNotEmpty;
      });
      final tabBar = find.byKey(AppBottomNavKey.bar);
      expect(tabBar, findsOneWidget);
      expect(
        tester.getRect(find.byKey(FilmKey.webView)).bottom,
        lessThanOrEqualTo(tester.getRect(tabBar).top + 1),
      );
      final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
      final web = WebViewController.fromPlatform(
        view.platform.params.controller,
      );
      const toggle = '[data-film-view="sky"]';
      const chartToggle = '[data-film-view="chart"]';
      const toggleGroup = '.film-view-segmented-control';
      const slider = '[data-sky-control="timeline"]';
      const play = '[data-sky-control="play"]';
      const planet = '[data-sky-control="planet"]';
      const skyOptions = '[data-sky-control="options"]';
      Future<void> click(String selector) => web.runJavaScript(
        'document.querySelector(${jsonEncode(selector)}).click()',
      );
      Future<bool> has(String script) => _has(web, script);
      Future<double> focusedSceneShare() async {
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        final webView = tester.getSize(find.byKey(FilmKey.webView));
        final controlsArea = double.parse(
          (await web.runJavaScriptReturningResult('''
            [...document.querySelectorAll('$_filmFocus, [data-film-focus-control]')]
              .reduce((area, button) => {
                const { width, height } = button.getBoundingClientRect();
                return area + width * height;
              }, 0)
          ''')).toString(),
        );
        return (webView.width * webView.height - controlsArea) /
            (screen.width * screen.height);
      }

      const moonInFocus = '''
      (() => {
        const label = document.querySelector('[data-sky-body="Moon"]');
        if (!label) return false;
        const layer = label.closest('.layer');
        const x = Number(label.dataset.skyX) / layer.offsetWidth;
        const y = Number(label.dataset.skyY);
        if (Math.abs(x - 0.5) >= 0.025) return false;
        if (layer.hasAttribute('data-film-focused')) {
          return Math.abs(y / layer.offsetHeight - 0.5) < 0.025;
        }
        const header = layer.querySelector('.film-header');
        const dock = layer.querySelector('.film-sky-panel');
        const headerBottom = header.offsetTop + header.offsetHeight;
        const areaY = (y - headerBottom) / (dock.offsetTop - headerBottom);
        return areaY > 0.34 && areaY < 0.63;
      })()
    ''';
      const moonY = '''
      (() => {
        const label = document.querySelector('[data-sky-body="Moon"]');
        const layer = label.closest('.layer');
        return Number(label.dataset.skyY) / layer.offsetHeight;
      })()
    ''';

      await _until(
        tester,
        'showed Bầu trời beside Giọng đọc',
        () async =>
            find.byKey(FilmKey.loading).evaluate().isEmpty &&
            await has('''
      document.querySelector('.film-voice-toggle') !== null &&
      document.querySelector('.film-sky-toggle')?.textContent === 'Bầu trời' &&
      document.querySelector('.plabel') !== null
    '''),
      );
      expect(
        await has("document.querySelector('$_filmFocus:enabled') !== null"),
        isTrue,
        reason: 'Film offers a focus toggle inside the WebView.',
      );
      await _captureSky(tester, web, 'after-chart-compact-dock');
      await click(_filmFocus);
      await _until(
        tester,
        'cleared over 80 percent for the natal scene',
        () async {
          final backScope = tester.widget<PopScope<Object?>>(
            find.byKey(FilmKey.backScope),
          );
          return !backScope.canPop &&
              await has(
                '$_clearFilmSpace && document.querySelector(".film-explore-actions").getClientRects().length === 0',
              );
        },
      );
      expect(tabBar, findsOneWidget);
      final sceneShare = await focusedSceneShare();
      expect(sceneShare, greaterThan(.8));
      debugPrint(
        'Focused natal scene covers ${(sceneShare * 100).toStringAsFixed(1)}% of the screen.',
      );
      await _captureSky(tester, web, 'after-chart-focused');
      await tester.binding.handlePopRoute();
      await _until(tester, 'restored Film controls with system Back', () {
        return has('''
          document.querySelector('$_filmFocus').getAttribute('aria-pressed') === 'false' &&
          document.querySelector('$chartToggle').getAttribute('aria-pressed') === 'true'
        ''');
      });
      expect(
        await has('''
      (() => {
        const group = document.querySelector('$toggleGroup');
        const sky = group?.querySelector('$toggle');
        const chart = group?.querySelector('$chartToggle');
        const active = chart && getComputedStyle(chart);
        const inactive = sky && getComputedStyle(sky);
        const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;
        const sheen = getComputedStyle(chart, '::after').animationName;
        const overlay = document.querySelector('.layer').getBoundingClientRect();
        return group?.contains(document.querySelector('.film-voice-toggle')) &&
          group?.getAttribute('role') === 'group' &&
          group.querySelectorAll('[data-film-view]').length === 2 &&
          sky?.textContent === 'Bầu trời' && chart?.textContent === 'Lá số' &&
          sky.getAttribute('aria-pressed') === 'false' &&
          chart.getAttribute('aria-pressed') === 'true' &&
          active?.borderTopColor === 'rgb(219, 196, 160)' &&
          active.boxShadow !== 'none' &&
          sheen === (reducedMotion ? 'none' : 'film-glass-sweep') &&
          getComputedStyle(sky, '::after').animationName === 'none' &&
          inactive?.backgroundColor === 'rgba(5, 13, 26, 0.42)' &&
          inactive.borderTopColor !== active.borderTopColor &&
          Math.abs(overlay.width - window.innerWidth) <= 1 &&
          Math.abs(overlay.height - window.innerHeight) <= 1;
      })()
    '''),
        isTrue,
        reason:
            'The active view has champagne glass and the stage fills the WebView.',
      );
      expect(sky.requests, isEmpty);
      await click(toggle);
      await _until(tester, 'loaded the exact position first', () {
        return has(
          "document.querySelector('[data-sky-quality=exact]') !== null",
        );
      });
      expect(sky.requests.single.$2, isFalse);
      await click('[data-sky-control="load-timeline"]');
      await _until(
        tester,
        'loaded the sky timeline',
        () => has('''
      (() => {
        const sky = document.querySelector('$toggle');
        const chart = document.querySelector('$chartToggle');
        const active = getComputedStyle(sky);
        const inactive = getComputedStyle(chart);
        return sky.getAttribute('aria-pressed') === 'true' &&
          chart.getAttribute('aria-pressed') === 'false' &&
          active.borderTopColor === 'rgb(219, 196, 160)' &&
          active.boxShadow !== 'none' &&
          inactive.backgroundColor === 'rgba(5, 13, 26, 0.42)' &&
          inactive.borderTopColor !== active.borderTopColor &&
          document.querySelector('$slider')?.disabled === false &&
          document.querySelector('[data-sky-body="Moon"]') !== null;
      })()
    '''),
      );
      expect(sky.requests.last.$2, isTrue);
      expect(sky.requests.last.$1 % 21600000, 0);
      expect(
        await has('''
        (() => {
          const panel = document.querySelector('.film-sky-panel');
          return panel.offsetHeight < panel.closest('.layer').offsetHeight * 0.22 &&
            document.querySelector('$skyOptions')?.getAttribute('aria-expanded') === 'false' &&
            document.querySelector('$planet, [data-sky-control="date"]') === null;
        })()
      '''),
        isTrue,
        reason:
            'The default Sky leaves space for the scene and hides editing controls.',
      );
      await _captureSky(tester, web, 'after-overview');
      await web.runJavaScript('''
      (() => {
        const label = document.querySelector('[data-sky-body="Moon"]');
        const layer = label.closest('.layer');
        const stage = layer.closest('.stage');
        const frame = layer.getBoundingClientRect();
        const scale = frame.width / layer.offsetWidth;
        const tap = {
          pointerType: 'touch', pointerId: 42,
          clientX: frame.left + Number(label.dataset.skyX) * scale,
          clientY: frame.top + Number(label.dataset.skyY) * scale,
        };
        // Synthetic pointers cannot be captured by the native WebView.
        const capture = stage.setPointerCapture;
        stage.setPointerCapture = () => {};
        try {
          stage.dispatchEvent(new PointerEvent('pointerdown', tap));
          stage.dispatchEvent(new PointerEvent('pointerup', tap));
        } finally {
          stage.setPointerCapture = capture;
        }
      })()
    ''');
      await _until(
        tester,
        'focused the camera on the Moon after tapping its projected position',
        () => has(
          "document.querySelector('.film-sky-detail')?.dataset.skyPlanet === 'Moon' && $moonInFocus",
        ),
      );
      expect(sky.requests, hasLength(2));
      await web.runJavaScript('''
      (() => {
        const slider = document.querySelector('$slider');
        slider.value = Number(slider.value) + 3 * 3600 * 1000;
        slider.dispatchEvent(new Event('input', {bubbles: true}));
        slider.dispatchEvent(new PointerEvent('pointerup', {bubbles: true}));
      })()
    ''');
      await _until(
        tester,
        'showed the Moon and read the exact scrub instant',
        () async {
          return sky.requests.length == 3 &&
              await has(
                "document.querySelector('.film-sky-detail')?.textContent.includes('Mặt Trăng') && "
                "document.querySelector('[data-sky-quality=exact]') !== null && $moonInFocus",
              );
        },
      );
      expect(sky.requests.last, (sky.requests.first.$1 + 10800000, false));
      await _captureSky(tester, web, 'after-moon-details');

      sky.offline = true;
      await web.runJavaScript('''
      window.filmSkyBeforePlay = Number(document.querySelector('$slider').value);
      window.filmSkyMoonBeforePlay = document.querySelector('.film-sky-detail').textContent;
    ''');
      await click(play);
      await _until(
        tester,
        'followed the Moon as it moved through the loaded sky window offline',
        () => has('''
      Number(document.querySelector('$slider').value) > window.filmSkyBeforePlay + 3600 * 1000 &&
      document.querySelector('.film-sky-detail')?.textContent !== window.filmSkyMoonBeforePlay &&
      $moonInFocus
    '''),
      );
      expect(sky.requests, hasLength(3));
      if (_auditFilmFrames || const bool.fromEnvironment('FILM_CAPTURE_SKY')) {
        await _measureSkyPlayback(tester, web);
      }
      await click(play);
      await _until(
        tester,
        'retained interpolated positions when the exact sample failed offline',
        () => has('''
      document.querySelector('.film-sky-status')?.textContent.includes('đoạn đã tải') &&
      document.querySelector('[data-sky-quality=interpolated]') !== null &&
      document.querySelector('$play').getAttribute('aria-pressed') === 'false'
    '''),
      );
      expect(sky.requests, hasLength(4));
      expect(sky.requests.last.$2, isFalse);
      await _captureSky(tester, web, 'after-offline-interpolation');
      await click(play);
      active.value = false;
      await tester.pump();
      await _until(
        tester,
        'paused when Film became inactive',
        () => has('''
      document.querySelector('$play').getAttribute('aria-pressed') === 'false' &&
      document.querySelector('$toggle').disabled === true
    '''),
      );
      expect(sky.requests, hasLength(4));
      active.value = true;
      await tester.pump();
      await _until(tester, 'reactivated the Film controls', () {
        return has("document.querySelector('$toggle').disabled === false");
      });
      await click(play);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await _until(
        tester,
        'paused when the app went into the background',
        () => has('''
      document.querySelector('$play').getAttribute('aria-pressed') === 'false' &&
      document.querySelector('$toggle').disabled === true
    '''),
      );
      expect(sky.requests, hasLength(4));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _until(tester, 'resumed the Film controls', () {
        return has("document.querySelector('$toggle').disabled === false");
      });
      final compactMoonY = double.parse(
        (await web.runJavaScriptReturningResult(moonY)).toString(),
      );
      await click(skyOptions);
      await _until(tester, 'opened the date and body controls on demand', () {
        return has('''
          document.querySelector('$skyOptions').getAttribute('aria-expanded') === 'true' &&
          document.querySelector('[data-sky-control="date"]') !== null &&
          document.querySelector('$planet').value === 'Moon'
        ''');
      });
      await _until(tester, 'raised the Moon above the expanded Sky panel', () {
        return has('$moonY < $compactMoonY - 0.035');
      });
      await _captureUpcoming(tester, 'after-sky-controls');
      await click(_filmFocus);
      await _until(
        tester,
        'centered the selected Moon with Sky playback available',
        () {
          return has('''
          $_clearFilmSpace &&
          document.querySelector('$play').getClientRects().length > 0 &&
          document.querySelector('[data-sky-control="date"]').getClientRects().length === 0 &&
          $moonInFocus
        ''');
        },
      );
      await _captureSky(tester, web, 'after-sky-focused');
      await click(_filmFocus);
      await _until(
        tester,
        'restored the original Moon framing and Sky date controls',
        () {
          return has('''
          document.querySelector('[data-sky-control="date"]').getClientRects().length > 0 &&
          document.querySelector('$planet').value === 'Moon' && $moonInFocus
        ''');
        },
      );
      await web.runJavaScript('''
      (() => {
        const picker = document.querySelector('$planet');
        picker.value = '';
        picker.dispatchEvent(new Event('change', {bubbles: true}));
      })()
    ''');
      await _until(tester, 'returned to the wide sky when clearing the body', () {
        return has(
          "document.querySelector('.film-sky-detail') === null && !($moonInFocus)",
        );
      });
      await web.runJavaScript('''
      (() => {
        const picker = document.querySelector('$planet');
        picker.value = 'Moon';
        picker.dispatchEvent(new Event('change', {bubbles: true}));
      })()
    ''');
      await _until(tester, 'focused the Moon selected from the list', () {
        return has(moonInFocus);
      });
      await web.runJavaScript(
        "window.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape'}))",
      );
      await _until(
        tester,
        'lowered the Moon after closing the Sky controls',
        () {
          return has('''
          document.querySelector('$skyOptions')?.getAttribute('aria-expanded') === 'false' &&
          document.querySelector('$planet') === null && $moonInFocus &&
          Math.abs($moonY - $compactMoonY) < 0.025
        ''');
        },
      );
      await _captureSky(tester, web, 'after-sky-compact-dock');
      expect(sky.requests, hasLength(4));
      sky.offline = false;
      final before = await web.runJavaScriptReturningResult(
        'document.querySelector(${jsonEncode(slider)}).value',
      );
      await click('[data-film-panel="upcoming"]');
      await _until(
        tester,
        'showed the Upcoming Rework deck',
        () => has(
          "document.querySelector('[data-upcoming-card]') !== null && "
          "document.querySelector('[data-sky-control]') === null",
        ),
      );
      const timeline = '.film-upcoming-deck';
      const nearest = '[data-upcoming-card="rahu-mars"]';
      const filmTextScale = '''
        Number(getComputedStyle(document.documentElement)
          .getPropertyValue('--film-story-text-scale'))
      ''';
      final originalFilmTextScale = await web.runJavaScriptReturningResult(
        filmTextScale,
      );
      expect(
        await has('''
        (() => {
          const list = document.querySelector('$timeline');
          const next = document.querySelector('$nearest');
          const past = document.querySelector('[data-upcoming-card="recent"]');
          const ongoing = document.querySelector('[data-upcoming-card="ongoing"]');
          const top = list.getBoundingClientRect().top;
          return list.scrollTop > 0 && next.getBoundingClientRect().top < top + 5 &&
            next.getBoundingClientRect().bottom > top &&
            past.getBoundingClientRect().bottom <= top &&
            ongoing.getBoundingClientRect().bottom <= top &&
            past.textContent.includes('Đã xảy ra') &&
            ongoing.textContent.includes('Đang xảy ra') &&
            next.textContent.includes('Tương lai');
        })()
        '''),
        isTrue,
        reason:
            'The timeline starts at the next event and shows lifecycle labels.',
      );
      await _captureUpcoming(tester, 'after-timeline-nearest');
      await web.runJavaScript(
        "document.querySelector('$timeline').scrollTop = 0",
      );
      await _until(tester, 'scrolled back to both earlier events', () {
        return has('''
          document.querySelector('$timeline').scrollTop === 0 &&
          document.querySelector('[data-upcoming-card="recent"]').getBoundingClientRect().top >=
            document.querySelector('$timeline').getBoundingClientRect().top
        ''');
      });
      final lifecycleOrder = await has('''
        Array.from(document.querySelectorAll('$timeline [data-upcoming-timing]'),
          row => row.dataset.upcomingTiming).join('|') ===
          'just_happened|ongoing|future|future|future|future'
      ''');
      await _captureUpcoming(
        tester,
        lifecycleOrder
            ? 'after-timeline-lifecycle-order'
            : 'before-timeline-lifecycle-order',
      );
      expect(
        lifecycleOrder,
        isTrue,
        reason:
            'The completed event comes before the ongoing event even when the ongoing event started earlier.',
      );
      expect(
        await has('''
          document.querySelector('[data-upcoming-card="legacy"]') !== null &&
          document.querySelector('[data-upcoming-card="legacy"] [data-upcoming-status]') === null
        '''),
        isTrue,
        reason:
            'An older response with a past sort time has no lifecycle label.',
      );
      await click('[data-upcoming-card="ongoing"]');
      await _until(tester, 'opened the ongoing detail', () {
        return has("document.querySelector('.film-upcoming-story') !== null");
      });
      final filmAnchor = DateTime.fromMillisecondsSinceEpoch(
        upcoming.requests.single,
        isUtc: true,
      );
      expect(
        await has('''
          (() => {
            const detail = (id) => document.querySelector('[data-upcoming-detail-milestone="' + id + '"]');
            return Date.parse(detail('entry')?.querySelector('time')?.dateTime) ===
                ${filmAnchor.subtract(const Duration(days: 1)).millisecondsSinceEpoch} &&
              detail('exact')?.querySelector('dd')?.textContent.trim() === '' &&
              Date.parse(detail('exit')?.querySelector('time')?.dateTime) ===
                ${filmAnchor.add(const Duration(days: 2)).millisecondsSinceEpoch};
          })()
        '''),
        isTrue,
        reason: 'The recorded interval is shown with a blank exact time.',
      );
      await _captureUpcoming(tester, 'after-detail-missing-exact');
      await click('[data-upcoming-back]');
      await _until(tester, 'returned to the event list', () {
        return has("document.querySelector('$timeline') !== null");
      });
      narrow.value = true;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      await _until(
        tester,
        'kept the timeline scrollable at 320 px with large text',
        () {
          return has('''
          (() => {
            const list = document.querySelector('$timeline');
            const tag = document.querySelector('$nearest [data-upcoming-status]');
            return Math.abs(window.innerWidth - 320) <= 1 &&
              list.scrollHeight > list.clientHeight &&
              list.scrollWidth <= list.clientWidth + 1 &&
              tag.getBoundingClientRect().height >= 20;
          })()
        ''');
        },
      );
      await _captureUpcoming(
        tester,
        'after-timeline-large-text',
        viewport: 'iphone-18-pro-max-320x580',
      );
      narrow.value = false;
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await _until(tester, 'returned to the full Film timeline', () {
        return has('''
          window.innerWidth > 320 && $filmTextScale === $originalFilmTextScale
        ''');
      });
      await web.runJavaScript('''
        const list = document.querySelector('$timeline');
        list.scrollTop = list.scrollHeight;
      ''');
      await _until(tester, 'scrolled forward to the last future event', () {
        return has('''
          document.querySelector('[data-upcoming-card="annular-eclipse"]').getBoundingClientRect().bottom <=
            document.querySelector('$timeline').getBoundingClientRect().bottom + 1
        ''');
      });
      final timelineScroll = await web.runJavaScriptReturningResult(
        "document.querySelector('$timeline').scrollTop",
      );
      await click('[data-upcoming-card="rahu-mars"]');
      await click('[data-upcoming-topic="relationships"]');
      await _until(
        tester,
        'showed the selected Vietnamese Story',
        () => has(
          "document.querySelector('.film-upcoming-story')?.textContent.includes('Cùng lắng nghe')",
        ),
      );
      const detailMilestones = '.film-upcoming-detail-milestones';
      const storyMilestonesVisible =
          '''
        (() => {
          const story = document.querySelector('.film-upcoming-story');
          const dates = story.querySelector('$detailMilestones').getBoundingClientRect();
          const viewport = story.getBoundingClientRect();
          return story.scrollTop > 0 && dates.top >= viewport.top - 1 &&
            dates.bottom <= viewport.bottom + 1;
        })()
      ''';
      expect(
        await has('''
          document.querySelector('.film-caption-copy + $detailMilestones') !== null &&
          document.querySelector('$detailMilestones').getBoundingClientRect().top >=
            document.querySelector('.film-upcoming-story').getBoundingClientRect().bottom - 1
        '''),
        isTrue,
        reason:
            'The dates follow the Story and start below the reading viewport.',
      );
      expect(
        await has('''
          [...document.querySelectorAll('[data-upcoming-detail-milestone]')]
            .map(item => item.querySelector('dt').textContent).join('|') === 'Bắt đầu|Chính xác|Kết thúc' &&
          [...document.querySelectorAll('[data-upcoming-detail-milestone] time')]
            .map(time => Date.parse(time.dateTime)).join('|') ===
            '${filmAnchor.add(const Duration(hours: 2)).millisecondsSinceEpoch}|${filmAnchor.add(const Duration(hours: 4)).millisecondsSinceEpoch}|${filmAnchor.add(const Duration(days: 3)).millisecondsSinceEpoch}'
        '''),
        isTrue,
        reason: 'The three detail dates come from the card milestones.',
      );
      final upcomingLayout = await web.runJavaScriptReturningResult('''
        (() => {
          const panel = document.querySelector('.film-upcoming-panel');
          const scale = parseFloat(getComputedStyle(panel).getPropertyValue('--film-story-text-scale')) || 1;
          const compact = window.innerWidth < window.innerHeight && window.innerHeight <= 660;
          const ceiling = compact
            ? Math.min(59, Math.max(44, 44 + 16 * (scale - 1)))
            : Math.min(55, Math.max(42, 42 + 12 * (scale - 1)));
          const paragraphs = [...panel.querySelectorAll('.film-caption-markdown > *')];
          return JSON.stringify({
            ratio: panel.offsetHeight / panel.closest('.layer').offsetHeight,
            ceiling: ceiling / 100,
            background: getComputedStyle(panel).backgroundColor,
            margins: paragraphs.map(p => parseFloat(getComputedStyle(p).marginTop)),
            width: window.innerWidth, height: window.innerHeight, scale
          });
        })()
      ''');
      debugPrint('Upcoming Story layout: $upcomingLayout');
      expect(
        await has('''
        (() => {
          const panel = document.querySelector('.film-upcoming-panel');
          const paragraphs = [...panel.querySelectorAll('.film-caption-markdown > *')];
          const scale = parseFloat(getComputedStyle(panel).getPropertyValue('--film-story-text-scale')) || 1;
          const compact = window.innerWidth < window.innerHeight && window.innerHeight <= 660;
          const ceiling = compact
            ? Math.min(59, Math.max(44, 44 + 16 * (scale - 1)))
            : Math.min(55, Math.max(42, 42 + 12 * (scale - 1)));
          return getComputedStyle(panel).backgroundColor === 'rgba(0, 0, 0, 0)' &&
            panel.offsetHeight < panel.closest('.layer').offsetHeight * (ceiling / 100 + 0.01) &&
            paragraphs.slice(1).some(paragraph => parseFloat(getComputedStyle(paragraph).marginTop) >= 20);
        })()
      '''),
        isTrue,
        reason:
            'The Story uses spaced captions and leaves most of the scene visible.',
      );
      await _captureUpcoming(tester, 'after-story-before-scrolling');
      await web.runJavaScript('''
        const story = document.querySelector('.film-upcoming-story');
        story.scrollTop = story.scrollHeight;
      ''');
      expect(
        await has(storyMilestonesVisible),
        isTrue,
        reason: 'Readers can scroll to the card dates before playing the Film.',
      );
      await _captureUpcoming(tester, 'after-story-scrolled-to-dates');
      await web.runJavaScript(
        "document.querySelector('.film-upcoming-story').scrollTop = 0",
      );
      const captions = '[data-film-caption-toggle]';
      const focusedStory =
          '''
        $_clearFilmSpace &&
        document.querySelector('.film-upcoming-story').getClientRects().length === 0 &&
        document.querySelector('[data-upcoming-play]:enabled').getClientRects().length > 0
      ''';
      await click(_filmFocus);
      await _until(tester, 'focused the Story with its Play button', () {
        return has(focusedStory);
      });
      final storySceneShare = await focusedSceneShare();
      expect(storySceneShare, greaterThan(.8));
      debugPrint(
        'Focused Story scene covers ${(storySceneShare * 100).toStringAsFixed(1)}% of the screen.',
      );
      await _captureUpcoming(tester, 'after-story-focused');
      await click(_filmFocus);
      await _until(tester, 'returned to the expanded Story', () {
        return has(
          "document.querySelector('$captions')?.getAttribute('aria-expanded') === 'true'",
        );
      });
      await click(captions);
      await _until(tester, 'hid the Story with playback still available', () {
        return has('''
          document.querySelector('$captions').getAttribute('aria-expanded') === 'false' &&
          document.querySelector('.film-upcoming-story').getClientRects().length === 0 &&
          document.querySelector('[data-upcoming-play]:enabled').getClientRects().length > 0
        ''');
      });
      await _captureUpcoming(tester, 'after-story-hidden');
      await click(captions);
      await _until(tester, 'restored the selected Story topic', () {
        return has('''
          document.querySelector('$captions').getAttribute('aria-expanded') === 'true' &&
          document.querySelector('.film-upcoming-story').getClientRects().length > 0 &&
          document.querySelector('[data-upcoming-topic=relationships]').getAttribute('aria-pressed') === 'true'
        ''');
      });
      narrow.value = true;
      await _until(tester, 'resized the same Story to 320 by 580', () {
        return has('''
          Math.abs(window.innerWidth - 320) <= 1 &&
          Math.abs(window.innerHeight - 580) <= 1
        ''');
      });
      final narrowStoryFontSize = double.parse(
        (await web.runJavaScriptReturningResult('''
        (() => {
          const story = document.querySelector('.film-upcoming-story');
          const layer = story.closest('.layer');
          const scale = layer.getBoundingClientRect().width / layer.offsetWidth;
          return parseFloat(getComputedStyle(story).fontSize) * scale;
        })()
        ''')).toString(),
      );
      expect(
        narrowStoryFontSize,
        greaterThanOrEqualTo(14.9),
        reason: 'Story text is at least 15 CSS px in the narrow viewport.',
      );
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      await _until(
        tester,
        'kept the same Story readable and scrollable at 320 px with large text',
        () => has('''
        (() => {
          const story = document.querySelector('.film-upcoming-story');
          const topics = document.querySelector('.film-upcoming-topics');
          const layer = story.closest('.layer');
          const overlay = layer.getBoundingClientRect();
          const scale = overlay.width / layer.offsetWidth;
          const textScale = $filmTextScale;
          return Math.abs(window.innerWidth - 320) <= 1 &&
            Math.abs(overlay.width - window.innerWidth) <= 1 &&
            Math.abs(overlay.height - window.innerHeight) <= 1 &&
            Math.abs(textScale - 1.6) < 0.02 &&
            parseFloat(getComputedStyle(story).fontSize) * scale >=
              $narrowStoryFontSize * (1.6 / $originalFilmTextScale) * 0.98 &&
            story.clientHeight > 0 && story.scrollHeight > story.clientHeight &&
            getComputedStyle(topics).overflowX === 'auto' &&
            topics.querySelector('[aria-pressed=true]').dataset.upcomingTopic === 'relationships' &&
            document.querySelector('[data-sky-control]') === null;
        })()
        '''),
      );
      expect(
        await has('''
        (() => {
          const story = document.querySelector('.film-upcoming-story');
          const play = document.querySelector('[data-upcoming-play]');
          const stage = story.closest('.stage').getBoundingClientRect();
          const storyBounds = story.getBoundingClientRect();
          const playBounds = play.getBoundingClientRect();
          const title = story.querySelector('h1');
          const lastParagraph = story.querySelector('.film-caption-markdown').lastElementChild;
          const dates = story.querySelector('$detailMilestones');
          story.scrollTop = story.scrollHeight;
          const reachesEnd = lastParagraph.getBoundingClientRect().bottom <= storyBounds.bottom + 1;
          const showsDates = dates.getBoundingClientRect().bottom <= storyBounds.bottom + 1;
          const titleScrolls = title?.getBoundingClientRect().bottom < storyBounds.top;
          story.scrollTop = 0;
          return titleScrolls && reachesEnd && showsDates && play.getBoundingClientRect().top === playBounds.top &&
            storyBounds.bottom <= playBounds.top && playBounds.bottom <= stage.bottom;
        })()
        '''),
        isTrue,
        reason: 'The Story and dates scroll above fixed playback controls.',
      );
      await click(_filmFocus);
      await _until(
        tester,
        'cleared over 80 percent at 320 by 580 with large text',
        () => has(focusedStory),
      );
      // Restore the native frame before taking screenshots for the handoff.
      narrow.value = false;
      await _until(tester, 'restored the full Film viewport', () {
        return has('window.innerWidth > 320');
      });
      await _captureUpcoming(tester, 'after-story-focused-large-text');
      await click(_filmFocus);
      await _until(tester, 'restored the Story at the full viewport', () {
        return has('''
          document.querySelector('.film-upcoming-story').getClientRects().length > 0 &&
          document.querySelector('[data-upcoming-topic=relationships]').getAttribute('aria-pressed') === 'true'
        ''');
      });
      await _captureUpcoming(tester, 'after-open-story-large-text');
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await click('[data-upcoming-play]');
      await _until(
        tester,
        'started the Story at the exact Rahu to Mars aspect',
        () {
          return has('''
          document.querySelector('[data-upcoming-angle="-240"]') !== null &&
          document.querySelector('[data-upcoming-milestone=exact]')?.getAttribute('aria-pressed') === 'true' &&
          document.querySelector('[data-upcoming-play]')?.getAttribute('aria-pressed') === 'true' &&
          document.querySelector('.film-caption-phrase-current') !== null
        ''');
        },
      );
      await _until(
        tester,
        'framed one of the two actual planets while introducing the aspect',
        () => has('''
          (() => {
            const shot = document.querySelector('[data-upcoming-shot]');
            const body = shot?.dataset.upcomingShot === 'aspect-receiver' ? 'Mars'
              : shot?.dataset.upcomingShot === 'aspect-source' ? 'Rahu' : null;
            return body && Number(shot.dataset.upcomingShotProgress) > 0.35 &&
              document.querySelector('[data-sky-body="' + body + '"]') !== null;
          })()
        '''),
      );
      await _captureUpcoming(tester, 'after-aspect-receiver');
      expect(
        await has('''
          ['portrait', 'planet-orbit', 'ring-glide', 'foreground'].includes(
            document.querySelector('[data-upcoming-shot]')?.dataset.upcomingComposition
          )
        '''),
        isTrue,
        reason:
            'Upcoming uses a shared cinematic composition for the receiving planet.',
      );
      await _until(
        tester,
        'revealed the signed Rahu to Mars arc in the dedicated camera shot',
        () => has('''
          document.querySelector('[data-upcoming-shot="aspect-arc"]') !== null &&
          document.querySelector('[data-upcoming-angle="-240"]') !== null &&
          document.querySelector('[data-sky-body="Rahu"]') !== null &&
          document.querySelector('[data-sky-body="Mars"]') !== null &&
          document.querySelector('[data-upcoming-angle]').textContent.includes('Δ')
        '''),
      );
      await _captureUpcoming(tester, 'after-aspect-signed-arc');
      expect(
        await has('''
          document.querySelector('[data-upcoming-shot="aspect-arc"]')?.dataset.upcomingComposition === 'aspect-wide' ||
          document.querySelector('[data-upcoming-shot="aspect-arc"]')?.dataset.upcomingComposition === 'overhead'
        '''),
        isTrue,
        reason: 'The exact aspect beat establishes the full signed arc.',
      );
      final readingScroll = double.parse(
        (await web.runJavaScriptReturningResult('''
          (() => {
            const at = document.querySelector('.film-upcoming-story').scrollTop;
            document.querySelector('[data-film-panel="sky"]').click();
            return at;
          })()
        ''')).toString(),
      );
      expect(readingScroll, greaterThan(0));
      final count = sky.requests.length;
      await _until(
        tester,
        'restored the paused sky and its selected body',
        () => has(
          "document.querySelector('.film-sky-detail')?.dataset.skyPlanet === 'Moon' && "
          "document.querySelector('$play').getAttribute('aria-pressed') === 'false'",
        ),
      );
      expect(
        await web.runJavaScriptReturningResult(
          'document.querySelector(${jsonEncode(slider)}).value',
        ),
        before,
      );
      await _captureUpcoming(tester, 'after-sky-compact');
      await click('[data-film-panel="upcoming"]');
      await _until(
        tester,
        'restored the current Story',
        () => has(
          "document.querySelector('[data-upcoming-topic=relationships]')?.getAttribute('aria-pressed') === 'true' && "
          "document.querySelector('[data-upcoming-play]')?.getAttribute('aria-pressed') === 'false'",
        ),
      );
      expect(
        double.parse(
          (await web.runJavaScriptReturningResult(
            "document.querySelector('.film-upcoming-story').scrollTop",
          )).toString(),
        ),
        closeTo(readingScroll, 1),
      );
      expect(upcoming.requests, hasLength(1));
      expect(sky.requests, hasLength(count));
      await click('[data-upcoming-play]');
      await _until(
        tester,
        'resumed the selected Story',
        () => has('''
          document.querySelector('[data-upcoming-play]')?.getAttribute('aria-pressed') === 'true'
        '''),
      );
      await _until(
        tester,
        'revealed the card dates when playback finished',
        () => has('''
          document.querySelector('[data-upcoming-play]')?.getAttribute('aria-pressed') === 'false' &&
          $storyMilestonesVisible
        '''),
      );
      await _captureUpcoming(tester, 'after-story-playback-finished');
      expect(
        tester.widget<PopScope<Object?>>(find.byKey(FilmKey.backScope)).canPop,
        isFalse,
      );
      await tester.binding.handlePopRoute();
      await _until(
        tester,
        'returned to the timeline when leaving the Story',
        () => has("document.querySelector('$timeline') !== null"),
      );
      expect(
        double.parse(
          (await web.runJavaScriptReturningResult(
            "document.querySelector('$timeline').scrollTop",
          )).toString(),
        ),
        closeTo(double.parse(timelineScroll.toString()), 1),
      );
      for (final (id, shot) in [
        ('ingress', 'ingress-crossing'),
        ('mercury-station', 'station-turn'),
        ('annular-eclipse', 'eclipse-maximum'),
      ]) {
        final requestCount = sky.requests.length;
        await click('[data-upcoming-card="$id"]');
        await click('[data-upcoming-play]');
        if (id != 'annular-eclipse') {
          await _until(tester, 'opened a close planet view for $id', () {
            return has('''
              document.querySelector('[data-upcoming-shot="planet"]') !== null &&
              ['portrait', 'planet-orbit'].includes(
                document.querySelector('[data-upcoming-shot="planet"]').dataset.upcomingComposition)
            ''');
          });
        }
        await _until(tester, 'directed the $id Story to $shot', () {
          final fact = switch (shot) {
            'ingress-crossing' => 'Bạch Dương',
            'station-turn' => 'Vệt phóng đại',
            _ => 'Hình khuyên',
          };
          return has('''
            document.querySelector('[data-upcoming-shot="$shot"]') !== null &&
            Number(document.querySelector('[data-upcoming-shot="$shot"]').dataset.upcomingShotProgress) > 0.45 &&
            document.querySelector('.film-upcoming-header')?.textContent.includes('$fact') &&
            document.querySelector('[data-upcoming-play]')?.getAttribute('aria-pressed') === 'true'
          ''');
        });
        expect(
          sky.requests.skip(requestCount).every((request) => !request.$2),
          isTrue,
        );
        expect(sky.requests.length - requestCount, lessThanOrEqualTo(3));
        await _captureUpcoming(tester, 'after-$shot');
        await click('[data-upcoming-back]');
      }
      await web.runJavaScript(
        "window.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape'}))",
      );
      await _until(
        tester,
        'went back to the sky',
        () => has("document.querySelector('$slider') !== null"),
      );
      await click(skyOptions);
      final dateRequestCount = sky.requests.length;
      final chosenUtc = num.parse(
        (await web.runJavaScriptReturningResult('''
          (() => {
            const input = document.querySelector('[data-sky-control="date"]');
            const value = '2018-06-03T17:15';
            Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(input, value);
            input.dispatchEvent(new Event('input', {bubbles: true}));
            input.dispatchEvent(new Event('change', {bubbles: true}));
            return new Date(value).getTime();
          })()
        ''')).toString(),
      ).toInt();
      sky.conjunctionAt = chosenUtc;
      await click('.film-sky-options button[type="submit"]');
      await _until(
        tester,
        'committed the selected local time and collapsed the options',
        () async {
          return sky.requests.length == dateRequestCount + 1 &&
              await has('''
            document.querySelector('$skyOptions').getAttribute('aria-expanded') === 'false' &&
            document.querySelector('[data-sky-quality=exact]') !== null &&
            document.querySelector('$toggle')?.getAttribute('aria-pressed') === 'true' &&
            document.querySelector('$chartToggle')?.getAttribute('aria-pressed') === 'false'
          ''');
        },
      );
      expect(sky.requests.last, (chosenUtc, false));
      await _until(
        tester,
        'separated the three bodies at exact conjunction',
        () {
          return has('''
          (() => {
            const labels = ['Sun', 'Moon', 'Mercury'].map(id =>
              document.querySelector('[data-sky-body="' + id + '"]'));
            if (labels.some(label => !label)) return false;
            const bounds = labels.map(label => label.getBoundingClientRect());
            return bounds.every((a, i) => bounds.slice(i + 1).every(b =>
              a.bottom <= b.top || b.bottom <= a.top ||
              a.right <= b.left || b.right <= a.left));
          })()
        ''');
        },
      );
      await _captureSky(tester, web, 'after-exact-conjunction');
      await click(skyOptions);
      await web.runJavaScript('''
      (() => {
        const picker = document.querySelector('$planet');
        picker.value = 'Ketu';
        picker.dispatchEvent(new Event('change', {bubbles: true}));
      })()
    ''');
      await _until(tester, 'showed Ketu exactly opposite Rahu', () {
        return has('''
          document.querySelector('.film-sky-detail[data-sky-planet="Ketu"]')
            ?.textContent.includes('22,5°') === true
        ''');
      });
      await click(chartToggle);
      await _until(
        tester,
        'restored the original natal scene',
        () => has('''
      document.querySelector('$slider') === null &&
      document.querySelector('$toggle')?.getAttribute('aria-pressed') === 'false' &&
      document.querySelector('$chartToggle')?.getAttribute('aria-pressed') === 'true'
    '''),
      );
      await _captureSky(tester, web, 'after-chart-restored');
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Film plays the four buffered readings and resumes an underrun', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final user = UserEntity(
      id: 'buffered-film-journey',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      accessMode: AccessMode.lifeMap,
      mode: AstrologyMode.western,
      birthDate: DateTime(1990, 12, 2),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'America/Los_Angeles',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(chart: _westernChart),
    )..add(const LifeMapChartEvent.started());
    final film = _FilmRepository(_westernManifest);
    addTearDown(auth.close);
    addTearDown(chart.close);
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
            home: FilmScreen(
              chartIdentity: filmChartIdentity(user),
              isActive: true,
              nativeChrome: true,
              repository: film,
              voicePack: _InstalledEnglishVoicePack(),
              voiceBridgeFactory: FilmOnnxVoice.new,
            ),
          ),
        ),
      ),
    );
    await _until(
      tester,
      'shows Your Sky before the manifest',
      () async => find.byKey(FilmKey.overview).evaluate().isNotEmpty,
    );
    final web = WebViewController.fromPlatform(
      tester
          .widget<WebViewWidget>(find.byKey(FilmKey.webView))
          .platform
          .params
          .controller,
    );
    final pcm = base64Encode(Uint8List(24000 * 2)..[0] = 1);
    await web.runJavaScript('''
      (() => {
        const api = window.AstaraFilm;
        const send = window.AstaraFilmChannel.postMessage.bind(window.AstaraFilmChannel);
        window.AstaraFilmChannel.postMessage = message => {
          if (message.startsWith('{')) {
            const event = JSON.parse(message);
            if (event.type === 'narration.prepare') {
              event.openingDuration = 0;
              event.closingDuration = 0;
              message = JSON.stringify(event);
            }
            if (event.type === 'film.ui') window.bufferedFilmUi = event;
          }
          send(message);
        };
        const install = api.setNarrationPlan;
        api.setNarrationPlan = plan => {
          window.bufferedFilmFirstPlan ??= plan;
          window.bufferedFilmPlan = plan;
          install(plan);
        };
        const clock = api.setNarrationClock;
        api.setNarrationClock = (...args) => {
          window.bufferedFilmClock = { seconds: args[0], playing: args[1], completed: args[3], buffering: args[5] };
          clock(...args);
        };
        let requested = 0;
        api.synthesizeVoice = id => {
          const respond = () => send(JSON.stringify({ type: 'narration.voiceResult', id, sampleRate: 24000, pcm: '$pcm' }));
          if (++requested === 5) window.releaseFifthFilmReading = respond;
          else respond();
        };
      })();
    ''');
    film.deliver.complete();
    await _until(
      tester,
      'requests the deliberately delayed fifth reading',
      () => _has(web, 'typeof window.releaseFifthFilmReading === "function"'),
    );
    expect(
      await _has(
        web,
        'window.bufferedFilmFirstPlan?.streaming === true && window.bufferedFilmFirstPlan.segments.length === 4',
      ),
      isTrue,
    );
    await _until(
      tester,
      'offers Play with four readings while the fifth is blocked',
      () => _has(web, 'window.bufferedFilmUi?.playStatus === "ready"'),
    );
    await _captureFilmVoice('en', 'four-readings-ready', mode: 'western');
    await tester.tap(find.byKey(FilmKey.play));
    await _until(
      tester,
      'starts the first reading before the fifth is available',
      () => _has(web, '''
      window.bufferedFilmClock?.playing === true &&
      window.bufferedFilmPlan.segments.length === 4 &&
      window.bufferedFilmUi?.view === 'reading'
    '''),
    );
    expect(find.byKey(FilmKey.readingCaption), findsOneWidget);
    await _captureFilmVoice('en', 'playing-buffered', mode: 'western');
    await _until(
      tester,
      'holds the scene at the end of buffered audio',
      () => _has(web, '''
      window.bufferedFilmClock?.buffering === true &&
      window.bufferedFilmClock.completed === false &&
      window.bufferedFilmUi?.view === 'reading' && window.bufferedFilmUi.playing === true &&
      window.bufferedFilmUi.locked === true
    '''),
    );
    await _captureFilmVoice('en', 'waiting-for-next-reading', mode: 'western');
    await web.runJavaScript('window.releaseFifthFilmReading();');
    await _until(
      tester,
      'continues into the fifth reading automatically',
      () => _has(web, '''
      window.bufferedFilmPlan.segments.length > 4 && window.bufferedFilmClock?.playing === true &&
      window.bufferedFilmUi?.reading?.id === window.bufferedFilmPlan.segments[4].id
    '''),
    );
    await _captureFilmVoice('en', 'resumed-after-buffer', mode: 'western');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await _until(
      tester,
      'pauses the Film when leaving the app',
      () => _has(web, '''
        window.bufferedFilmClock?.playing === false &&
        window.bufferedFilmUi?.playing === false
      '''),
    );
    if (Platform.isIOS) {
      expect(
        await _has(web, 'navigator.mediaSession?.metadata?.title === "Astara"'),
        isTrue,
        reason: 'The paused system media session should identify Astara',
      );
    }
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  for (final (locale, buttonLabel, engine, sampleRate, sample) in _voiceCases) {
    final bundled = locale == 'en';
    testWidgets(
      bundled
          ? 'plays the bundled English voice in Film without downloading'
          : 'downloads and plays the $locale voice in Film',
      (tester) async {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        final cache = await getTemporaryDirectory();
        final existingPreviews = _voicePreviewFiles(
          cache,
        ).map((file) => file.path).toSet();
        final packDirectory = await cache.createTemp('film_voice_journey_');
        final downloads = Dio();
        final requestedAssets = <String>[];
        const fixtureOrigin = String.fromEnvironment(
          'FILM_VOICE_FIXTURE_ORIGIN',
        );
        downloads.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              final filename = options.uri.pathSegments.last;
              requestedAssets.add(filename);
              if (bundled) {
                handler.reject(DioException(requestOptions: options));
                return;
              }
              if (fixtureOrigin.isNotEmpty) {
                options.path = '$fixtureOrigin/$filename';
              }
              handler.next(options);
            },
          ),
        );
        addTearDown(() => downloads.close(force: true));
        final pack = FilmVoicePackStore(
          locale: locale,
          dio: downloads,
          directory: () async => packDirectory,
        );
        addTearDown(() => packDirectory.delete(recursive: true));
        final user = UserEntity(
          id: '$locale-film-journey',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: locale,
          accessMode: AccessMode.lifeMap,
          mode: AstrologyMode.vedic,
          birthDate: DateTime(1993, 8, 22),
          birthHour: 6,
          birthMinute: 30,
          birthTimezone: 'Asia/Ho_Chi_Minh',
          birthLatitude: 10.78,
          birthLongitude: 106.69,
        );
        final auth = TestAuthBloc(user: user);
        final chart = LifeMapChartBloc(
          FakeLifeMapChartRepository(chart: _chart),
        )..add(const LifeMapChartEvent.started());
        final manifest = FilmManifest(
          filmId: 'verified-film-$locale',
          locale: locale,
          chartRevision: _manifest.chartRevision,
          dashaAsOf: _manifest.dashaAsOf,
          registryVersion: _manifest.registryVersion,
          policyVersion: _manifest.policyVersion,
          knowledgeVersion: _manifest.knowledgeVersion,
          readings: [
            for (final reading in _manifest.readings)
              _reading(
                reading.readingId,
                reading.section,
                reading.slot,
                reading.sceneType,
                reading.toJson()['sceneParams'] as Map<String, Object?>,
                sample,
              ),
          ],
        );
        final film = _FilmRepository(manifest);
        addTearDown(auth.close);
        addTearDown(chart.close);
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
                locale: Locale(locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: FilmScreen(
                  chartIdentity: filmChartIdentity(user),
                  isActive: true,
                  repository: film,
                  voicePack: pack,
                ),
              ),
            ),
          ),
        );
        await _until(
          tester,
          'opened',
          () async => find.byKey(FilmKey.webView).evaluate().isNotEmpty,
        );
        final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
        final web = WebViewController.fromPlatform(
          view.platform.params.controller,
        );
        const voiceButton = "document.querySelector('.film-voice-toggle')";
        await _until(tester, 'showed the $locale voice button', () {
          return _has(
            web,
            '$voiceButton?.getAttribute("aria-label") === ${jsonEncode(buttonLabel)}',
          );
        });
        await web.runJavaScript('''
      (() => {
        const bridge = window.AstaraFilm;
        const install = bridge.setNarrationPlan;
        const fail = bridge.setNarrationError;
        const clock = bridge.setNarrationClock;
        const synthesize = bridge.synthesizeVoice;
        bridge.setNarrationClock = (...args) => {
          window.filmVoiceTestClock = { seconds: args[0], playing: args[1] };
          clock(...args);
        };
        window.filmVoiceRendererCalls = 0;
        bridge.synthesizeVoice = (...args) => {
          window.filmVoiceRendererCalls++;
          synthesize(...args);
        };
        bridge.setNarrationPlan = plan => {
          window.filmVoiceTestFirstPlan ??= plan;
          window.filmVoiceTestPlan = plan;
          install(plan);
        };
        bridge.setNarrationError = (...args) => { window.filmVoiceTestFailed = true; fail(...args); };
      })()
    ''');
        film.deliver.complete();
        await _until(tester, 'prepared $locale Film before any download', () {
          return _has(
            web,
            '!!window.filmVoiceTestPlan || window.filmVoiceTestFailed === true',
          );
        });
        expect(
          await _has(web, '!!window.filmVoiceTestPlan?.voiceEngine'),
          bundled ? isTrue : isFalse,
        );
        if (bundled) {
          expect(await pack.isInstalled(), isTrue);
          expect(pack.downloadBytes, 0);
          expect(requestedAssets, isEmpty);
          expect(
            await _has(
              web,
              'window.filmVoiceTestFirstPlan.streaming === true && window.filmVoiceTestFirstPlan.segments.length === 4',
            ),
            isTrue,
          );
          await _until(
            tester,
            'finishes generating the bundled narration',
            () => _has(
              web,
              'window.filmVoiceTestPlan?.streaming !== true && window.filmVoiceRendererCalls === 0',
            ),
          );
        }
        await web.runJavaScript('$voiceButton.click()');
        final download = find.byKey(FilmKey.voiceDownload);
        if (!bundled) {
          await _until(
            tester,
            'offered the voice pack',
            () async => download.evaluate().isNotEmpty,
          );
          await _captureFilmVoice(locale, 'before-download');
          await tester.tap(download);
        }
        final preview = find.byKey(FilmKey.voicePreview);
        await _until(
          tester,
          'offered the installed voice preview',
          () async => preview.evaluate().isNotEmpty,
        );
        expect(await pack.isInstalled(), isTrue);
        if (bundled) {
          expect(download, findsNothing);
          expect(find.byKey(FilmKey.voiceRemove), findsNothing);
          expect(requestedAssets, isEmpty);
        }
        if (!bundled) downloads.close(force: true);
        await _captureFilmVoice(
          locale,
          bundled ? 'after-bundled-ready' : 'after-installed',
        );
        await tester.tap(preview);
        List<File> previews() => _voicePreviewFiles(
          cache,
        ).where((file) => !existingPreviews.contains(file.path)).toList();
        await _until(
          tester,
          'generated preview audio',
          () async => previews().isNotEmpty,
        );
        final previewFile = previews().last;
        final previewPcm = previewFile.openSync();
        try {
          previewPcm.setPositionSync(24);
          final rate = ByteData.sublistView(previewPcm.readSync(4));
          expect(rate.getUint32(0, Endian.little), sampleRate);
          previewPcm.setPositionSync(44);
          expect(
            previewPcm.readSync(sampleRate * 2).any((byte) => byte != 0),
            isTrue,
          );
        } finally {
          previewPcm.closeSync();
        }
        if (const bool.fromEnvironment('FILM_CAPTURE_UI')) {
          await previewFile.copy('${cache.path}/film-voice-$locale-sample.wav');
        }
        await tester.tap(find.byKey(FilmKey.voiceClose));
        await _until(tester, 'installed the ONNX narration timeline', () {
          return _has(
            web,
            'window.filmVoiceTestPlan?.voiceEngine === ${jsonEncode(engine)} && window.filmVoiceTestPlan.streaming !== true${bundled ? '' : ' && window.filmVoiceRendererCalls === 0'}',
          );
        });
        expect(film.locale, locale);
        if (bundled) {
          expect(requestedAssets, isEmpty);
          await web.runJavaScript('''
            Array.from(document.querySelectorAll('button')).find((b) =>
              b.getAttribute("aria-label") === 'Play film')?.click();
          ''');
          await _until(tester, 'plays the bundled English narration', () {
            return _has(web, '''
              window.filmVoiceTestClock?.playing === true &&
              window.filmVoiceTestClock.seconds > window.filmVoiceTestPlan.segments[0].start + 0.15 &&
              document.querySelector('.film-caption-copy .film-caption-phrase-current') !== null
            ''');
          });
          expect(requestedAssets, isEmpty);
          await _captureFilmVoice(locale, 'after-bundled-playing');
        } else if (locale != 'vi') {
          expect(
            await _has(web, 'window.filmVoiceRendererCalls === 0'),
            isTrue,
          );
          await web.runJavaScript('$voiceButton.click()');
          final remove = find.byKey(FilmKey.voiceRemove);
          await _until(
            tester,
            'offered removal',
            () async => remove.evaluate().isNotEmpty,
          );
          await tester.tap(remove);
          await _until(
            tester,
            'returned to the download button',
            () async => download.evaluate().isNotEmpty,
          );
          expect(await pack.isInstalled(), isFalse);
          await web.runJavaScript(
            'delete window.filmVoiceTestPlan; delete window.filmVoiceTestFailed;',
          );
          await tester.tap(find.byKey(FilmKey.voiceClose));
          await _until(tester, 'restored the device voice', () {
            return _has(
              web,
              '!!window.filmVoiceTestPlan || window.filmVoiceTestFailed === true',
            );
          });
          expect(
            await _has(web, '!!window.filmVoiceTestPlan?.voiceEngine'),
            isFalse,
          );
        } else {
          expect(
            await _has(web, 'window.filmVoiceRendererCalls === 0'),
            isTrue,
          );
          await web.runJavaScript('''
      Array.from(document.querySelectorAll('button')).find((b) =>
        b.getAttribute("aria-label") === 'Phát phim')?.click();
    ''');
          await _until(
            tester,
            'played the Earth dive with Vietnamese narration prepared',
            () {
              return _has(web, r'''
              (() => {
                const video = document.querySelector('video[src$="earth-dive.mp4"]');
                if (!video || video.paused || video.currentTime < 0.3) return false;
                window.filmVoiceTestEarthVideo = video;
                return true;
              })()
            ''');
            },
          );
          await _until(tester, 'played the ONNX reading', () {
            return _has(web, '''
              window.filmVoiceTestClock?.playing === true &&
              window.filmVoiceTestClock.seconds > window.filmVoiceTestPlan.segments[0].start + 0.15 &&
              document.querySelector('.film-caption-copy .film-caption-phrase-current') !== null &&
              document.querySelector('.film-reading [aria-label="Tạm dừng"]:enabled') !== null &&
              document.querySelector('.film-reading [aria-label="Đoạn tiếp theo"]:disabled') !== null
              ''');
          });
          expect(find.byKey(FilmKey.loadError), findsNothing);
          expect(
            await _has(web, '''
              window.filmVoiceRendererCalls === 0 &&
              window.filmVoiceTestEarthVideo.paused &&
              !window.filmVoiceTestEarthVideo.hasAttribute('src')
            '''),
            isTrue,
            reason:
                'The chart reads aloud after releasing the video without renderer voice synthesis',
          );
          await web.runJavaScript('delete window.filmVoiceTestEarthVideo;');
          if (const bool.fromEnvironment('FILM_CAPTURE_UI')) {
            await Future<void>.delayed(const Duration(seconds: 1));
            await tester.pump();
          }
          await _captureFilmVoice(locale, 'after-playing');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
      skip:
          !const bool.fromEnvironment('FILM_VOICE_DEVICE_TEST') ||
          (_testVoiceLocale.isNotEmpty && _testVoiceLocale != locale),
    );
  }

  testWidgets(
    'plays the opening continuously and locks scene navigation during the Film',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final cache = await getTemporaryDirectory();
      final existingAudio = _filmAudioFiles(cache).toSet();
      final user = UserEntity(
        id: 'film-journey',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
        accessMode: AccessMode.lifeMap,
        mode: AstrologyMode.vedic,
        birthDate: DateTime(1993, 8, 22),
        birthHour: 6,
        birthMinute: 30,
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthLatitude: 10.78,
        birthLongitude: 106.69,
      );
      final auth = TestAuthBloc(user: user);
      final chart = LifeMapChartBloc(FakeLifeMapChartRepository(chart: _chart))
        ..add(const LifeMapChartEvent.started());
      final film = _FilmRepository();
      addTearDown(auth.close);
      addTearDown(chart.close);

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
              home: FilmScreen(
                chartIdentity: filmChartIdentity(user),
                isActive: true,
                repository: film,
              ),
            ),
          ),
        ),
      );
      await _until(tester, 'mounted the native WebView', () async {
        return find.byKey(FilmKey.webView).evaluate().length == 1;
      });

      final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
      final web = WebViewController.fromPlatform(
        view.platform.params.controller,
      );
      await _until(tester, 'requested the committed film', () async {
        final bridgeReady = await _has(
          web,
          'typeof window.AstaraFilm?.setManifest === "function"',
        );
        return bridgeReady && film.requests == 1;
      });
      expect(film.locale, 'en');
      expect(film.mode, AstrologyMode.vedic);
      await _until(
        tester,
        'waited for AI content before offering playback',
        () {
          return _has(web, '''
          Array.from(document.querySelectorAll('button:disabled'))
            .some(button => button.textContent === 'Preparing film…') &&
          document.querySelector('[aria-label="Play film"], .film-opening-controls') === null
        ''');
        },
      );
      await _until(tester, 'preloaded bundled Nakshatra models', () {
        return _has(web, r'''
          (() => {
            const paths = performance.getEntriesByType('resource')
              .map(entry => new URL(entry.name).pathname)
              .filter(path => /^\/models\/\d{2}_[a-z_]+\.glb$/.test(path));
            window.filmTestRelicRequests = paths.length;
            return new Set(paths).size === 27;
          })()
        ''');
      });
      await web.runJavaScript('''
        (() => {
          const bridge = window.AstaraFilm;
          const install = bridge.setNarrationPlan;
          const fail = bridge.setNarrationError;
          const clock = bridge.setNarrationClock;
          bridge.setNarrationClock = (seconds, playing, rate, completed) => {
            window.filmTestNativeClock = { seconds, playing };
            clock(seconds, playing, rate, completed);
          };
          const channel = window.AstaraFilmChannel;
          const send = channel.postMessage.bind(channel);
          window.filmTestFullFilmStarts = [];
          const recordAndSend = message => {
            if (message.startsWith('{')) {
              const command = JSON.parse(message);
              if (command.type === 'narration.playFilm') {
                window.filmTestFullFilmStarts.push(command);
              }
            }
            send(message);
          };
          // Android exposes postMessage as a read-only native method.
          window.AstaraFilmChannel = { postMessage: recordAndSend };
          window.filmTestCanRecordStarts =
            window.AstaraFilmChannel.postMessage === recordAndSend;
          for (const name of ['loadedmetadata', 'playing', 'waiting', 'error']) {
            document.addEventListener(name, (event) => {
              if (!(event.target instanceof HTMLVideoElement) ||
                  !event.target.src.endsWith('/video/earth-dive.mp4')) return;
              (window.filmTestEarthEvents ??= []).push(name);
              if (name === 'loadedmetadata') {
                window.filmTestEarthMetadataMs =
                  performance.now();
              }
            }, true);
          }
          const context = WebGL2RenderingContext.prototype;
          const bufferData = context.bufferData;
          window.filmTestOpeningBuffers = 0;
          context.bufferData = function (...args) {
            const elapsed = performance.now() - window.filmTestOpeningAt;
            if (elapsed >= 2000 && elapsed < 3500) window.filmTestOpeningBuffers++;
            return bufferData.apply(this, args);
          };
          bridge.setNarrationPlan = (plan) => {
            if (plan.filmId === '${_manifest.filmId}') {
              if (plan.streaming) return;
              window.filmTestPlan = plan;
              window.filmTestInstall = () => {
                install(plan);
                window.filmTestVoice = 'ready';
              };
            } else {
              install(plan);
            }
          };
          bridge.setNarrationError = (message, filmId) => {
            fail(message, filmId);
            window.filmTestVoice = 'unavailable';
          };
          const AudioContextType = window.AudioContext ?? window.webkitAudioContext;
          const createSource = AudioContextType.prototype.createBufferSource;
          AudioContextType.prototype.createBufferSource = function () {
            const source = createSource.call(this);
            window.filmTestAudioContext = this;
            const start = source.start;
            source.start = function (...args) {
              start.apply(this, args);
              window.filmTestCueScheduled = true;
            };
            return source;
          };
        })()
      ''');
      expect(
        await _has(web, 'window.filmTestCanRecordStarts'),
        isTrue,
        reason:
            'The WebView bridge needs to record the outgoing narration start',
      );
      film.deliver.complete();
      final first = jsonEncode(_manifest.readings.first.markdown);
      await _until(tester, 'received the system voice result', () {
        return _has(web, '''
          typeof window.filmTestInstall === 'function' ||
          window.filmTestVoice === 'unavailable'
        ''');
      });
      if (Platform.isIOS) {
        expect(
          await _has(web, '''
            Array.from(document.querySelectorAll('button:disabled'))
              .some(button => button.textContent === 'Preparing narration…') &&
            document.querySelector('[aria-label="Play film"]') === null
          '''),
          isTrue,
          reason: 'Film must wait for the system voice before offering Play',
        );
      }
      await web.runJavaScript('window.filmTestInstall?.()');
      final voiceReady = await _has(web, "window.filmTestVoice === 'ready'");
      if (Platform.isIOS) expect(voiceReady, isTrue);
      if (voiceReady) {
        final duration = double.parse(
          (await web.runJavaScriptReturningResult(
            'window.filmTestPlan.totalDuration',
          )).toString(),
        );
        await _until(tester, 'assembled the complete narration WAV', () async {
          return _filmAudioFiles(cache).any(
            (path) =>
                !existingAudio.contains(path) &&
                File(path).lengthSync() == 44 + (duration * 44100).round() * 2,
          );
        });
        final trackPath = _filmAudioFiles(
          cache,
        ).singleWhere((path) => !existingAudio.contains(path));
        final start = double.parse(
          (await web.runJavaScriptReturningResult(
            'window.filmTestPlan.segments[0].start',
          )).toString(),
        );
        final track = File(trackPath).openSync();
        try {
          // The native track is 44.1 kHz mono PCM with a 44-byte WAV header.
          track.setPositionSync(44 + (start * 44100).round() * 2);
          expect(
            track.readSync(44100 * 2).any((byte) => byte != 0),
            isTrue,
            reason: 'The first reading must contain audible PCM samples',
          );
        } finally {
          track.closeSync();
        }
      }
      debugPrint(
        voiceReady ? 'Film used system TTS.' : 'Film used text timing.',
      );
      final playLabel = voiceReady ? 'Play film' : 'Play without narration';
      await _until(tester, 'enabled Film playback', () {
        return _has(
          web,
          'document.querySelector(\'[aria-label="$playLabel"]\') !== null',
        );
      });
      expect(
        await _has(web, r'''
          document.querySelector('.film-opening-controls, .film-caption-markdown') === null
        '''),
        isTrue,
        reason: 'Preparing narration must leave the Film at the Play button',
      );
      if (Platform.isIOS) {
        await _until(tester, 'buffers Earth dive on Your Sky before Play', () {
          return _has(web, r'''
            document.querySelector('video[src$="earth-dive.mp4"]')?.readyState >= 1
          ''');
        });
        // Simulate a previous player leaving the shared session on ambient.
        await (await AudioSession.instance).configure(
          const AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.ambient,
          ),
        );
      }
      await web.runJavaScript(
        'window.filmTestOpeningAt = performance.now(); '
        "document.querySelector('[aria-label=\"$playLabel\"]').click()",
      );
      if (voiceReady) {
        await _until(tester, 'scheduled sound during the opening', () {
          return _has(web, '''
            window.filmTestCueScheduled === true &&
            window.filmTestAudioContext?.state === 'running' &&
            document.querySelector('.film-caption-markdown') === null &&
            document.querySelector('.film-opening-controls') === null &&
            (!navigator.audioSession || navigator.audioSession.type === 'playback')
          ''');
        });
      }
      if (Platform.isIOS) {
        await _until(tester, 'activated media audio for the opening', () async {
          return await AVAudioSession().category ==
              AVAudioSessionCategory.playback;
        });
      }
      if (voiceReady) {
        await _capture(tester, 'opening-solar-system', 'vedic');
        await _until(tester, 'started playing the Earth dive video', () {
          return _has(web, r'''
            (() => {
              const video = document.querySelector('video[src$="earth-dive.mp4"]');
              return video !== null && !video.paused && video.currentTime > 0.3;
            })()
          ''');
        });
        final openingBuffers = await web.runJavaScriptReturningResult(
          'window.filmTestOpeningBuffers',
        );
        expect(
          await _has(
            web,
            'window.filmTestEarthMetadataMs < window.filmTestOpeningAt',
          ),
          isTrue,
          reason: 'Load the video on Your Sky before starting the animation',
        );
        debugPrint(
          'Film opening: $openingBuffers new GPU buffers during the rewind',
        );
        await _captureNativeFilm('after-earth-dive', mode: 'vedic');
        expect(
          num.parse(openingBuffers.toString()),
          lessThan(80),
          reason: 'Reuse geometry while the planets move along their orbits',
        );
        expect(
          await _has(web, 'window.filmTestFullFilmStarts.length === 0'),
          isTrue,
          reason: 'The opening should run before the narration player starts',
        );
        await web.runJavaScript('''
          window.AstaraFilm.setNarrationClock(4.25, false, 1);
        ''');
        await _until(tester, 'kept playing after a paused audio update', () {
          return _has(web, r'''
            (() => {
              const video = document.querySelector('video[src$="earth-dive.mp4"]');
              return video !== null && !video.paused && video.currentTime > 0.5 &&
                document.querySelector('.film-opening-controls') === null;
            })()
          ''');
        });
        await web.runJavaScript(r'''
          window.filmTestEarthVideo = document.querySelector('video[src$="earth-dive.mp4"]');
          window.filmTestEarthTimeBeforePause = window.filmTestEarthVideo.currentTime;
        ''');
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await _until(tester, 'suspended the video while Film was inactive', () {
          return _has(web, 'window.filmTestEarthVideo.paused === true');
        });
        await web.runJavaScript('window.filmTestEarthEvents = []');
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await _until(tester, 'resumed the Earth dive automatically', () {
          return _has(web, r'''
            (() => {
              const video = document.querySelector('video[src$="earth-dive.mp4"]');
              return video === window.filmTestEarthVideo && !video.paused &&
                video.currentTime > window.filmTestEarthTimeBeforePause + 0.15 &&
                window.filmTestEarthEvents.includes('playing') &&
                document.querySelector('.film-opening-controls') === null;
            })()
          ''');
        });
        await _capture(tester, 'earth-dive-automatic-resume', 'vedic');
        await _until(tester, 'passed the Earth dive cut without pausing', () {
          return _has(web, r'''
            !window.filmTestEarthEvents?.includes('error') &&
            document.querySelector('video[src$="earth-dive.mp4"], .film-opening-controls') === null
          ''');
        });
        expect(
          await _has(web, '''
            window.filmTestEarthVideo?.paused === true &&
            !window.filmTestEarthVideo.hasAttribute('src')
          '''),
          isTrue,
          reason: 'Release the opening video source before rendering the chart',
        );
        await web.runJavaScript('delete window.filmTestEarthVideo;');
        await _until(tester, 'reached the meteor sweep without pausing', () {
          return _has(web, '''
            document.querySelector('[data-opening-meteors]') !== null &&
            document.querySelector('.film-opening-controls') === null &&
            !/Pisces rising/i.test(document.body.textContent)
          ''');
        });
      }
      await _until(tester, 'advanced to the first narration caption', () {
        return _has(web, '''
          (() => {
            const caption = document.querySelector('.film-caption-markdown');
            if (caption?.textContent.trim() !== $first ||
                ($voiceReady && (!caption.querySelector('.film-caption-phrase-current') ||
                  window.filmTestNativeClock?.playing !== true ||
                  window.filmTestNativeClock.seconds <= window.filmTestPlan.openingDuration + 0.15))) return false;
            return document.querySelector('[aria-label="Pause film"]') !== null;
          })()
        ''');
      });
      await _capture(tester, 'full-film-playing', 'vedic');
      await _expectLockedSceneControls(web);
      await web.runJavaScript('''
        document.querySelector('.film-reading [aria-label="Next reading"]').click();
        for (const key of ['ArrowRight', 'ArrowLeft', 'Escape']) {
          document.querySelector('.stage').dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true }));
        }
      ''');
      expect(
        await _has(web, '''
          document.querySelector('.film-caption-markdown')?.textContent.trim() === $first &&
          document.querySelector('.film-reading [aria-label="Pause film"]:enabled') !== null
        '''),
        isTrue,
        reason: 'Scene input must leave the Film playing the current reading',
      );
      await _until(tester, 'advanced to the next reading on its own', () {
        return _has(web, '''
          document.querySelector('.film-caption-markdown strong')?.innerText === 'clear thread' &&
          document.querySelector('.film-reading [aria-label="Next reading"]:disabled') !== null &&
          document.querySelector('.film-reading [aria-label="Pause film"]:enabled') !== null
        ''');
      });
      await web.runJavaScript('''
        document.querySelector('[aria-label="Pause film"]').click();
      ''');
      if (voiceReady) {
        expect(
          await _has(web, '''
            window.filmTestFullFilmStarts.length === 1 &&
            Math.abs(window.filmTestFullFilmStarts[0].seconds - window.filmTestPlan.openingDuration) < 0.001
          '''),
          isTrue,
          reason: 'The voice should start at the cut to the first reading',
        );
      }
      await _until(tester, 'paused the playback clock', () {
        return _has(web, '''
          document.querySelector('.film-reading [aria-label="$playLabel"]:enabled') !== null &&
          document.querySelector('.film-reading [aria-label="Next reading"]:enabled') !== null
        ''');
      });
      await _capture(tester, 'full-film-paused', 'vedic', web: web);
      expect(
        await _has(web, r'''
          performance.getEntriesByType('resource')
            .filter(entry => /^\/models\/\d{2}_[a-z_]+\.glb$/.test(new URL(entry.name).pathname))
            .length === window.filmTestRelicRequests
        '''),
        isTrue,
        reason: 'The first reading retains the preloaded Nakshatra ring',
      );
      await web.runJavaScript('''
        document.querySelector('.film-reading [aria-label="Previous reading"]').click();
      ''');
      await _until(tester, 'went back to the first reading while paused', () {
        return _has(web, '''
          document.querySelector('.film-caption-markdown')?.textContent.trim() === $first
        ''');
      });
      await web.runJavaScript(
        "document.querySelector('[aria-label=\"Next reading\"]').click()",
      );
      await _until(
        tester,
        'sought to the next caption with semantic emphasis',
        () {
          return _has(web, '''
            (() => {
              const phrase = document.querySelector('.film-caption-markdown strong');
              return phrase?.innerText === 'clear thread' &&
                getComputedStyle(phrase.closest('.film-reading')).opacity === '1';
            })()
          ''');
        },
      );
      if (voiceReady) {
        expect(
          await _has(web, '''
            (() => {
              const lord = window.filmTestPlan.segments.find((segment) => segment.id === 'lord');
              const next = window.filmTestPlan.segments.find((segment) => segment.id === 'moon');
              return lord.speechDuration + 1.25 < 7.75 && lord.duration >= 7.75
                && Math.abs(lord.start + lord.duration - next.start) < 0.001;
            })()
          '''),
          isTrue,
          reason:
              'the short two-part lordship shot has time to hold both targets',
        );
        await web.runJavaScript('''
          const send = window.AstaraFilmChannel.postMessage.bind(window.AstaraFilmChannel);
          window.AstaraFilmChannel.postMessage = (message) => {
            if (message.startsWith('{')) {
              const cue = JSON.parse(message);
              if (cue.type === 'narration.play') window.filmTestReplayCue = cue;
            }
            send(message);
          };
          document.querySelector('[data-film-reading-action="replay"]').click();
        ''');
        expect(
          await _has(web, '''
            window.filmTestReplayCue?.seconds === window.filmTestPlan.segments[1].start
          '''),
          isTrue,
          reason:
              'Replay restarts the same committed reading on the native clock',
        );
        await web.runJavaScript('''
          window.AstaraFilm.setNarrationError('Voice unavailable', '${_manifest.filmId}');
        ''');
        await _until(tester, 'offered playback without an available voice', () {
          return _has(web, '''
            document.querySelector('[aria-label="Play without narration"]:enabled') !== null
          ''');
        });
      }
      expect(film.requests, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Western Film waits for AI and plays from Your Sky', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final user = UserEntity(
      id: 'western-film-journey',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      accessMode: AccessMode.lifeMap,
      mode: AstrologyMode.western,
      birthDate: DateTime(1993, 8, 22),
      birthHour: 6,
      birthMinute: 30,
      birthTimezone: 'Asia/Ho_Chi_Minh',
    );
    final auth = TestAuthBloc(user: user);
    final chart = LifeMapChartBloc(
      FakeLifeMapChartRepository(chart: _westernChart),
    );
    final film = _FilmRepository(_westernManifest);
    addTearDown(auth.close);
    addTearDown(chart.close);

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
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeScaffold(
              selectedIndex: AppBottomNavDestination.film.index,
              onNavigationTap: (_) {},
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
    await _until(tester, 'mounted the Western WebView', () async {
      return find.byKey(FilmKey.webView).evaluate().length == 1;
    });
    final web = WebViewController.fromPlatform(
      tester
          .widget<WebViewWidget>(find.byKey(FilmKey.webView))
          .platform
          .params
          .controller,
    );
    await _until(tester, 'loaded the bridge before the chart', () {
      return _has(web, "typeof window.AstaraFilm?.setChart === 'function'");
    });
    // Observe the rendered Three.js scene before the chart creates its canvas.
    await web.runJavaScript('''
      window.__THREE_DEVTOOLS__ = new EventTarget();
      window.__THREE_DEVTOOLS__.addEventListener('observe', ({detail}) => {
        if (!detail.isWebGLRenderer) return;
        const render = detail.render;
        detail.render = function(scene, camera) {
          const result = render.call(this, scene, camera);
          window.filmTestScene = scene;
          window.filmTestCamera = camera;
          window.filmTestFrame = (window.filmTestFrame ?? 0) + 1;
          if (window.filmTestFlight?.length < 900) {
            const position = camera.position.toArray();
            const direction = camera.getWorldDirection(camera.position.clone()).toArray();
            window.filmTestFlight.push({position, direction});
          }
          return result;
        };
      });
    ''');
    chart.add(const LifeMapChartEvent.started());
    await _until(tester, 'showed the Western chart and waited for AI', () {
      return _has(web, '''
        Array.from(document.querySelectorAll('button:disabled'))
          .some(button => button.textContent === 'Preparing film…') &&
        document.querySelector('[aria-label="Play film"], .film-opening-controls, .film-editorial-reading') === null
      ''');
    });
    await _until(tester, 'requested the Western manifest', () async {
      return film.requests == 1;
    });
    expect(film.mode, AstrologyMode.western);
    await _capture(tester, 'pending', 'western');
    await web.runJavaScript('''
      document.querySelector('[data-film-all-readings]').click();
    ''');
    await _until(tester, 'offered English All Readings while waiting', () {
      return _has(web, '''
        document.querySelector('.drawer')?.textContent.includes('Jupiter in Cancer') === true &&
        !document.querySelector('.drawer').textContent.includes('Film Overview')
      ''');
    });
    await _capture(tester, 'all-readings-pending', 'western');
    await web.runJavaScript('''
      const bridge = window.AstaraFilm;
      const install = bridge.setNarrationPlan;
      bridge.setNarrationPlan = plan => {
        window.filmTestPlan = plan;
        install(plan);
      };
      const send = window.AstaraFilmChannel.postMessage.bind(window.AstaraFilmChannel);
      window.AstaraFilmChannel.postMessage = message => {
        if (message.startsWith('{')) {
          const cue = JSON.parse(message);
          if (cue.type === 'narration.playOpening') window.filmTestOpening = true;
          if (cue.type === 'narration.playFilm') window.filmTestClip = cue;
        }
        send(message);
      };
    ''');
    film.deliver.complete();
    await _until(tester, 'prepares the committed film', () {
      return _has(web, '''
        document.querySelector('.drawer')?.textContent.includes('Jupiter in Cancer') === true &&
        Boolean(window.filmTestPlan)
      ''');
    });
    expect(
      await _has(web, '''
      ![...document.querySelectorAll('.drawer button, .drawer h3')].some(element =>
        ['Film Overview', 'Chart Overview', 'Birth Chart Overview'].includes(element.textContent.trim()))
    '''),
      isTrue,
    );
    await _capture(tester, 'all-readings-ready', 'western');
    await web.runJavaScript('''
      document.querySelector('.drawer > div button').click();
      document.querySelector('[aria-label="Play film"]').click();
    ''');
    await _until(tester, 'starts at the full Film opening', () {
      return _has(web, 'window.filmTestOpening === true');
    });
    await _until(tester, 'starts the full narration timeline', () {
      return _has(web, '''
        Boolean(window.filmTestClip) && window.filmTestClip.clipStart === undefined &&
        window.filmTestClip.clipEnd === undefined
      ''');
    });
    await _expectLockedSceneControls(web);
    await web.runJavaScript('''
      window.filmTestSetClock = window.AstaraFilm.setNarrationClock;
      window.AstaraFilm.setNarrationClock = () => {};
      window.filmTestWideShot = window.filmTestPlan.segments.find(segment => segment.id === 'sky');
      window.filmTestWedges = () => {
        const wedges = [];
        window.filmTestScene?.traverseVisible(object => {
          if (object.isMesh && object.geometry.type === 'RingGeometry' &&
              object.morphTargetInfluences?.[0] > 0.999) wedges.push(object);
        });
        return wedges;
      };
    ''');
    for (final fraction in [0.45, 0.85]) {
      await web.runJavaScript('''
        window.filmTestSeekFrame = window.filmTestFrame;
        window.filmTestSetClock(window.filmTestWideShot.start +
          window.filmTestWideShot.duration * $fraction, false);
      ''');
      await _until(tester, 'opened the twelve overview color sectors', () {
        return _has(web, '''
          window.filmTestFrame >= window.filmTestSeekFrame + 2 &&
          window.filmTestWedges().length === 12
        ''');
      });
      expect(
        await _has(web, '''
          window.filmTestWedges().every(wedge => {
            const {thetaStart, thetaLength} = wedge.geometry.parameters;
            const angle = thetaStart + thetaLength / 2;
            const center = wedge.localToWorld(wedge.position.clone().set(
              30 * Math.cos(angle), 30 * Math.sin(angle), 0));
            const longitude = Math.atan2(-center.z, center.x) * 180 / Math.PI;
            const signCenter = Math.round((angle * 180 / Math.PI - 15) / 30) * 30 + 15;
            return Math.abs((longitude - signCenter + 540) % 360 - 180) < 0.01;
          })
        '''),
        isTrue,
        reason: 'All twelve color sectors stay centered on their zodiac signs',
      );
      if (fraction == 0.45) {
        await web.runJavaScript('''
          window.filmTestFirstCamera = window.filmTestCamera.position.clone();
        ''');
      }
    }
    expect(
      await _has(web, '''
        window.filmTestCamera.position.distanceTo(window.filmTestFirstCamera) > 0.01
      '''),
      isTrue,
      reason: 'The overview camera continues moving with the aligned sectors',
    );
    await _until(tester, 'received the complete Film timeline', () {
      return _has(web, 'window.filmTestPlan?.streaming !== true');
    });
    // Observe the real Three.js camera through a long placement reading.
    // Both the whole-house context and the close planet should be visible.
    await web.runJavaScript('''
      window.filmTestPlacement = window.filmTestPlan.segments.find(segment => segment.id === 'personality');
      window.filmTestCompositions = [];
    ''');
    for (final fraction in [0.15, 0.27, 0.39, 0.51, 0.63, 0.75, 0.87, 0.97]) {
      await web.runJavaScript('''
        window.filmTestSeekFrame = window.filmTestFrame;
        window.filmTestSetClock(window.filmTestPlacement.start +
          window.filmTestPlacement.duration * $fraction, false);
      ''');
      await _until(tester, 'rendered the narrated placement composition', () {
        return _has(
          web,
          'window.filmTestFrame >= window.filmTestSeekFrame + 2',
        );
      });
      await web.runJavaScript('''
        window.filmTestCompositions.push(window.filmTestCamera.position.toArray());
      ''');
    }
    expect(
      await _has(web, '''
        (() => {
          const poses = window.filmTestCompositions;
          const radius = ([x, y, z]) => Math.hypot(x, z);
          return poses.some(pose => radius(pose) > 74) &&
            poses.some(([x, y, z]) => y < 16 && Math.hypot(x, z) > 25);
        })()
      '''),
      isTrue,
      reason:
          'A long placement includes a close planet and an exterior house composition',
    );
    await web.runJavaScript('''
      const other = window.filmTestPlan.segments.find(segment => segment.id === 'strengths');
      window.filmTestSetClock(other.start + other.duration * 0.7, false);
      window.filmTestSeekFrame = window.filmTestFrame;
      window.filmTestSetClock(window.filmTestPlacement.start +
        window.filmTestPlacement.duration * 0.39, false);
    ''');
    await _until(
      tester,
      'restored the same narrated composition after seeking',
      () {
        return _has(web, '''
        window.filmTestFrame >= window.filmTestSeekFrame + 2 &&
        window.filmTestCamera.position.distanceTo(
          window.filmTestCamera.position.clone().fromArray(window.filmTestCompositions[2])
        ) < 0.001
      ''');
      },
    );
    await web.runJavaScript('''
      document.querySelector('[data-film-reading-action="replay"]').click();
      window.filmTestSeekFrame = window.filmTestFrame;
      window.filmTestSetClock(window.filmTestPlacement.start +
        window.filmTestPlacement.duration * 0.97, false);
    ''');
    await _until(
      tester,
      'replayed the reading from a different camera angle',
      () {
        return _has(web, '''
        window.filmTestFrame >= window.filmTestSeekFrame + 2 &&
        window.filmTestCamera.position.distanceTo(
          window.filmTestCamera.position.clone().fromArray(window.filmTestCompositions.at(-1))
        ) > 0.5
      ''');
      },
    );
    await web.runJavaScript('''
      window.AstaraFilm.setNarrationClock = window.filmTestSetClock;
      window.AstaraFilm.setNarrationClock(window.filmTestPlan.totalDuration, false);
    ''');
    await _until(
      tester,
      'returns to the Western chart after the full Film',
      () {
        return _has(web, '''
        document.querySelector('[data-film-all-readings]') !== null &&
        document.querySelector('.film-reading') === null
      ''');
      },
    );
    expect(film.requests, 1);
    await web.runJavaScript('''
      document.querySelector('[data-film-all-readings]').click();
    ''');
    await _until(tester, 'listed the planet readings', () {
      return _has(web, '''
        [...document.querySelectorAll('.drawer .chip')]
          .filter(button => ['Jupiter in Cancer', 'Moon in Cancer'].includes(button.querySelector('span')?.textContent)).length === 2
      ''');
    });
    await web.runJavaScript('''
      window.filmTestFlight = [];
      window.filmTestSettled = () => {
        const frames = window.filmTestFlight.slice(-8);
        if (frames.length < 8) return false;
        const last = frames.at(-1).position;
        return frames.every(({position}) =>
          Math.hypot(...position.map((value, i) => value - last[i])) < 0.02);
      };
      const last = [...document.querySelectorAll('.drawer .chip')]
        .filter(button => ['Jupiter in Cancer', 'Moon in Cancer'].includes(button.querySelector('span')?.textContent)).at(-1);
      window.filmTestPlanetTitle = last.querySelector('span').textContent;
      last.click();
    ''');
    await _until(tester, 'settled inside the wheel for the planet', () {
      return _has(web, '''
        document.querySelector('#film-reading-title')?.textContent === window.filmTestPlanetTitle &&
        Math.hypot(window.filmTestCamera.position.x, window.filmTestCamera.position.z) < 35 &&
        window.filmTestSettled()
      ''');
    });
    await _capture(
      tester,
      'planet-before-house-transition',
      'western',
      web: web,
    );
    await web.runJavaScript('''
      window.filmTestFlight = [];
      document.querySelector('[aria-label="Next reading"]').click();
    ''');
    await _until(tester, 'settled on House 1', () {
      return _has(web, '''
        document.querySelector('#film-reading-title')?.textContent === 'House 1 in Pisces' &&
        Math.hypot(window.filmTestCamera.position.x, window.filmTestCamera.position.z) > 45 &&
        window.filmTestSettled()
      ''');
    });
    expect(
      await _has(web, '''
        (() => {
          const longitude = 105 * Math.PI / 180;
          const outward = [Math.cos(longitude), -Math.sin(longitude)];
          const local = window.filmTestFlight.findIndex(({position: [x, y, z], direction: [dx, dy, dz]}) => {
            if (dy >= -0.1 || y < 20 || y > 50) return false;
            const distance = (1.6 - y) / dy;
            const aimX = x + dx * distance, aimZ = z + dz * distance;
            return x * outward[0] + z * outward[1] > 74 &&
              aimX * outward[0] + aimZ * outward[1] > 40 &&
              Math.hypot(aimX, aimZ) < 56;
          });
          const overview = window.filmTestFlight.findIndex(({position: [x, y, z], direction: [dx, dy, dz]}, i) =>
            i > local && Math.hypot(x, z) > 90 && y > 60 &&
            (x * dx + z * dz) / Math.hypot(x, z) < -0.45);
          return local >= 0 && overview > local;
        })()
      '''),
      isTrue,
      reason:
          'The camera shows the outside of Cancer first, then zooms out before arriving at the new house',
    );
    await _capture(tester, 'after-house-transition', 'western', web: web);
    await web.runJavaScript('''
      window.filmTestFlight = null;
      document.querySelector('[data-film-reading-action="sky"]').click();
    ''');
    await _until(
      tester,
      'returned to the overview after the camera flight',
      () {
        return _has(
          web,
          "document.querySelector('[data-film-all-readings]') !== null",
        );
      },
    );
    await web.runJavaScript(
      "document.querySelector('[data-film-all-readings]').click();",
    );
    await _until(tester, 'opened the Western Lunar Mansions list', () {
      return _has(web, '''
        [...document.querySelectorAll('.drawer h3')]
          .some(heading => heading.textContent === 'Lunar Mansions')
      ''');
    });
    await web.runJavaScript('''
      const mansions = [...document.querySelectorAll('.drawer h3')]
        .find(heading => heading.textContent === 'Lunar Mansions');
      [...mansions.parentElement.querySelectorAll('.chip')]
        .find(button => button.querySelector('span')?.textContent === 'Ashlesha').click();
    ''');
    await _expectAshleshaArticle(tester, web, 'western');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<void> _expectLockedSceneControls(WebViewController web) async {
  expect(
    await _has(web, '''
      (() => {
        const controls = [...document.querySelectorAll('.film-reading button')];
        const sceneControls = controls.filter(button =>
          ['Previous reading', 'Next reading'].includes(button.getAttribute('aria-label')) ||
          ['sky', 'replay'].includes(button.dataset.filmReadingAction));
        return sceneControls.length === 4 &&
          sceneControls.every(button => button.disabled) &&
          document.querySelector('.film-reading [aria-label="Pause film"]:enabled') !== null;
      })()
    '''),
    isTrue,
    reason: 'Scene controls are locked during playback and Pause is available',
  );
  expect(
    await _has(web, '''
      (() => {
        const stage = document.querySelector('.stage');
        const capture = stage.setPointerCapture;
        let captured = false;
        stage.setPointerCapture = () => { captured = true; };
        try {
          const touch = { bubbles: true, pointerType: 'touch', pointerId: 1 };
          stage.dispatchEvent(new PointerEvent('pointerdown', touch));
          stage.dispatchEvent(new PointerEvent('pointerup', touch));
        } finally {
          stage.setPointerCapture = capture;
        }
        const wheel = new WheelEvent('wheel', { bubbles: true, cancelable: true, deltaY: 50 });
        stage.dispatchEvent(wheel);
        return !captured && !wheel.defaultPrevented;
      })()
    '''),
    isTrue,
    reason: 'Chart gestures are inactive during playback',
  );
}

Future<void> _expectAshleshaArticle(
  WidgetTester tester,
  WebViewController web,
  String mode,
) async {
  await _until(tester, 'opened Ashlesha in $mode', () {
    return _has(
      web,
      "document.querySelector('#film-reading-title')?.textContent === 'Ashlesha'",
    );
  });
  expect(
    await _has(
      web,
      "document.querySelector('#film-reading-copy').textContent.trim() === ${jsonEncode(_ashleshaArticle)}",
    ),
    isTrue,
    reason: 'Ashlesha includes the same tagline, symbol and power in $mode',
  );
  await web.runJavaScript('''
      document.querySelector('[data-film-caption-expand][aria-expanded="false"]')?.click();
  ''');
  expect(
    await _has(web, r'''
      !/[\u0900-\u097f]/.test(document.querySelector('#film-reading-content').textContent)
    '''),
    isTrue,
    reason: 'The expanded mansion article has no Sanskrit subtitle in $mode',
  );
  if (Platform.isIOS && const bool.fromEnvironment('FILM_CAPTURE_EVIDENCE')) {
    await _capture(tester, 'after-ashlesha-content', mode, web: web);
  }
}

Future<void> _capture(
  WidgetTester tester,
  String state,
  String mode, {
  WebViewController? web,
}) async {
  if (!Platform.isIOS || !const bool.fromEnvironment('FILM_CAPTURE_EVIDENCE')) {
    return;
  }
  if (web != null) {
    // Let WebKit present the updated controls before UIKit captures the view.
    await web.runJavaScript('''
      window.filmTestFramePresented = false;
      requestAnimationFrame(() => requestAnimationFrame(() => {
        window.filmTestFramePresented = true;
      }));
    ''');
    await _until(tester, 'presented the paused controls', () {
      return _has(web, 'window.filmTestFramePresented');
    });
  }
  await tester.pump();
  final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
    RegExp('[:.]'),
    '-',
  );
  await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
    'film--$state--iphone-18-pro-max--en--$mode--$stamp',
  );
}

Iterable<String> _filmAudioFiles(Directory cache) sync* {
  for (final directory in cache.listSync().whereType<Directory>()) {
    if (!directory.path
        .split(Platform.pathSeparator)
        .last
        .startsWith('astara_film_')) {
      continue;
    }
    final audio = File('${directory.path}/film_narration.wav');
    if (audio.existsSync()) yield audio.path;
  }
}

List<File> _voicePreviewFiles(Directory cache) =>
    cache
        .listSync()
        .whereType<File>()
        .where(
          (file) =>
              file.uri.pathSegments.last.startsWith('astara_voice_preview_') &&
              file.lengthSync() > 44,
        )
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

Future<void> _captureFilmVoice(
  String locale,
  String state, {
  String mode = 'vedic',
}) async {
  if (!const bool.fromEnvironment('FILM_CAPTURE_UI')) return;
  final stamp = DateTime.now()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll(RegExp('[-:]'), '')
      .replaceFirst('T', '-');
  final name = 'film-voice--$state--iphone-18-pro-max--$locale--$mode--$stamp';
  final bytes = await IntegrationTestWidgetsFlutterBinding.instance
      .takeScreenshot(name);
  final directory = await getTemporaryDirectory();
  await File('${directory.path}/$name.png').writeAsBytes(bytes, flush: true);
  const fixtureOrigin = String.fromEnvironment('FILM_VOICE_FIXTURE_ORIGIN');
  if (fixtureOrigin.isNotEmpty) {
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('$fixtureOrigin/captures/$name.png'),
      );
      request.headers.contentType = ContentType('image', 'png');
      request.contentLength = bytes.length;
      request.add(bytes);
      final response = await request.close();
      expect(response.statusCode, HttpStatus.created);
      await response.drain<void>();
    } finally {
      client.close(force: true);
    }
  }
}

Future<bool> _has(WebViewController web, String script) async =>
    (await web.runJavaScriptReturningResult(script)).toString() == 'true';

const _auditFilmFrames = bool.fromEnvironment('FILM_AUDIT_FRAMES');

Future<void> _startFilmFrameAudit(WebViewController web) async {
  if (!_auditFilmFrames) return;
  await web.runJavaScript('''
    (() => {
      let previous = 0, openingAt = 0;
      const frames = {}, media = {};
      const cuts = [0.6, 1.2, 3.8333, 4.3333, 8.7083, 9.2083, 12.5, 14.5,
        19.4167, 22.6667, 23.9583, 24.2917, Infinity];
      const opening = ['sky-drift', 'sky-sweep', 'rewind', 'earth-fade',
        'earth-video', 'earth-flash', 'ground', 'sky-tilt', 'title', 'chapters',
        'meteor-sweep', 'meteor-hold', 'meteor-zoom'];
      function sample(now) {
        const state = window.filmTestPlayback;
        if (state?.view === 'opening' && !openingAt) openingAt = now;
        if (state?.playing && openingAt && previous) {
          const phase = state.view === 'opening'
            ? 'opening/' + opening[cuts.findIndex(cut => now - openingAt < cut * 1000)]
            : state.reading?.id ?? state.view;
          (frames[phase] ??= []).push(now - previous);
          const video = phase.startsWith('opening/earth') ? document.querySelector('video[src]') : null;
          if (video && !video.paused) {
            const quality = video.getVideoPlaybackQuality();
            media.earth = [quality.totalVideoFrames, quality.droppedVideoFrames];
          }
        }
        previous = now;
        request = requestAnimationFrame(sample);
      }
      let request = requestAnimationFrame(sample);
      window.stopFilmAudit = () => {
        cancelAnimationFrame(request);
        const results = {};
        for (const [phase, intervals] of Object.entries(frames)) {
          intervals.sort((a,b) => a-b);
          results[phase] = {
            samples: intervals.length,
            p95: intervals[Math.ceil(intervals.length * 0.95) - 1],
            max: intervals.at(-1),
            over33ms: intervals.filter(interval => interval >= 33).length,
            over45ms: intervals.filter(interval => interval >= 45).length
          };
        }
        return JSON.stringify({frames: results, media});
      };
    })();
  ''');
}

Future<void> _saveFilmFrameAudit(WebViewController web) async {
  if (!_auditFilmFrames) return;
  final raw = (await web.runJavaScriptReturningResult(
    'window.stopFilmAudit()',
  )).toString();
  final decoded = jsonDecode(raw);
  final audit = (decoded is String ? jsonDecode(decoded) : decoded) as Map;
  final frames = audit['frames'] as Map;
  expect(
    frames.keys,
    containsAll(['opening/earth-video', 'identity', 'personality', 'closing']),
  );
  // The device runner can uninstall the test app after completion.
  debugPrint('Film frame audit: ${jsonEncode(audit)}');
}

Future<void> _until(
  WidgetTester tester,
  String expected,
  Future<bool> Function() condition,
) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < const Duration(seconds: 50)) {
    if (await condition()) return;
    await tester.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('Timed out before the Film WebView $expected');
}

Future<void> _captureNativeFilm(
  String state, {
  String locale = 'en',
  String mode = 'western',
}) async {
  if (!const bool.fromEnvironment('CAPTURE_FILM_HOME') || !Platform.isIOS) {
    return;
  }
  final target = await getApplicationDocumentsDirectory();
  final timestamp = DateTime.now()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll(':', '')
      .replaceAll('-', '')
      .replaceFirst('T', '-');
  final name = 'film-home--$state--iphone-17e--$locale--$mode--$timestamp';
  final bytes = await IntegrationTestWidgetsFlutterBinding.instance
      .takeScreenshot(name);
  final file = File('${target.path}/$name.png');
  await file.writeAsBytes(bytes, flush: true);
  debugPrint('Film evidence: ${file.path}');
}

final class _FilmCacheKeyStore implements SecureStore {
  final keys = <String, String>{};

  @override
  Future<String?> read(String key) async => keys[key];

  @override
  Future<void> write(String key, String value) async {
    keys[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    keys.remove(key);
  }
}

final class _FilmRepository implements IFilmRepository {
  _FilmRepository([FilmManifest? manifest]) : manifest = manifest ?? _manifest;

  final FilmManifest manifest;
  final deliver = Completer<void>();
  int requests = 0;
  bool failFirstRequest = false;
  AppFailure? firstFailure;
  bool retried = false;
  String? locale;
  AstrologyMode? mode;

  @override
  Stream<FilmManifest> watch({
    required AstrologyMode mode,
    required String locale,
    bool retry = false,
  }) {
    this.locale = locale;
    this.mode = mode;
    requests++;
    retried = retry;
    if (requests == 1 && firstFailure != null) {
      return Stream.error(firstFailure!);
    }
    if (failFirstRequest && requests == 1) {
      return Stream.error(const AppFailure(AppFailureReason.aiUnavailable));
    }
    return Stream.fromFuture(deliver.future.then((_) => manifest));
  }
}

final class _InstalledEnglishVoicePack extends FilmVoicePackStore {
  _InstalledEnglishVoicePack() : super(locale: 'en');

  @override
  Future<bool> isInstalled() async => true;
}

final class _PendingVietnameseVoicePack extends FilmVoicePackStore {
  _PendingVietnameseVoicePack() : super(locale: 'vi');

  final download = Completer<void>();
  int downloadRequests = 0;

  @override
  Future<bool> isInstalled() async => download.isCompleted;

  @override
  Future<void> install({
    required CancelToken cancelToken,
    required void Function(int) onProgress,
  }) async {
    downloadRequests++;
    await download.future;
  }
}

final class _SkyRepository implements IFilmSkyRepository {
  final requests = <(int, bool)>[];
  int? ingressAt;
  int? stationAt;
  int? eclipseAt;
  int? conjunctionAt;
  bool offline = false;

  @override
  Stream<List<FilmSkySample>> read({
    required int atUtcMs,
    required bool includeTimeline,
  }) async* {
    requests.add((atUtcMs, includeTimeline));
    if (offline) throw StateError('offline');
    final times = includeTimeline
        ? List.generate(113, (index) => atUtcMs + (index - 56) * 21600000)
        : [atUtcMs];
    yield [for (final utcMs in times) sample(utcMs)];
  }

  FilmSkySample sample(int utcMs) => FilmSkySample(
    utcMs: utcMs,
    bodies: [
      for (final (index, planet) in AstrologyPlanet.values.indexed)
        if (planet != AstrologyPlanet.unknown)
          FilmSkyBody(
            planet: planet,
            longitudeDeg: _longitude(planet, index, utcMs),
            latitudeDeg: -1.2,
            distanceAu: planet == AstrologyPlanet.moon ? 0.0026 : 1,
            longitudeSpeedDegPerDay:
                planet == AstrologyPlanet.mercury &&
                    stationAt != null &&
                    (utcMs - stationAt!).abs() < 43200000
                ? -(utcMs - stationAt!) / 86400000
                : planet == AstrologyPlanet.mars &&
                      ingressAt != null &&
                      (utcMs - ingressAt!).abs() < 43200000
                ? -1.2
                : 12,
          ),
    ],
  );

  double _longitude(AstrologyPlanet planet, int index, int time) {
    if (planet == AstrologyPlanet.mars &&
        ingressAt != null &&
        (time - ingressAt!).abs() < 43200000) {
      return (360 - (time - ingressAt!) / 72000000 - 0.00001) % 360;
    }
    if (planet == AstrologyPlanet.mercury &&
        stationAt != null &&
        (time - stationAt!).abs() < 43200000) {
      final days = (time - stationAt!) / 86400000;
      return 233 - days * days / 2;
    }
    if (time == eclipseAt && planet == AstrologyPlanet.sun) return 302.24;
    if (time == eclipseAt && planet == AstrologyPlanet.moon) return 302.23;
    if (time == conjunctionAt && planet == AstrologyPlanet.rahu) return 352.5;
    if (time == conjunctionAt && planet == AstrologyPlanet.ketu) return 172.2;
    if (time == conjunctionAt &&
        (planet == AstrologyPlanet.sun ||
            planet == AstrologyPlanet.moon ||
            planet == AstrologyPlanet.mercury)) {
      return 233;
    }
    if (planet == AstrologyPlanet.rahu || planet == AstrologyPlanet.mars) {
      final offset = (time - requests.first.$1) / 7200000;
      return ((planet == AstrologyPlanet.rahu ? 15 : 135) + offset) % 360;
    }
    return (index * 29.0 + 15 + (time - requests.first.$1) / 7200000) % 360;
  }
}

final class _UpcomingRepository implements IFilmUpcomingRepository {
  _UpcomingRepository(this.sky);
  final _SkyRepository sky;
  final requests = <int>[];

  @override
  Stream<FilmUpcoming> read({
    required int atUtcMs,
    required String language,
  }) async* {
    requests.add(atUtcMs);
    final sample = sky.sample(atUtcMs);
    final entry = DateTime.fromMillisecondsSinceEpoch(
      atUtcMs + 3600000,
      isUtc: true,
    );
    final exact = entry.add(const Duration(hours: 2));
    // These transitions sit beyond the previously loaded Sky window. Their
    // nearby samples must describe the same event as the exact sample.
    final ingress = exact.add(const Duration(days: 16));
    final station = exact.add(const Duration(days: 18));
    final eclipse = exact.add(const Duration(days: 20));
    sky.ingressAt = ingress.millisecondsSinceEpoch;
    sky.stationAt = station.millisecondsSinceEpoch;
    sky.eclipseAt = eclipse.millisecondsSinceEpoch;
    final anchor = DateTime.fromMillisecondsSinceEpoch(atUtcMs, isUtc: true);
    yield FilmUpcoming(
      sky: sample,
      cards: [
        // The ongoing event started before the recently completed event.
        for (final (id, title, at, timing) in [
          (
            'recent',
            'Sao Kim đổi cung',
            anchor.subtract(const Duration(hours: 12)),
            UpcomingTransitTiming.justHappened,
          ),
          (
            'legacy',
            'Sao Mộc đổi cung',
            anchor.subtract(const Duration(days: 2)),
            null,
          ),
          (
            'ongoing',
            'Giai đoạn Sao Thổ nghịch hành',
            anchor.subtract(const Duration(days: 1)),
            UpcomingTransitTiming.ongoing,
          ),
        ])
          FilmUpcomingCard(
            id: id,
            masterTitle: title,
            sortAtUtc: at,
            timing: timing,
            entryAtUtc: id == 'ongoing' ? at : null,
            exitAtUtc: id == 'ongoing'
                ? anchor.add(const Duration(days: 2))
                : null,
            topics: [
              TransitEventTopic(
                topicId: 'overview',
                label: 'Tổng quan',
                title: title,
                narrative: title,
                chatQuestion: '',
              ),
            ],
          ),
        FilmUpcomingCard(
          id: 'rahu-mars',
          masterTitle: 'Rahu chiếu góc thứ 9 đến Sao Hỏa',
          sortAtUtc: exact,
          entryAtUtc: anchor.add(const Duration(hours: 2)),
          exactAtUtc: anchor.add(const Duration(hours: 4)),
          exitAtUtc: anchor.add(const Duration(days: 3)),
          timing: UpcomingTransitTiming.future,
          eventType: FilmUpcomingEventType.aspect,
          house: 5,
          topics: const [
            TransitEventTopic(
              topicId: 'work',
              label: 'Công việc',
              title: 'Nhịp độ trong công việc',
              narrative:
                  '> Một nhịp chậm có thể giúp bạn sắp xếp lại ưu tiên.\n\n**Chọn một việc** để hoàn thành hôm nay.',
              chatQuestion: '',
            ),
            TransitEventTopic(
              topicId: 'relationships',
              label: 'Các mối quan hệ và trao đổi trong cuộc sống',
              title: 'Chừa chỗ cho nhau',
              narrative:
                  '> Cùng lắng nghe trước khi trả lời.\n\n'
                  '**Mỗi khoảng dừng** cho bạn thêm thời gian để nghĩ về điều cần nói. '
                  'Nếu cuộc trò chuyện đang căng thẳng, hãy nhắc lại điều bạn vừa nghe '
                  'để hai người có thể kiểm tra xem mình đã hiểu nhau chưa.\n\n'
                  'Bạn có thể hẹn một thời điểm yên tĩnh hơn để nói tiếp. '
                  'Khi quay lại, chọn một việc cụ thể mà cả hai muốn giải quyết cùng nhau.',
              chatQuestion: '',
            ),
          ],
          scene: FilmUpcomingScene(
            bodyIds: const [AstrologyPlanet.rahu, AstrologyPlanet.mars],
            entryAtUtc: entry,
            exactAtUtc: exact,
            aspect: const FilmUpcomingAspect(
              actorBodyId: AstrologyPlanet.rahu,
              targetBodyId: AstrologyPlanet.mars,
              aspectHouse: 9,
              aspectType: '9th House (Reverse)',
              targetAngleDeg: -240,
            ),
          ),
        ),
        _cameraCard(
          'ingress',
          'Sao Hỏa trở lại Song Ngư',
          FilmUpcomingEventType.ingress,
          FilmUpcomingScene(
            bodyIds: const [AstrologyPlanet.mars],
            eventAtUtc: ingress,
            fromSign: ZodiacSign.aries,
            toSign: ZodiacSign.pisces,
          ),
          'Sao Hỏa lùi dần qua ranh giới giữa Bạch Dương và Song Ngư. Khi qua vạch không độ, hành tinh đi tiếp về phía cung Song Ngư.',
        ),
        _cameraCard(
          'mercury-station',
          'Sao Thủy bắt đầu nghịch hành',
          FilmUpcomingEventType.stationRetrograde,
          FilmUpcomingScene(
            bodyIds: const [AstrologyPlanet.mercury],
            eventAtUtc: station,
          ),
          'Sao Thủy chậm dần trong cung Bọ Cạp. Ở điểm dừng, vận tốc đổi dấu và hành tinh quay về phía các vạch độ đã đi qua.',
        ),
        _cameraCard(
          'annular-eclipse',
          'Nhật thực hình khuyên',
          FilmUpcomingEventType.solarEclipse,
          FilmUpcomingScene(
            bodyIds: const [AstrologyPlanet.sun, AstrologyPlanet.moon],
            eventAtUtc: eclipse,
            eclipseSubtype: FilmEclipseSubtype.annular,
          ),
          'Khi nhật thực đạt cực đại, Mặt Trăng nằm trước Mặt Trời. Một viền sáng vẫn hiện quanh đĩa tối, tạo thành dáng hình khuyên.',
        ),
      ],
    );
  }

  FilmUpcomingCard _cameraCard(
    String id,
    String title,
    FilmUpcomingEventType type,
    FilmUpcomingScene scene,
    String event,
  ) => FilmUpcomingCard(
    id: id,
    masterTitle: title,
    sortAtUtc: scene.eventAtUtc!,
    timing: UpcomingTransitTiming.future,
    eventType: type,
    house: 1,
    topics: [
      TransitEventTopic(
        topicId: 'overview',
        label: 'Tổng quan',
        title: title,
        narrative:
            'Quan sát thiên thể trên vòng hoàng đạo từ lá số của bạn. '
            'Các vạch độ giúp bạn định vị trước khi góc máy đổi.\n\n$event',
        chatQuestion: '',
      ),
    ],
    scene: scene,
  );
}

Future<void> _captureUpcoming(
  WidgetTester tester,
  String state, {
  String viewport = 'iphone-18-pro-max',
}) async {
  if (!Platform.isIOS || !const bool.fromEnvironment('FILM_CAPTURE_UPCOMING')) {
    return;
  }
  await tester.pump(const Duration(milliseconds: 250));
  final date = DateTime.now().toIso8601String();
  final stamp =
      '${date.substring(0, 10).replaceAll('-', '')}-'
      '${date.substring(11, 19).replaceAll(':', '')}';
  await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
    'film-upcoming--$state--$viewport--vi--vedic--$stamp',
  );
}

Future<void> _captureSky(
  WidgetTester tester,
  WebViewController web,
  String state,
) async {
  if (!Platform.isIOS || !const bool.fromEnvironment('FILM_CAPTURE_SKY')) {
    return;
  }
  // Let the scene render and the platform view present before capturing it.
  await web.runJavaScript('''
    window.filmSkyEvidenceReady = false;
    requestAnimationFrame(() => requestAnimationFrame(() => {
      window.filmSkyEvidenceReady = true;
    }));
  ''');
  await _until(tester, 'presented Film sky evidence for $state', () {
    return _has(web, 'window.filmSkyEvidenceReady');
  });
  final date = DateTime.now().toIso8601String();
  final stamp =
      '${date.substring(0, 10).replaceAll('-', '')}-'
      '${date.substring(11, 19).replaceAll(':', '')}';
  await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
    'film-sky--$state--iphone-18-pro-max--vi--vedic--$stamp',
  );
}

Future<void> _measureSkyPlayback(
  WidgetTester tester,
  WebViewController web,
) async {
  await web.runJavaScript('''
    (() => {
      const intervals = [];
      let previous = performance.now();
      const start = previous;
      window.filmSkyPlaybackMetrics = null;
      const sample = now => {
        intervals.push(now - previous);
        previous = now;
        if (now - start < 2000) {
          requestAnimationFrame(sample);
          return;
        }
        intervals.sort((a, b) => a - b);
        const p95 = intervals[Math.ceil(intervals.length * 0.95) - 1];
        window.filmSkyPlaybackMetrics =
          (intervals.length * 1000 / (now - start)).toFixed(1) +
          ' frames/s, frame interval p95 ' + p95.toFixed(1) + ' ms';
      };
      requestAnimationFrame(sample);
    })()
  ''');
  await _until(tester, 'measured sky playback frame callbacks', () {
    return _has(web, 'Boolean(window.filmSkyPlaybackMetrics)');
  });
  final metrics = await web.runJavaScriptReturningResult(
    'window.filmSkyPlaybackMetrics',
  );
  debugPrint(
    'Film sky WebView animation frames ${Platform.operatingSystem} $metrics',
  );
}

const _chart = VedicPartnerChartResult(
  ascendant: VedicPartnerChartAscendant(
    sign: ZodiacSign.pisces,
    degree: '14°00′',
    nakshatra: 'Uttara Bhadrapada',
    pada: 4,
  ),
  houses: [
    VedicPartnerChartHouse(
      house: 1,
      sign: ZodiacSign.pisces,
      houseLord: AstrologyPlanet.jupiter,
    ),
    VedicPartnerChartHouse(
      house: 5,
      sign: ZodiacSign.cancer,
      planets: [
        VedicPartnerChartPlanet(
          planet: AstrologyPlanet.jupiter,
          sign: ZodiacSign.cancer,
          degree: '8°00′',
          nakshatra: 'Pushya',
          pada: 2,
        ),
        VedicPartnerChartPlanet(
          planet: AstrologyPlanet.moon,
          sign: ZodiacSign.cancer,
          degree: '25°00′',
          nakshatra: 'Ashlesha',
          pada: 3,
        ),
      ],
    ),
  ],
);

final _manifest = FilmManifest(
  filmId: 'verified-film',
  locale: 'en',
  chartRevision: '2026-12-02T05:00:00.000Z',
  dashaAsOf: '2026-12-02',
  registryVersion: '1.0',
  policyVersion: '1.0',
  knowledgeVersion: 'core-vedic-d1-v1',
  readings: [
    _reading(
      'sky',
      'intro',
      'intro',
      'SKY',
      const {},
      'The sky is yours to read.',
    ),
    _reading('asc', 'intro', 'intro', 'ASC', const {
      'house': 1,
      'sign': 'pisces',
      'nakshatra': 'Uttara Bhadrapada',
      'pada': 4,
    }, 'Follow the **clear thread** through this sky.'),
    _reading('lord', 'intro', 'intro', 'HOUSE_LORD', const {
      'ruledHouse': 1,
      'ruledSign': 'pisces',
      'lordPlanet': 'jupiter',
      'occupiedHouse': 5,
      'occupiedSign': 'cancer',
    }, 'Jupiter rules house one.'),
    _reading('moon', 'intro', 'intro', 'PLANET_NAKSHATRA', const {
      'planet': 'moon',
      'nakshatra': 'Ashlesha',
      'pada': 3,
    }),
    for (final slot in ['identity', 'personality', 'strengths', 'weaknesses'])
      _reading(slot, 'overview', slot, 'PLANET_HOUSE_SIGN', _jupiter),
    _reading(
      'theme',
      'current_dasha',
      'dasha_theme',
      'PLANET_HOUSE_SIGN',
      _jupiter,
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
    _reading(
      'outro',
      'outro',
      'outro',
      'SKY',
      const {},
      'What will you look at next?',
    ),
  ],
);
const _jupiter = {'planet': 'jupiter', 'house': 5, 'sign': 'cancer'};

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
        ),
      ],
    ),
  ],
);

const _westernPersonality =
    'Jupiter in Cancer colors how you make room for the people close to you. '
    'You may feel most confident when you can turn what you have learned into '
    'something generous and tangible. In the fifth house, that can be as simple '
    'as sharing a story, giving a friend room to try their own idea, or returning '
    'to a creative project you had put aside. Notice when your instinct to help '
    'makes a conversation easier. Give the other person a moment to tell you '
    'what kind of help would actually be useful. The same warmth that makes '
    'you a good host can give your own ideas space to develop at their pace.';

final _westernManifest = FilmManifest(
  filmId: 'western-film',
  locale: 'en',
  mode: AstrologyMode.western,
  chartRevision: _manifest.chartRevision,
  dashaAsOf: _manifest.dashaAsOf,
  registryVersion: _manifest.registryVersion,
  policyVersion: _manifest.policyVersion,
  knowledgeVersion: _manifest.knowledgeVersion,
  readings: [
    _manifest.readings[0],
    _reading('asc', 'intro', 'intro', 'ASC', const {
      'house': 1,
      'sign': 'pisces',
    }, 'Pisces was rising when you were born.'),
    _manifest.readings[2],
    _reading('moon', 'intro', 'intro', 'PLANET_HOUSE_SIGN', const {
      'planet': 'moon',
      'house': 5,
      'sign': 'cancer',
    }, 'Your Moon sits in Cancer.'),
    for (final entry in const {
      'identity': 'The overview starts here.',
      'personality': _westernPersonality,
      'strengths': 'Strengths have their own scene.',
      'weaknesses': 'The overview finishes here.',
    }.entries)
      _reading(
        entry.key,
        'overview',
        entry.key,
        'PLANET_HOUSE_SIGN',
        _jupiter,
        entry.value,
      ),
    ..._manifest.readings.where(
      (reading) => !['intro', 'overview'].contains(reading.section),
    ),
  ],
);

final _westernSunChart = WesternPartnerChartResult(
  ascendant: _westernChart.ascendant,
  houses: [
    ..._westernChart.houses!,
    const WesternPartnerChartHouse(
      house: 6,
      sign: ZodiacSign.leo,
      planets: [
        WesternPartnerChartPlanet(
          planet: AstrologyPlanet.sun,
          sign: ZodiacSign.leo,
          degree: '14°00′',
        ),
      ],
    ),
  ],
);

final _westernSunManifest = FilmManifest(
  filmId: 'western-sun-film',
  locale: 'vi',
  mode: _westernManifest.mode,
  chartRevision: _westernManifest.chartRevision,
  dashaAsOf: _westernManifest.dashaAsOf,
  registryVersion: _westernManifest.registryVersion,
  policyVersion: _westernManifest.policyVersion,
  knowledgeVersion: _westernManifest.knowledgeVersion,
  readings: [
    for (final reading in _westernManifest.readings)
      _reading(
        reading.readingId,
        reading.section,
        reading.slot,
        reading.sceneType,
        switch (reading.readingId) {
          'identity' => const {'planet': 'sun', 'sign': 'leo', 'house': 6},
          'personality' => const {
            'planet': 'moon',
            'sign': 'cancer',
            'house': 5,
          },
          _ => reading.toJson()['sceneParams']! as Map<String, Object?>,
        },
        switch (reading.readingId) {
          'identity' => 'Mặt Trời của bạn nằm ở cung Sư Tử.',
          'personality' => 'Mặt Trăng của bạn nằm ở cung Cự Giải.',
          _ => 'Hãy quan sát bầu trời của bạn.',
        },
      ),
  ],
);

FilmManifestReading _reading(
  String id,
  String section,
  String slot,
  String type,
  Map<String, Object?> params, [
  String markdown = 'Find a new perspective in this sky.',
]) => FilmManifestReading(
  readingId: id,
  section: section,
  slot: slot,
  configurationId: 'cfg-$id',
  sceneType: type,
  sceneParams: params,
  markdown: markdown,
  evidenceIds: const [],
);
