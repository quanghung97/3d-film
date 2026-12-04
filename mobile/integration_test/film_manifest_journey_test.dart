import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_chart_identity.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:audio_session/audio_session.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../test/support/fake_lifemap_chart_repository.dart';
import '../test/support/test_auth_bloc.dart';

const _testVoiceLocale = String.fromEnvironment('FILM_VOICE_DEVICE_LOCALE');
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
    'paradee',
    24000,
    'Your rising sign is Pisces. Look up on October 15 and find Jupiter.',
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
      addTearDown(auth.close);
      addTearDown(chart.close);
      final active = ValueNotifier(true);
      addTearDown(active.dispose);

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
                valueListenable: active,
                builder: (_, isActive, _) => FilmScreen(
                  chartIdentity: filmChartIdentity(user),
                  isActive: isActive,
                  skyRepository: sky,
                ),
              ),
            ),
          ),
        ),
      );
      await _until(tester, 'mounted the Film sky journey', () async {
        return find.byKey(FilmKey.webView).evaluate().isNotEmpty;
      });
      final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
      final web = WebViewController.fromPlatform(
        view.platform.params.controller,
      );
      const toggle = '.film-sky-toggle';
      const slider = '[data-sky-control="timeline"]';
      const play = '[data-sky-control="play"]';
      const planet = '[data-sky-control="planet"]';
      Future<void> click(String selector) => web.runJavaScript(
        'document.querySelector(${jsonEncode(selector)}).click()',
      );
      Future<bool> has(String script) => _has(web, script);
      const moonInFocus = '''
      (() => {
        const label = document.querySelector('[data-sky-body="Moon"]');
        if (!label) return false;
        const layer = label.closest('.layer');
        const projected = new DOMMatrixReadOnly(label.style.transform);
        const x = (projected.m41 - 16) / layer.offsetWidth;
        const y = (projected.m42 + 26) / layer.offsetHeight;
        return Math.abs(x - 0.5) < 0.025 && Math.abs(y - 0.29) < 0.025;
      })()
    ''';

      await _until(
        tester,
        'showed Bầu trời beside Giọng đọc',
        () async =>
            find.byKey(FilmKey.loading).evaluate().isEmpty &&
            await has('''
      document.querySelector('.film-voice-toggle')?.nextElementSibling ===
        document.querySelector('$toggle') &&
      document.querySelector('$toggle')?.textContent === 'Bầu trời' &&
      document.querySelector('.plabel') !== null
    '''),
      );
      await _captureSky(tester, web, 'before-natal');
      expect(sky.requests, isEmpty);
      await click(toggle);
      await _until(
        tester,
        'loaded the sky timeline',
        () => has('''
      document.querySelector('$toggle')?.getAttribute('aria-pressed') === 'true' &&
      document.querySelector('$slider')?.disabled === false &&
      document.querySelector('[data-sky-body="Moon"]') !== null
    '''),
      );
      expect(sky.requests.single.$2, isTrue);
      await _captureSky(tester, web, 'after-overview');
      await web.runJavaScript('''
      (() => {
        const label = document.querySelector('[data-sky-body="Moon"]');
        const layer = label.closest('.layer');
        const stage = layer.closest('.stage');
        const frame = layer.getBoundingClientRect();
        const scale = frame.width / layer.offsetWidth;
        const labelTranslation = new DOMMatrixReadOnly(label.style.transform);
        // Undo the text offsets to use the body's projected center.
        const tap = {
          pointerType: 'touch', pointerId: 42,
          clientX: frame.left + (labelTranslation.m41 - 16) * scale,
          clientY: frame.top + (labelTranslation.m42 + 26) * scale,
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
          "document.querySelector('$planet').value === 'Moon' && $moonInFocus",
        ),
      );
      expect(sky.requests, hasLength(1));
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
          return sky.requests.length == 2 &&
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
      expect(sky.requests, hasLength(2));
      if (const bool.fromEnvironment('FILM_CAPTURE_SKY')) {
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
      expect(sky.requests, hasLength(3));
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
      expect(sky.requests, hasLength(3));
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
      expect(sky.requests, hasLength(3));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _until(tester, 'resumed the Film controls', () {
        return has("document.querySelector('$toggle').disabled === false");
      });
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
      expect(sky.requests, hasLength(3));
      await click(toggle);
      await _until(
        tester,
        'restored the original natal scene',
        () => has('''
      document.querySelector('$slider') === null &&
      document.querySelector('$toggle')?.textContent === 'Bầu trời'
    '''),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final (locale, buttonLabel, engine, sampleRate, sample) in _voiceCases) {
    testWidgets(
      'downloads and plays the $locale voice in Film',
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
        bridge.setNarrationPlan = plan => { window.filmVoiceTestPlan = plan; install(plan); };
        bridge.setNarrationError = (...args) => { window.filmVoiceTestFailed = true; fail(...args); };
      })()
    ''');
        film.deliver.complete();
        await _until(tester, 'prepared $locale Film before the download', () {
          return _has(
            web,
            '!!window.filmVoiceTestPlan || window.filmVoiceTestFailed === true',
          );
        });
        expect(
          await _has(web, '!!window.filmVoiceTestPlan?.voiceEngine'),
          isFalse,
        );
        await web.runJavaScript('$voiceButton.click()');
        final download = find.byKey(FilmKey.voiceDownload);
        await _until(
          tester,
          'offered the voice pack',
          () async => download.evaluate().isNotEmpty,
        );
        await _captureFilmVoice(locale, 'before-download');
        await tester.tap(download);
        final preview = find.byKey(FilmKey.voicePreview);
        await _until(
          tester,
          'installed the voice pack',
          () async => preview.evaluate().isNotEmpty,
        );
        expect(await pack.isInstalled(), isTrue);
        downloads.close(force: true);
        await _captureFilmVoice(locale, 'after-installed');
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
            'window.filmVoiceTestPlan?.voiceEngine === ${jsonEncode(engine)}',
          );
        });
        expect(film.locale, locale);
        if (locale != 'vi') {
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
          await web.runJavaScript('''
      Array.from(document.querySelectorAll('button')).find((b) =>
        b.getAttribute("aria-label") === 'Phát phim')?.click();
    ''');
          await _until(tester, 'played the ONNX reading', () {
            return _has(
              web,
              "!!document.querySelector('.film-caption-copy .film-caption-phrase-current')",
            );
          });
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
    'plays the opening continuously before starting prepared narration',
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
          bridge.setNarrationClock = (seconds, playing, rate) => {
            window.filmTestNativeClock = { seconds, playing };
            clock(seconds, playing, rate);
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
            }, true);
          }
          bridge.setNarrationPlan = (plan) => {
            if (plan.filmId === '${_manifest.filmId}') {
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
        // Simulate a previous player leaving the shared session on ambient.
        await (await AudioSession.instance).configure(
          const AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.ambient,
          ),
        );
      }
      await web.runJavaScript(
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
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await _until(tester, 'suspended the video while Film was inactive', () {
          return _has(
            web,
            r'''document.querySelector('video[src$="earth-dive.mp4"]') === null''',
          );
        });
        await web.runJavaScript('window.filmTestEarthEvents = []');
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await _until(tester, 'resumed the Earth dive automatically', () {
          return _has(web, r'''
            (() => {
              const video = document.querySelector('video[src$="earth-dive.mp4"]');
              return video !== null && !video.paused && video.currentTime > 0.75 &&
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
            if (caption?.innerText !== $first ||
                ($voiceReady && (!caption.querySelector('.film-caption-phrase-current') ||
                  window.filmTestNativeClock?.playing !== true ||
                  window.filmTestNativeClock.seconds <= window.filmTestPlan.openingDuration + 0.15))) return false;
            return document.querySelector('[aria-label="Pause film"]') !== null;
          })()
        ''');
      });
      expect(
        await _has(web, '''
          document.querySelector('.film-reading [aria-label="Next reading"]:enabled') !== null
        '''),
        isTrue,
        reason: 'Full Film keeps its scene navigation during playback',
      );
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
        return _has(
          web,
          'document.querySelector(\'[aria-label="$playLabel"]\') !== null',
        );
      });
      expect(
        await _has(web, r'''
          performance.getEntriesByType('resource')
            .filter(entry => /^\/models\/\d{2}_[a-z_]+\.glb$/.test(new URL(entry.name).pathname))
            .length === window.filmTestRelicRequests
        '''),
        isTrue,
        reason: 'The first reading retains the preloaded Nakshatra ring',
      );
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
          Array.from(document.querySelectorAll('.film-reading button'))
            .find(button => button.textContent.includes('REPLAY')).click();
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
          document.querySelector('.film-reading button').click();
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

  testWidgets('Western Film waits for AI and plays only the overview chapter', (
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
              repository: film,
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
    await _until(tester, 'showed the Western chart and waited for AI', () {
      return _has(web, '''
        Array.from(document.querySelectorAll('button:disabled'))
          .some(button => button.textContent === 'Preparing film…') &&
        document.querySelector('[aria-label="Play film"], .film-opening-controls, .film-editorial-reading') === null
      ''');
    });
    expect(film.mode, AstrologyMode.western);
    await _capture(tester, 'pending', 'western');
    await web.runJavaScript('''
      Array.from(document.querySelectorAll('button'))
        .find(button => button.textContent.includes('ALL READINGS')).click();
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
      window.filmTestOverviewCommands = [];
      window.AstaraFilmChannel.postMessage = message => {
        if (message.startsWith('{')) {
          const cue = JSON.parse(message);
          if (cue.type === 'narration.playFilm') window.filmTestClip = cue;
          window.filmTestOverviewCommands.push(cue.type);
        }
        send(message);
      };
    ''');
    film.deliver.complete();
    await _until(tester, 'offered the committed AI Overview', () {
      return _has(web, '''
        Array.from(document.querySelectorAll('.drawer button:enabled'))
          .some(button => button.textContent === 'Film Overview') &&
        document.querySelector('.film-editorial-reading, .film-opening-controls') === null
      ''');
    });
    await _capture(tester, 'all-readings-ready', 'western');
    await web.runJavaScript('''
      Array.from(document.querySelectorAll('.drawer button'))
        .find(button => button.textContent === 'Film Overview').click();
    ''');
    await _until(tester, 'started on the exact AI Overview text', () {
      return _has(web, '''
        document.querySelector('.film-caption-markdown')?.innerText === 'The overview starts here.' &&
        document.querySelector('[aria-label="Pause film"]') !== null
      ''');
    });
    if (Platform.isIOS) {
      expect(
        await _has(web, '''
          (() => {
            const first = window.filmTestPlan.segments.find(segment => segment.id === 'identity');
            const last = window.filmTestPlan.segments.find(segment => segment.id === 'weaknesses');
            const clip = window.filmTestClip;
            return clip?.seconds === 0 && clip.clipStart === first.start &&
              clip.clipEnd === last.start + last.duration;
          })()
        '''),
        isTrue,
        reason: 'Overview must use the prepared Film audio with chapter bounds',
      );
    }
    expect(
      await _has(web, '''
        (() => {
          const controls = [...document.querySelectorAll('.film-reading button')];
          const sceneControls = controls.filter(button =>
            ['Previous reading', 'Next reading'].includes(button.getAttribute('aria-label')) ||
            ['✕ SKY', '↺ REPLAY'].includes(button.textContent));
          return sceneControls.length === 4 &&
            sceneControls.every(button => button.disabled) &&
            document.querySelector('.film-reading [aria-label="Pause film"]:enabled') !== null;
        })()
      '''),
      isTrue,
      reason:
          'Scene controls are locked while Overview plays and Pause is available',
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
      reason: 'Overview leaves chart gestures inactive during playback',
    );
    await web.runJavaScript('''
      window.filmTestOverviewCommands.length = 0;
      for (const key of ['ArrowRight', 'ArrowLeft', 'Escape']) {
        document.querySelector('.stage').dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true }));
      }
    ''');
    expect(
      await _has(web, '''
        !window.filmTestOverviewCommands.some(type =>
          ['narration.play', 'narration.seek', 'narration.stop'].includes(type)) &&
        document.querySelector('.film-caption-markdown')?.innerText === 'The overview starts here.' &&
        document.querySelector('.film-reading [aria-label="Pause film"]:enabled') !== null
      '''),
      isTrue,
      reason: 'Keyboard shortcuts cannot cut or exit a playing Overview',
    );
    await _until(
      tester,
      'advanced through Overview with scene controls locked',
      () {
        return _has(web, '''
        (() => {
          const panel = document.querySelector('.film-reading');
          const title = panel?.querySelector('.film-caption-title');
          return !!title && getComputedStyle(title).opacity === '1' &&
            panel.querySelector('.film-caption-markdown')?.innerText === 'Personality comes next.' &&
            panel.querySelector('[aria-label="Pause film"]:enabled') !== null &&
            panel.querySelector('[aria-label="Next reading"]:disabled') !== null;
        })()
      ''');
      },
    );
    await _capture(tester, 'overview-playing', 'western');
    await web.runJavaScript('''
      document.querySelector('[aria-label="Pause film"]').click();
    ''');
    await _until(tester, 'paused after the user pressed Pause', () {
      return _has(web, '''
        document.querySelector('.film-reading [aria-label="Play film"]:enabled') !== null &&
        document.querySelector('.film-reading [aria-label="Next reading"]:enabled') !== null
      ''');
    });
    await _capture(tester, 'overview-paused', 'western');
    await web.runJavaScript('''
      document.querySelector('[aria-label="Previous reading"]').click();
    ''');
    await _until(
      tester,
      'went to the preceding Overview reading while paused',
      () {
        return _has(web, '''
        document.querySelector('.film-caption-markdown')?.innerText === 'The overview starts here.'
      ''');
      },
    );
    for (final text in [
      'Personality comes next.',
      'Strengths have their own scene.',
      'The overview finishes here.',
    ]) {
      await web.runJavaScript('''
        document.querySelector('[aria-label="Next reading"]').click();
      ''');
      await _until(tester, 'reached the next Overview reading', () {
        return _has(web, '''
          document.querySelector('.film-caption-markdown')?.innerText === ${jsonEncode(text)}
        ''');
      });
    }
    await web.runJavaScript('''
      document.querySelector('[aria-label="Next reading"]').click();
    ''');
    expect(
      await _has(web, '''
        document.querySelector('.film-caption-markdown')?.innerText === 'The overview finishes here.'
      '''),
      isTrue,
    );
    await web.runJavaScript('''
      document.querySelector('.film-reading [aria-label="Play film"]').click();
    ''');
    await _until(tester, 'resumed on user input inside the Overview', () {
      return _has(web, '''
        document.querySelector('.film-reading [aria-label="Pause film"]') !== null &&
        document.querySelector('.film-reading [aria-label="Next reading"]:disabled') !== null &&
        document.querySelector('.film-caption-markdown')?.innerText === 'The overview finishes here.'
      ''');
    });
    await _until(tester, 'restored scene controls after Overview ended', () {
      return _has(web, '''
        document.querySelector('.film-reading [aria-label="Play film"]:enabled') !== null &&
        document.querySelector('.film-reading [aria-label="Next reading"]:enabled') !== null &&
        document.querySelector('.film-caption-markdown')?.innerText === 'The overview finishes here.'
      ''');
    });
    expect(film.requests, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<void> _capture(WidgetTester tester, String state, String mode) async {
  if (!Platform.isIOS || !const bool.fromEnvironment('FILM_CAPTURE_EVIDENCE')) {
    return;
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

Future<void> _captureFilmVoice(String locale, String state) async {
  if (!const bool.fromEnvironment('FILM_CAPTURE_UI')) return;
  final stamp = DateTime.now()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll(RegExp('[-:]'), '')
      .replaceFirst('T', '-');
  await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
    'film-voice--$state--iphone-18-pro-max--$locale--vedic--$stamp',
  );
}

Future<bool> _has(WebViewController web, String script) async =>
    (await web.runJavaScriptReturningResult(script)).toString() == 'true';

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

final class _FilmRepository implements IFilmRepository {
  _FilmRepository([FilmManifest? manifest]) : manifest = manifest ?? _manifest;

  final FilmManifest manifest;
  final deliver = Completer<void>();
  int requests = 0;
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
    return Stream.fromFuture(deliver.future.then((_) => manifest));
  }
}

final class _SkyRepository implements IFilmSkyRepository {
  final requests = <(int, bool)>[];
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
    yield [
      for (final utcMs in times)
        FilmSkySample(
          utcMs: utcMs,
          bodies: [
            for (final (index, planet) in AstrologyPlanet.values.indexed)
              if (planet != AstrologyPlanet.unknown)
                FilmSkyBody(
                  planet: planet,
                  longitudeDeg:
                      (index * 29.0 +
                          15 +
                          (utcMs - requests.first.$1) / 7200000) %
                      360,
                  latitudeDeg: -1.2,
                  distanceAu: planet == AstrologyPlanet.moon ? 0.0026 : 1,
                  longitudeSpeedDegPerDay: 12,
                ),
          ],
        ),
    ];
  }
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
      'personality': 'Personality comes next.',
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
