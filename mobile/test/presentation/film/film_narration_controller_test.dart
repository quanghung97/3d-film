import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show Endian;

import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/presentation/film/film_narration_controller.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_frames/src/messages.g.dart';
import 'package:video_frames/video_frames.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late _TestPlayer player;
  late List<String> deviceLocales;
  late List<String> deviceSpeech;
  late List<Map<Object?, Object?>> deviceVoices;
  late Future<void> Function(String)? beforeDeviceSpeech;

  setUp(() {
    deviceLocales = [];
    deviceSpeech = [];
    deviceVoices = [];
    beforeDeviceSpeech = null;
    directory = Directory.systemTemp.createTempSync('film-clock-test-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    const ttsChannel = MethodChannel('flutter_tts');
    messenger.setMockMethodCallHandler(
      pathChannel,
      (_) async => directory.path,
    );
    messenger.setMockMethodCallHandler(ttsChannel, (call) async {
      if (call.method == 'setLanguage') {
        deviceLocales.add(call.arguments as String);
      }
      if (call.method == 'setVoice') {
        deviceVoices.add(call.arguments as Map<Object?, Object?>);
      }
      if (call.method == 'synthesizeToFile') {
        final arguments = call.arguments as Map<Object?, Object?>;
        final text = arguments['text'] as String;
        deviceSpeech.add(text);
        await beforeDeviceSpeech?.call(text);
        File(arguments['fileName'] as String).writeAsBytesSync([1]);
      }
      return 1;
    });
    final mediaApi = VideoFrames.mediaApi;
    VideoFrames.mediaApi = _TestMediaApi();
    addTearDown(() {
      VideoFrames.mediaApi = mediaApi;
      messenger.setMockMethodCallHandler(pathChannel, null);
      messenger.setMockMethodCallHandler(ttsChannel, null);
    });
    player = _TestPlayer(messenger)..install();
    addTearDown(player.uninstall);
  });

  test('reopening Film reuses completed audio for the same narrator', () async {
    final cache = _PlaybackCache();
    const message = {
      'type': 'narration.prepare',
      'chartKey': 'cached-film',
      'filmId': 'cached-film',
      'locale': 'en',
      'readings': [
        {'id': 'intro', 'text': 'Here is your sky.'},
      ],
      'readingDetails': <Map<String, Object>>[],
    };
    final plans = <String>[];
    FilmNarrationController open([FilmReadingVoice? voice]) =>
        FilmNarrationController(
          voicePackFor: (_) => null,
          selectedVoice: () => voice,
          runJavaScript: (script) async {
            if (script.contains('setNarrationPlan')) plans.add(script);
          },
          playbackCache: cache,
          cacheScope: () =>
              (owner: 'account', slot: 'western.en', chart: 'natal'),
        );
    final first = open();
    await first.handleWebMessage(message);
    await first.dispose();
    final reopened = open();
    await reopened.handleWebMessage(message);
    await reopened.dispose();
    expect(deviceSpeech, ['Here is your sky.']);
    expect(plans, [plans.first, plans.first]);

    final differentVoice = open(
      const FilmReadingVoice.device(
        name: 'device:en-alt',
        locale: 'en',
        displayName: 'Alternate',
        deviceLocale: 'en-US',
      ),
    );
    addTearDown(differentVoice.dispose);
    await differentVoice.handleWebMessage(message);
    expect(deviceSpeech, ['Here is your sky.', 'Here is your sky.']);
  });

  test(
    'bundled English replaces cached device speech and reuses Nano audio',
    () async {
      final cache = _PlaybackCache();
      const message = {
        'type': 'narration.prepare',
        'chartKey': 'cached-english-film',
        'filmId': 'cached-english-film',
        'locale': 'en',
        'readings': [
          {'id': 'intro', 'text': 'Here is your sky.'},
        ],
        'readingDetails': <Map<String, Object>>[],
      };
      final plans = <String>[];
      final speech = <String>[];
      Future<void> prepare(FilmVoicePackStore pack) async {
        late final FilmNarrationController controller;
        controller = FilmNarrationController(
          voicePackFor: (_) => pack,
          playbackCache: cache,
          cacheScope: () =>
              (owner: 'account', slot: 'western.en', chart: 'natal'),
          runJavaScript: (script) async {
            if (script.contains('setNarrationPlan')) plans.add(script);
            final call = RegExp(
              r'synthesizeVoice\?\.\((.*)\);$',
            ).firstMatch(script);
            if (call == null) return;
            final args = jsonDecode('[${call[1]}]') as List<dynamic>;
            speech.add(args[2] as String);
            await controller.handleWebMessage({
              'type': 'narration.voiceResult',
              'id': args[0],
              'pcm': base64Encode([1, 0, 2, 0]),
              'sampleRate': 24000,
            });
          },
        );
        await controller.handleWebMessage(message);
        await controller.dispose();
      }

      final downloadable = FilmVoicePackStore(
        locale: 'en',
        directory: () async => directory,
        assets: [
          (
            name: 'model.onnx',
            url: 'https://voice.example/model',
            bytes: 1,
            sha256: '',
          ),
        ],
      );
      await prepare(downloadable);
      expect(deviceSpeech, ['Here is your sky.']);
      final bundled = FilmVoicePackStore(
        locale: 'en',
        directory: () async => directory,
      );
      await prepare(bundled);
      await prepare(bundled);
      expect(deviceSpeech, ['Here is your sky.']);
      expect(speech, ['Here is your sky.']);
      expect(plans.first, isNot(contains('voiceEngine')));
      expect(plans[1], contains('kitten-tts-2-nano-int4'));
      expect(plans[2], plans[1]);
    },
  );

  test(
    'reopens an Explore clip and replaces it after a narrator change',
    () async {
      final cache = _PlaybackCache();
      const message = {
        'type': 'narration.prepare',
        'chartKey': 'film',
        'filmId': 'film',
        'locale': 'en',
        'readings': [
          {'id': 'intro', 'text': 'Intro.'},
        ],
        'readingDetails': [
          {'id': 'sun', 'text': 'Sun reading.'},
          {'id': 'moon', 'text': 'Moon reading.'},
        ],
      };
      FilmReadingVoice? voice;
      Future<FilmNarrationController> open() async {
        final controller = FilmNarrationController(
          voicePackFor: (_) => null,
          selectedVoice: () => voice,
          runJavaScript: (_) async {},
          playbackCache: cache,
          cacheScope: () =>
              (owner: 'account', slot: 'western.en', chart: 'natal'),
        );
        addTearDown(controller.dispose);
        await controller.handleWebMessage(message);
        return controller;
      }

      final first = await open();
      await first.prepareReading('sun');
      await first.prepareReading('moon');
      await first.prepareReading('sun');
      expect(deviceSpeech, ['Intro.', 'Sun reading.', 'Moon reading.']);
      await first.dispose();

      deviceSpeech.clear();
      final reopened = await open();
      await reopened.prepareReading('sun');
      expect(deviceSpeech, isEmpty);

      voice = const FilmReadingVoice.device(
        name: 'device:alternate',
        locale: 'en',
        displayName: 'Alternate',
        deviceLocale: 'en-US',
      );
      await reopened.refreshVoice('en');
      await reopened.prepareReading('sun');
      expect(deviceSpeech, ['Intro.', 'Sun reading.']);
      await reopened.dispose();

      deviceSpeech.clear();
      final replacement = await open();
      await replacement.prepareReading('sun');
      expect(deviceSpeech, isEmpty);
    },
  );

  test('synthesizes an Upcoming Story without a natal Film manifest', () async {
    final scripts = <String>[];
    final narration = FilmNarrationController(
      voicePackFor: (_) => null,
      runJavaScript: (script) async => scripts.add(script),
    );
    addTearDown(narration.dispose);

    unawaited(
      narration.handleWebMessage({
        'type': 'narration.playUpcoming',
        'clipId': 42,
        'text': 'Sao Hỏa chuyển động.',
        'locale': 'vi',
      }),
    );
    await player.firstPlay.future.timeout(const Duration(seconds: 4));
    expect(deviceLocales, ['vi-VN']);
    expect(
      scripts.singleWhere((script) => script.contains('receiveUpcomingVoice')),
      contains('(42,'),
    );
    await narration.handleWebMessage({
      'type': 'narration.stopUpcoming',
      'clipId': 42,
    });
  });

  test(
    'reports narration preparation progress per synthesized reading',
    () async {
      final narration = FilmNarrationController(
        voicePackFor: (_) => null,
        runJavaScript: (_) async {},
      );
      addTearDown(narration.dispose);
      final seen = <double?>[];
      narration.preparationProgress.addListener(
        () => seen.add(narration.preparationProgress.value),
      );
      await narration.handleWebMessage({
        'type': 'narration.prepare',
        'chartKey': 'film-progress',
        'filmId': 'film-progress',
        'locale': 'en',
        'readings': [
          {'id': 'one', 'text': 'One.'},
          {'id': 'two', 'text': 'Two.'},
          {'id': 'three', 'text': 'Three.'},
          {'id': 'four', 'text': 'Four.'},
        ],
        'readingDetails': <Map<String, Object>>[],
      });
      expect(seen, [0, 0.25, 0.5, 0.75, 1, null]);
    },
  );

  test(
    'a device narrator uses its own accent without downloading a pack',
    () async {
      final scripts = <String>[];
      final pack = _UnavailablePack();
      final narration = FilmNarrationController(
        voicePackFor: (_) => pack,
        selectedVoice: () => const FilmReadingVoice.device(
          name: 'device:fr-ca-amelie',
          locale: 'fr',
          displayName: 'Amélie',
          deviceLocale: 'fr-CA',
          deviceIdentifier: 'fr-ca-amelie',
        ),
        downloadMissingVoicePack: true,
        runJavaScript: (script) async => scripts.add(script),
      );
      addTearDown(narration.dispose);
      await narration.handleWebMessage({
        'type': 'narration.prepare',
        'chartKey': 'film-fr',
        'filmId': 'film-fr',
        'locale': 'fr',
        'readings': [
          {'id': 'intro', 'text': 'Voici votre ciel.'},
        ],
        'readingDetails': <Map<String, Object>>[],
      });
      expect(deviceLocales, ['fr-CA']);
      expect(deviceVoices, [
        {'name': 'Amélie', 'locale': 'fr-CA', 'identifier': 'fr-ca-amelie'},
      ]);
      expect(deviceSpeech, ['Voici votre ciel.']);
      expect(pack.installAttempts, 0);
      expect(
        scripts.any((script) => script.contains('setNarrationPlan')),
        isTrue,
      );
    },
  );

  test('prepares a reading before Play and reuses its audio', () async {
    final scripts = <String>[];
    final narration = FilmNarrationController(
      voicePackFor: (_) => null,
      runJavaScript: (script) async => scripts.add(script),
    );
    addTearDown(narration.dispose);
    await narration.handleWebMessage({
      'type': 'narration.prepare',
      'chartKey': 'film',
      'filmId': 'film',
      'locale': 'vi',
      'readings': [
        {'id': 'intro', 'text': 'Vị trí ở 29°49′.', 'locale': 'vi'},
      ],
      'readingDetails': [
        {'id': 'detail', 'text': "Thủy tinh ở 6°04'.", 'locale': 'vi'},
      ],
    });
    await narration.prepareReading('detail');
    expect(deviceSpeech, [
      'Vị trí ở 29 độ 49 phút.',
      'Thủy tinh ở 6 độ 4 phút.',
    ]);
    expect(player.firstPlay.isCompleted, isFalse);
    unawaited(
      narration.handleWebMessage({
        'type': 'narration.playReading',
        'filmId': 'film',
        'readingId': 'detail',
      }),
    );
    await player.firstPlay.future.timeout(const Duration(seconds: 4));
    expect(
      scripts.any(
        (script) =>
            script.contains('setSingleNarrationPlan') &&
            script.contains('"readingId":"detail"'),
      ),
      isTrue,
    );
    expect(deviceLocales, contains('vi-VN'));
    expect(deviceSpeech, [
      'Vị trí ở 29 độ 49 phút.',
      'Thủy tinh ở 6 độ 4 phút.',
    ]);
    expect(player.loads, 2);
  });

  test(
    'Explore plays sentence one before the rest and caches only the complete script',
    () async {
      final cache = _PlaybackCache();
      final release = Completer<void>();
      final second = Completer<void>();
      final scripts = <String>[];
      const lines = ['First.', 'Second.', 'Third.', 'Fourth.', 'Fifth.'];
      final message = {
        'type': 'narration.prepare',
        'chartKey': 'film',
        'filmId': 'film',
        'locale': 'en',
        'readings': [
          {'id': 'intro', 'text': 'Intro.'},
        ],
        'readingDetails': [
          {'id': 'sun', 'text': lines.join(' '), 'sentences': lines},
        ],
      };
      Future<FilmNarrationController> open() async {
        final controller = FilmNarrationController(
          voicePackFor: (_) => null,
          runJavaScript: (script) async => scripts.add(script),
          playbackCache: cache,
          cacheScope: () =>
              (owner: 'account', slot: 'western.en', chart: 'natal'),
        );
        addTearDown(controller.dispose);
        await controller.handleWebMessage(message);
        return controller;
      }

      beforeDeviceSpeech = (text) async {
        if (text == lines[1]) {
          second.complete();
          await release.future;
        }
      };
      final controller = await open();
      addTearDown(() {
        if (!release.isCompleted) release.complete();
      });
      await controller.prepareReading('sun');
      expect(deviceSpeech, ['Intro.', lines.first]);
      unawaited(
        controller.handleWebMessage({
          'type': 'narration.playReading',
          'filmId': 'film',
          'readingId': 'sun',
        }),
      );
      await player.firstPlay.future.timeout(const Duration(seconds: 3));
      await second.future.timeout(const Duration(seconds: 3));
      expect(cache.entries, hasLength(1));
      await player.emitPosition(1, completed: true);
      await Future<void>.delayed(Duration.zero);
      expect(
        scripts.where(
          (s) => s.contains('setNarrationClock') && s.endsWith(', true);'),
        ),
        isEmpty,
      );
      release.complete();
      await player.bufferedThree.future.timeout(const Duration(seconds: 3));
      expect(deviceSpeech, ['Intro.', ...lines.take(4)]);
      await player.emitPosition(0, index: 1);
      await cache.readingWritten.future.timeout(const Duration(seconds: 3));
      expect(deviceSpeech, ['Intro.', ...lines]);
      final bytes = cache.entries.values.last;
      final offset = 4 + ByteData.sublistView(bytes).getUint32(0);
      final wav = ByteData.sublistView(bytes, offset);
      expect(
        wav.getUint32(40, Endian.little),
        lines.length * 4 + 44100 * 2 * 1.25,
      );
      await controller.dispose();
      deviceSpeech.clear();
      final reopened = await open();
      await reopened.prepareReading('sun');
      expect(deviceSpeech, isEmpty);
    },
  );

  test('Play joins the latest selection while speech is queued', () async {
    final started = Completer<void>();
    final release = Completer<void>();
    final scripts = <String>[];
    final narration = FilmNarrationController(
      voicePackFor: (_) => null,
      runJavaScript: (script) async => scripts.add(script),
    );
    addTearDown(narration.dispose);
    addTearDown(() {
      if (!release.isCompleted) release.complete();
    });
    beforeDeviceSpeech = (text) async {
      if (text != 'First reading.') return;
      started.complete();
      await release.future;
    };
    await narration.handleWebMessage({
      'type': 'narration.prepare',
      'chartKey': 'film',
      'filmId': 'film',
      'locale': 'en',
      'readings': [
        {'id': 'intro', 'text': 'Intro.'},
      ],
      'readingDetails': [
        {'id': 'first', 'text': 'First reading.'},
        {'id': 'skipped', 'text': 'Skipped reading.'},
        {'id': 'latest', 'text': 'Latest reading.'},
      ],
    });
    final first = narration.prepareReading('first');
    await started.future.timeout(const Duration(seconds: 4));
    final skipped = narration.prepareReading('skipped');
    final latest = narration.prepareReading('latest');
    unawaited(
      narration.handleWebMessage({
        'type': 'narration.playReading',
        'filmId': 'film',
        'readingId': 'latest',
      }),
    );
    expect(deviceSpeech, ['Intro.', 'First reading.']);
    expect(player.firstPlay.isCompleted, isFalse);
    release.complete();

    await Future.wait([first, skipped, latest]);
    await player.firstPlay.future.timeout(const Duration(seconds: 4));
    expect(deviceSpeech, ['Intro.', 'First reading.', 'Latest reading.']);
    final plans = scripts.where(
      (script) => script.contains('setSingleNarrationPlan'),
    );
    expect(plans.single, contains('"readingId":"latest"'));
  });

  test('sends spoken angle units to the Vietnamese voice pack', () async {
    final voice = _InstalledPack('vi');
    final speech = <String>[];
    late final FilmNarrationController narration;
    narration = FilmNarrationController(
      voicePackFor: (_) => voice,
      runJavaScript: (script) async {
        final call = RegExp(
          r'synthesizeVoice\?\.\((.*)\);$',
        ).firstMatch(script);
        if (call == null) return;
        final args = jsonDecode('[${call[1]}]') as List<dynamic>;
        speech.add(args[2] as String);
        await narration.handleWebMessage({
          'type': 'narration.voiceResult',
          'id': args[0],
          'pcm': base64Encode([1, 0, 2, 0]),
          'sampleRate': 24000,
        });
      },
    );
    addTearDown(narration.dispose);

    await narration.handleWebMessage({
      'type': 'narration.prepare',
      'chartKey': 'vietnamese-film',
      'filmId': 'vietnamese-film',
      'locale': 'vi',
      'readings': [
        {'id': 'intro', 'text': 'Từ 29° đến 30° 05′, cách nhau 1°05′.'},
      ],
      'readingDetails': <Map<String, Object>>[],
    });

    expect(speech, ['Từ 29 độ đến 30 độ 5 phút, cách nhau 1 độ 5 phút.']);
    expect(deviceSpeech, isEmpty);
  });

  test(
    'speaks English angular units for the full Film and individual readings',
    () async {
      final voice = FilmVoicePackStore(
        locale: 'en',
        directory: () async => directory,
      );
      final speech = <String>[];
      late final FilmNarrationController narration;
      narration = FilmNarrationController(
        voicePackFor: (_) => voice,
        runJavaScript: (script) async {
          final call = RegExp(
            r'synthesizeVoice\?\.\((.*)\);$',
          ).firstMatch(script);
          if (call == null) return;
          final args = jsonDecode('[${call[1]}]') as List<dynamic>;
          speech.add(args[2] as String);
          await narration.handleWebMessage({
            'type': 'narration.voiceResult',
            'id': args[0],
            'pcm': base64Encode([1, 0, 2, 0]),
            'sampleRate': 24000,
          });
        },
      );
      addTearDown(narration.dispose);

      await narration.handleWebMessage({
        'type': 'narration.prepare',
        'chartKey': 'english-film',
        'filmId': 'english-film',
        'locale': 'en',
        'readings': [
          {
            'id': 'intro',
            'text': 'Ashwini at 29°49′ and 1°01′. The Sun is at 12.5°.',
          },
        ],
        'readingDetails': [
          {
            'id': 'detail',
            'locale': 'en',
            'text': "The ascendant is at 14°00'.",
          },
        ],
      });
      await narration.prepareReading('detail');

      expect(speech, [
        'Ashwini at 29 degrees 49 minutes and 1 degree 1 minute. The Sun is at 12.5 degrees.',
        'The ascendant is at 14 degrees 0 minutes.',
      ]);
      expect(deviceSpeech, isEmpty);
    },
  );

  test('publishes a ready clock after resuming through buffering', () async {
    final scripts = <String>[];
    final narration = FilmNarrationController(
      voicePackFor: (_) => null,
      runJavaScript: (script) async => scripts.add(script),
    );
    addTearDown(narration.dispose);

    await narration.handleWebMessage({
      'type': 'narration.prepare',
      'chartKey': 'film',
      'filmId': 'film',
      'locale': 'en',
      'readings': [
        {'id': 'intro', 'text': 'The sky at 29°49′.'},
      ],
      'readingDetails': <Map<String, Object>>[],
    });
    expect(
      scripts.any((script) => script.contains('setNarrationPlan')),
      isTrue,
    );
    expect(deviceSpeech, ['The sky at 29 degrees 49 minutes.']);
    const openingDuration = 596 / 24;
    unawaited(
      narration.handleWebMessage({
        'type': 'narration.playFilm',
        'filmId': 'film',
        'seconds': openingDuration,
      }),
    );
    await player.firstPlay.future.timeout(const Duration(seconds: 2));
    expect(player.loads, 1, reason: 'Full Film reuses the prepared track');
    expect(
      player.seeks,
      0,
      reason: 'The track is already at the first reading',
    );
    await _waitForPlayingClock(scripts, openingDuration - 0.001);
    await narration.handleWebMessage({'type': 'narration.pause'});
    scripts.clear();

    unawaited(
      narration.handleWebMessage({'type': 'narration.play', 'seconds': 4.0}),
    );
    await player.resumed.future.timeout(const Duration(seconds: 2));
    expect(
      scripts.where((script) => script.contains('setNarrationClock')),
      isEmpty,
    );
    await player.emitPosition(4.5);

    await _waitForPlayingClock(scripts, 4.5);
    await narration.handleWebMessage({'type': 'narration.pause'});
  });

  test('forwards player completion even when its position is short', () async {
    final terminalClock = Completer<String>();
    final narration = FilmNarrationController(
      voicePackFor: (_) => null,
      runJavaScript: (script) async {
        if (script.contains('setNarrationClock') &&
            script.contains(', false,') &&
            !terminalClock.isCompleted) {
          terminalClock.complete(script);
        }
      },
    );
    addTearDown(narration.dispose);
    await narration.handleWebMessage({
      'type': 'narration.prepare',
      'chartKey': 'film',
      'filmId': 'film',
      'locale': 'en',
      'readings': [
        {'id': 'intro', 'text': 'The sky.'},
      ],
      'readingDetails': <Map<String, Object>>[],
    });
    const openingDuration = 596 / 24;
    unawaited(
      narration.handleWebMessage({
        'type': 'narration.playFilm',
        'filmId': 'film',
        'seconds': openingDuration,
      }),
    );
    await player.firstPlay.future.timeout(const Duration(seconds: 2));
    // The mocked player ends at 30 s, before the assembled timeline ends.
    await player.emitPosition(30, completed: true);
    expect(
      await terminalClock.future.timeout(const Duration(seconds: 2)),
      contains('setNarrationClock?.(30.0, false, 1.0, true)'),
    );
  });

  test(
    'tries the missing default pack before using speech on the device',
    () async {
      final scripts = <String>[];
      final voice = _UnavailablePack();
      final narration = FilmNarrationController(
        voicePackFor: (locale) => locale == 'vi' ? voice : null,
        downloadMissingVoicePack: true,
        runJavaScript: (script) async => scripts.add(script),
      );
      addTearDown(narration.dispose);

      await narration.handleWebMessage({
        'type': 'narration.prepare',
        'chartKey': 'local-vi',
        'filmId': 'local-vi',
        'locale': 'vi',
        'readings': [
          {'id': 'overview', 'text': 'Đây là lá số của bạn.'},
        ],
        'readingDetails': <Map<String, Object>>[],
      });

      expect(voice.installAttempts, 1);
      expect(deviceLocales, ['vi-VN']);
      expect(
        scripts.any((script) => script.contains('setNarrationPlan')),
        isTrue,
      );
    },
  );

  test(
    'uses only the matching voice rate and falls back after ONNX failure',
    () async {
      final scripts = <String>[];
      final requested = <String>[];
      var voiceFails = false;
      final pcm = Uint8List(22050 * 2)..[0] = 1;
      late final FilmNarrationController narration;
      final mandarin = _InstalledPack('zh');
      narration = FilmNarrationController(
        voicePackFor: (locale) => locale == 'zh' ? mandarin : null,
        runJavaScript: (script) async {
          scripts.add(script);
          final call = RegExp(
            r'synthesizeVoice\?\.\((.*)\);$',
          ).firstMatch(script);
          if (call == null) return;
          final args = jsonDecode('[${call[1]}]') as List<dynamic>;
          requested.add(args[1] as String);
          await narration.handleWebMessage({
            'type': 'narration.voiceResult',
            'id': args[0],
            if (!voiceFails) 'pcm': base64Encode(pcm),
            if (!voiceFails) 'sampleRate': 22050,
          });
        },
      );
      addTearDown(narration.dispose);

      Future<Map<String, dynamic>> prepare(String id, String locale) async {
        await narration.handleWebMessage({
          'type': 'narration.prepare',
          'chartKey': id,
          'filmId': id,
          'locale': locale,
          'readings': [
            {'id': 'reading', 'text': 'Film'},
          ],
          'readingDetails': <Map<String, Object>>[],
        });
        final plan = scripts.lastWhere(
          (script) => script.contains('setNarrationPlan'),
        );
        return jsonDecode(
              plan.substring(plan.indexOf('(') + 1, plan.length - 2),
            )
            as Map<String, dynamic>;
      }

      expect((await prepare('english', 'en'))['voiceEngine'], isNull);
      expect(requested, isEmpty);
      final onnxStart = scripts.length;
      final plan = await prepare('mandarin', 'zh');
      expect(plan['voiceEngine'], 'piper-chaowen');
      final segments = (plan['segments'] as List).cast<Map<String, dynamic>>();
      expect(segments.single['speechDuration'], 1);
      expect(deviceLocales, ['en-US']);
      final onnxScripts = scripts.sublist(onnxStart);
      final release = onnxScripts.indexWhere(
        (script) => script.contains('releaseVoice'),
      );
      expect(
        release,
        greaterThan(
          onnxScripts.lastIndexWhere(
            (script) => script.contains('synthesizeVoice'),
          ),
        ),
      );
      expect(
        release,
        lessThan(
          onnxScripts.indexWhere(
            (script) => script.contains('setNarrationPlan'),
          ),
        ),
      );

      voiceFails = true;
      expect((await prepare('fallback', 'zh'))['voiceEngine'], isNull);
      expect(requested, ['zh', 'zh']);
      expect(deviceLocales, ['en-US', 'zh-CN']);
    },
  );
}

final class _PlaybackCache implements IFilmPlaybackCache {
  final entries = <(String, String), Uint8List>{};
  final readingWritten = Completer<void>();

  @override
  Future<Uint8List?> readNarration(String owner, String slot) async =>
      entries[(owner, slot)];

  @override
  Future<void> writeNarration(
    String owner,
    String slot,
    Uint8List bytes,
  ) async {
    entries[(owner, slot)] = bytes;
    if (entries.length > 1 && !readingWritten.isCompleted) {
      readingWritten.complete();
    }
  }

  @override
  Future<FilmManifest?> readManifest(
    String owner,
    String slot,
    String chart,
  ) async => throw UnimplementedError();

  @override
  Future<void> writeManifest(
    String owner,
    String slot,
    String chart,
    FilmManifest manifest,
  ) async => throw UnimplementedError();

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    entries.removeWhere((key, _) => key.$1 == ownerUserId);
  }
}

Future<void> _waitForPlayingClock(List<String> scripts, double minimum) async {
  final clock = RegExp(r'setNarrationClock\?\.\(([\d.]+), true,');
  bool advanced(String script) {
    final match = clock.firstMatch(script);
    return match != null && double.parse(match[1]!) >= minimum;
  }

  for (var i = 0; i < 20; i++) {
    if (scripts.any(advanced)) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(scripts.any(advanced), isTrue, reason: 'Clock updates: $scripts');
}

final class _TestMediaApi extends MediaHostApi {
  @override
  Future<PcmAudioMessage> decodeAudio(String path) async => PcmAudioMessage(
    pcm: Uint8List.fromList([1, 0, 2, 0]),
    sampleRate: 44100,
    channels: 1,
  );
}

final class _TestPlayer {
  _TestPlayer(this.messenger);

  static const _methods = 'com.ryanheise.just_audio.methods';
  static const _events = 'com.ryanheise.just_audio.events';
  static const _data = 'com.ryanheise.just_audio.data';
  static const _codec = StandardMethodCodec();
  final TestDefaultBinaryMessenger messenger;
  final firstPlay = Completer<void>();
  final resumed = Completer<void>();
  final bufferedThree = Completer<void>();
  int appended = 0;
  int loads = 0;
  int seeks = 0;
  Completer<Map<String, Object>>? _playing;
  String? _id;

  void install() {
    messenger.setMockMethodCallHandler(const MethodChannel(_methods), (
      call,
    ) async {
      if (call.method != 'init') return <String, Object>{};
      final arguments = call.arguments as Map<Object?, Object?>;
      final id = arguments['id']! as String;
      _id = id;
      messenger.setMockMethodCallHandler(
        MethodChannel('$_events.$id'),
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        MethodChannel('$_data.$id'),
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        MethodChannel('$_methods.$id'),
        _handle,
      );
      return null;
    });
  }

  Future<Map<String, Object>> _handle(MethodCall call) async {
    switch (call.method) {
      case 'concatenatingInsertAll':
        if (++appended == 3) bufferedThree.complete();
      case 'load':
        loads++;
        final arguments = call.arguments as Map<Object?, Object?>;
        final start = arguments['initialPosition'] as int? ?? 0;
        await emitPosition(start / Duration.microsecondsPerSecond);
        return {'duration': 30000000};
      case 'seek':
        seeks++;
        await emitPosition(4, buffering: true);
      case 'play':
        _playing = Completer<Map<String, Object>>();
        (firstPlay.isCompleted ? resumed : firstPlay).complete();
        return _playing!.future;
      case 'pause':
        _playing?.complete({});
        _playing = null;
    }
    return {};
  }

  Future<void> emitPosition(
    double seconds, {
    int index = 0,
    bool buffering = false,
    bool completed = false,
  }) => messenger.handlePlatformMessage(
    '$_events.$_id',
    _codec.encodeSuccessEnvelope({
      'updateTime': DateTime.now().millisecondsSinceEpoch,
      'updatePosition': (seconds * 1000000).round(),
      'bufferedPosition': 30000000,
      'duration': 30000000,
      'processingState': completed ? 4 : (buffering ? 2 : 3),
      'currentIndex': index,
    }),
    (_) {},
  );

  void uninstall() {
    _playing?.complete({});
    for (final channel in [
      _methods,
      '$_methods.$_id',
      '$_events.$_id',
      '$_data.$_id',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(channel), null);
    }
  }
}

final class _InstalledPack extends FilmVoicePackStore {
  _InstalledPack(String locale) : super(locale: locale);

  @override
  Future<bool> isInstalled() async => true;
}

final class _UnavailablePack extends FilmVoicePackStore {
  int installAttempts = 0;

  @override
  Future<bool> isInstalled() async => false;

  @override
  Future<void> install({
    required CancelToken cancelToken,
    required void Function(int) onProgress,
  }) async {
    installAttempts++;
    throw const SocketException('No connection');
  }
}
