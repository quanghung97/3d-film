import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max, min;
import 'dart:typed_data';

import 'package:audio_session/audio_session.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_frames/video_frames.dart';

import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/domain/film/film_locale.dart';
import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/presentation/film/film_onnx_voice.dart';

part 'film_reading_clip.dart';
part 'film_narration_stream.dart';

typedef _FilmCacheScope = ({String owner, String slot, String chart});
typedef _ReadingClipKey = ({String id, double opening, double closing});

/// Owns Film narration audio and synchronized TTS playback.
final class FilmNarrationController {
  FilmNarrationController({
    required this.runJavaScript,
    required this._voicePackFor,
    this.selectedVoice,
    this.downloadMissingVoicePack = false,
    this.playbackCache,
    this.cacheScope,
    FilmOnnxVoice? voice,
  }) : _voice = voice ?? FilmOnnxVoice(runJavaScript) {
    _indexSubscription = _player.currentIndexStream.listen((_) {
      if (_playlist != null) {
        _fillPlaylist();
        unawaited(_sendClock(_player.position));
      }
      if (_filmPlayback != null) unawaited(_sendClock(_player.position));
    });
    _positionSubscription = _player
        .createPositionStream(
          steps: 3000,
          minPeriod: const Duration(milliseconds: 120),
        )
        .listen((position) {
          unawaited(_sendClock(position));
        });
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      final position = state.processingState == ProcessingState.completed
          ? _player.duration ?? _player.position
          : _player.position;
      unawaited(_sendClock(position));
    });
  }

  static const _openingSeconds = 596 / 24;
  static const _closingSeconds = 209 / 24;
  static const _readingGapSeconds = 1.25;
  static const _synthesisTimeout = Duration(seconds: 12);
  static const _filmSampleRate = 44100;
  static const _filmChannels = 1;
  static const _initialFilmReadings = 4;
  static final _degreeNotation = RegExp(
    r"(\d+(?:[.,]\d+)?)\s*°(?:\s*(\d{1,2})\s*['’′])?(?![A-Za-z0-9])",
  );

  final Future<void> Function(String script) runJavaScript;
  final FilmVoicePackStore? Function(String locale) _voicePackFor;
  final FilmReadingVoice? Function()? selectedVoice;
  final bool downloadMissingVoicePack;
  final IFilmPlaybackCache? playbackCache;
  final ({String owner, String slot, String chart})? Function()? cacheScope;
  final FilmOnnxVoice _voice;

  /// Fraction of the initial Film narration buffer synthesized,
  /// or null when no preparation is running.
  final preparationProgress = ValueNotifier<double?>(null);
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer(handleAudioSessionActivation: false);

  late final StreamSubscription<int?> _indexSubscription;
  _ReadingClip? _activeReading;
  _ReadingClip? _playlist;
  Future<void>? _filling;
  _FilmNarrationStream? _filmStream;
  _FilmStreamPlayback? _filmPlayback;
  Future<void>? _filmFilling;
  Future<void>? _filmAppending;
  Object? _filmGenerationPause;
  bool _openingVoicePaused = false;
  int _filmSynthesisEpoch = 0;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  Future<void>? _prepareFuture;
  Map<String, dynamic>? _prepareMessage;
  CancelToken? _voicePackDownload;
  String? _onnxLocale;
  AudioPlayer? _previewPlayer;
  int _previewGeneration = 0;
  Directory? _workDirectory;
  bool _prepared = false;
  Map<String, Object>? _lastNarrationPlan;
  bool _disposed = false;
  bool _appActive = true;
  int _playbackGeneration = 0;
  int _rendererGeneration = 0;
  String? _narrationAudioPath;
  bool _playbackClockActive = false;
  Duration? _pendingClock;
  Future<void>? _clockSend;
  Map<
    String,
    ({
      String text,
      String locale,
      double minimumDuration,
      List<String> sentences,
    })
  >
  _readingDetails = {};
  String? _chartKey;
  String? _filmId;
  _ReadingClipKey? _readingClipKey;
  Future<_ReadingClip?>? _readingPreparation;
  int _readingSequence = 0;
  int? _upcomingClip;
  int? _upcomingClock;
  int? _upcomingSynthesizing;
  Future<void>? _upcomingPreparation;
  File? _upcomingFile;
  _ReadingClip? _upcomingStream;

  FilmReadingVoice? _selectedFor(String locale) {
    final voice = selectedVoice?.call();
    return voice?.locale == supportedFilmLocale(locale) ? voice : null;
  }

  Future<void> handleWebMessage(Map<String, dynamic> message) async {
    if (_disposed) return;
    switch (message['type']) {
      case 'narration.voiceResult':
        _voice.accept(message);
      case 'narration.prepare':
        final chartKey = message['chartKey'] as String? ?? '';
        final filmId = message['filmId'] as String?;
        if (filmId == null || filmId.isEmpty || chartKey != filmId) return;
        if (chartKey == _chartKey) {
          await _prepareFuture;
          return;
        }
        await _queuePreparation(message, chartKey, filmId);
      case 'narration.playOpening':
        if (!_appActive && message['openingRequest'] is! int) return;
        final generation = ++_playbackGeneration;
        final renderer = _rendererGeneration;
        _playbackClockActive = false;
        _pendingClock = null;
        _filmPlayback?.wantsPlay = false;
        final released = _pauseVoiceForOpening();
        _resumeFilmGeneration();
        await _player.pause();
        await released;
        if (Platform.isIOS &&
            !_disposed &&
            _appActive &&
            generation == _playbackGeneration) {
          try {
            final session = await AudioSession.instance;
            await session.configure(const AudioSessionConfiguration.speech());
          } on PlatformException {
            // WebView playback can proceed with the current audio session.
          }
        }
        final request = message['openingRequest'];
        if (!_disposed && renderer == _rendererGeneration && request is int) {
          await runJavaScript('window.AstaraFilm?.beginOpening?.($request);');
        }
      case 'narration.play':
        if (!_prepared || !_appActive) return;
        final generation = ++_playbackGeneration;
        _playbackClockActive = false;
        _pendingClock = null;
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        if (_filmPlayback case final film?) {
          _resumeFilmGeneration();
          await _seekFilmStream(film, seconds);
        } else if (_playlist == null) {
          await _player.seek(
            Duration(microseconds: (seconds * 1000000).round()),
          );
        } else {
          _fillPlaylist();
        }
        await _playNarration(generation);
      case 'narration.playFilm':
        if (message['filmId'] != _filmId) return;
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        await _playFilm(
          seconds,
          clipStart: (message['clipStart'] as num?)?.toDouble(),
          clipEnd: (message['clipEnd'] as num?)?.toDouble(),
        );
      case 'narration.prepareReading':
        if (message['filmId'] != _filmId) return;
        await prepareReading(message['readingId'] as String);
      case 'narration.playReading':
        if (message['filmId'] != _filmId) return;
        await _startSingleReadingPlayback(
          readingId: message['readingId'] as String? ?? '',
          openingDuration:
              (message['openingDuration'] as num?)?.toDouble() ?? 0,
          closingDuration:
              (message['closingDuration'] as num?)?.toDouble() ?? 0,
        );
      case 'narration.playUpcoming':
        if (message
            case {
              'clipId': final int id,
              'locale': final String locale,
              'text': final String text,
            }
            when _appActive &&
                (locale == 'vi' || locale == 'en') &&
                text.trim().isNotEmpty) {
          await _startUpcoming(
            id,
            locale,
            text,
            autoplay: message['autoplay'] != false,
          );
        }
      case 'narration.pauseUpcoming':
        if (message['clipId'] == _upcomingClock && _upcomingClock != null) {
          _playbackGeneration++;
          await _player.pause();
        }
      case 'narration.resumeUpcoming':
        if (message['clipId'] == _upcomingClock && _upcomingClock != null) {
          await _playNarration(++_playbackGeneration);
        }
      case 'narration.stopUpcoming':
        if (message['clipId'] == _upcomingClip && _upcomingClip != null) {
          await _stopUpcoming();
          _resumeFilmGeneration();
        }
      case 'narration.seek':
        if (!_prepared) return;
        _playbackGeneration++;
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        _filmPlayback?.wantsPlay = false;
        await _player.pause();
        if (_filmPlayback case final film?) {
          await _seekFilmStream(film, seconds);
        } else {
          await _player.seek(
            Duration(microseconds: (seconds * 1000000).round()),
          );
        }
        await _sendClock(_player.position);
      case 'narration.rate':
        final rate = (message['rate'] as num?)?.toDouble();
        if (rate != null && rate.isFinite && rate >= 0.85 && rate <= 1.2) {
          await _player.setSpeed(rate);
          await _sendClock(_player.position);
        }
      case 'narration.pause':
        _playbackGeneration++;
        _filmPlayback?.wantsPlay = false;
        await _player.pause();
        await _sendClock(_player.position);
      case 'narration.stop':
        _stopReading();
        _playbackClockActive = false;
        _playbackGeneration++;
        _openingVoicePaused = false;
        _resumeFilmGeneration();
        await _player.pause();
      case 'narration.active':
        _appActive = message['active'] == true;
        if (!_appActive) {
          _filmPlayback?.wantsPlay = false;
          if (_playlist == null) _invalidateReadingClip();
          if (_upcomingSynthesizing != null) await _stopUpcoming();
          _playbackGeneration++;
          await stopVoicePreview();
          await _player.pause();
          await _sendClock(_player.position);
          if (_playlist == null &&
              _filmFilling == null &&
              (_prepared || _prepareMessage == null)) {
            await _voice.release().catchError((_) {});
          }
        }
    }
  }

  /// Invalidates queued speech when Film receives a different chart.
  Future<void> clear() async {
    _voicePackDownload?.cancel();
    preparationProgress.value = null;
    final stop = _stopUpcoming();
    _invalidateReadingClip();
    _discardFilmStream();
    _prepareMessage = null;
    _chartKey = null;
    _filmId = null;
    _prepared = false;
    _lastNarrationPlan = null;
    _onnxLocale = null;
    _playbackClockActive = false;
    _pendingClock = null;
    _playbackGeneration++;
    final release = _voice.release().catchError((_) {});
    await stopVoicePreview();
    await _player.pause();
    await release;
    await stop;
  }

  Future<void> _queuePreparation(
    Map<String, dynamic> message,
    String chartKey,
    String filmId, {
    bool allowVoiceDownload = true,
    bool useCache = true,
  }) {
    _invalidateReadingClip();
    final previousFilmFilling = _filmFilling;
    final previousFilmAppending = _filmAppending;
    _discardFilmStream();
    _filmGenerationPause = null;
    _prepared = false;
    _lastNarrationPlan = null;
    _prepareMessage = message;
    _chartKey = chartKey;
    _filmId = filmId;
    final preparation = _replaceNarration(
      message,
      chartKey,
      _prepareFuture,
      _upcomingPreparation,
      _readingPreparation,
      previousFilmFilling,
      previousFilmAppending,
      allowVoiceDownload: downloadMissingVoicePack && allowVoiceDownload,
      useCache: useCache,
    );
    _prepareFuture = preparation;
    return preparation;
  }

  Future<void> refreshVoice(String locale) async {
    final message = _prepareMessage;
    final filmId = _filmId;
    if (_disposed ||
        message == null ||
        filmId == null ||
        supportedFilmLocale(message['locale'] as String? ?? '') != locale) {
      return;
    }
    // Fence the old stream before waiting for its in-flight reading.
    _discardFilmStream();
    await _prepareFuture;
    await _filmFilling;
    if (_disposed || !identical(message, _prepareMessage)) return;
    _prepared = false;
    try {
      await runJavaScript('window.AstaraFilm?.resetNarrationForVoice?.();');
    } catch (_) {
      if (_disposed || !identical(message, _prepareMessage)) return;
      rethrow;
    }
    if (_disposed || !identical(message, _prepareMessage)) return;
    // A manual voice refresh may follow removal of the installed pack.
    await _queuePreparation(
      message,
      filmId,
      filmId,
      allowVoiceDownload: false,
      useCache: false,
    );
  }

  /// Generates the current Film narration again after a failed attempt.
  Future<void> retryPreparation() async {
    final message = _prepareMessage;
    final filmId = _filmId;
    if (_disposed || message == null || filmId == null) return;
    _discardFilmStream();
    await _prepareFuture;
    await _filmFilling;
    if (_disposed || !identical(message, _prepareMessage)) return;
    _prepared = false;
    await _queuePreparation(message, filmId, filmId, useCache: false);
  }

  Future<void> playVoicePreview(String locale, String sample) async {
    if (_disposed || !_appActive) return;
    final generation = ++_previewGeneration;
    final pause = Object();
    late final PcmAudio speech;
    try {
      await _pauseFilmGeneration(pause);
      await _prepareFuture;
      if (_disposed || generation != _previewGeneration) return;
      speech = await _voice.synthesize(
        locale,
        _spokenAngles(sample, locale),
        speaker: _selectedFor(locale)?.speaker,
      );
    } finally {
      _resumeFilmGeneration(pause);
    }
    if (_disposed || generation != _previewGeneration) return;
    final cache = await getTemporaryDirectory();
    final file = File(
      '${cache.path}/astara_voice_preview_${DateTime.now().microsecondsSinceEpoch}.wav',
    );
    try {
      await _writeWav(file, speech);
      if (_disposed || generation != _previewGeneration) return;
      final player = _previewPlayer ??= AudioPlayer(
        handleAudioSessionActivation: false,
      );
      await player.setFilePath(file.path);
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      if (_disposed || generation != _previewGeneration) return;
      if (!await session.setActive(true)) {
        throw StateError(
          'The Film preview audio session could not be activated.',
        );
      }
      if (_disposed || generation != _previewGeneration) return;
      await player.play();
    } finally {
      await file.delete().catchError((_) => file);
    }
  }

  Future<void> stopVoicePreview() async {
    _previewGeneration++;
    await _previewPlayer?.stop();
  }

  Future<void> releaseVoice() async {
    await _pauseFilmGeneration(Object());
    await _voice.release();
  }

  Future<void> _replaceNarration(
    Map<String, dynamic> message,
    String chartKey,
    Future<void>? previousPreparation,
    Future<void>? upcomingPreparation,
    Future<_ReadingClip?>? readingPreparation,
    Future<void>? filmFilling,
    Future<void>? filmAppending, {
    required bool allowVoiceDownload,
    required bool useCache,
  }) async {
    await previousPreparation;
    await upcomingPreparation;
    await readingPreparation;
    await _filling;
    await filmFilling;
    await filmAppending;
    if (_disposed || chartKey != _chartKey) return;
    await _player.stop();
    _prepared = false;
    _onnxLocale = null;
    _narrationAudioPath = null;
    _playbackClockActive = false;
    _playbackGeneration++;
    _readingDetails = {};
    await _workDirectory
        ?.delete(recursive: true)
        .catchError((_) => _workDirectory!);
    _workDirectory = null;
    if (_disposed || chartKey != _chartKey) return;
    await _prepare(
      message,
      chartKey,
      allowVoiceDownload: allowVoiceDownload,
      useCache: useCache,
    );
  }

  Future<bool> _ensureVoicePack(
    FilmVoicePackStore pack,
    String chartKey, {
    required bool allowVoiceDownload,
  }) async {
    if (await pack.isInstalled().catchError((_) => false)) return true;
    if (!allowVoiceDownload || _disposed || chartKey != _chartKey) return false;

    final token = CancelToken();
    _voicePackDownload = token;
    try {
      await pack.install(cancelToken: token, onProgress: (_) {});
      return true;
    } on Exception {
      return false;
    } finally {
      _voicePackDownload = null;
    }
  }

  Future<void> _prepare(
    Map<String, dynamic> message,
    String chartKey, {
    required bool allowVoiceDownload,
    required bool useCache,
  }) async {
    try {
      await _prepareNarration(
        message,
        chartKey,
        allowVoiceDownload: allowVoiceDownload,
        useCache: useCache,
      );
    } finally {
      if (!_disposed && chartKey == _chartKey) {
        preparationProgress.value = null;
      }
    }
  }

  Future<void> _prepareNarration(
    Map<String, dynamic> message,
    String chartKey, {
    required bool allowVoiceDownload,
    required bool useCache,
  }) async {
    try {
      final readings = (message['readings'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      if (readings.isEmpty) throw StateError('Film has no narration.');
      final readingDetails = (message['readingDetails'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      _readingDetails = {
        for (final reading in readingDetails)
          reading['id'] as String: (
            text: reading['text'] as String? ?? '',
            sentences:
                (reading['sentences'] as List?)?.cast<String>() ?? const [],
            locale: reading['locale'] as String? ?? 'en',
            minimumDuration:
                (reading['minimumDuration'] as num?)?.toDouble() ?? 0,
          ),
      };

      final temporaryDirectory = await getTemporaryDirectory();
      if (_disposed || chartKey != _chartKey) return;
      final workDirectory = await temporaryDirectory.createTemp('astara_film_');
      if (_disposed || chartKey != _chartKey) {
        await workDirectory.delete(recursive: true);
        return;
      }
      _workDirectory = workDirectory;

      final locale = message['locale'] as String? ?? 'en';
      final voiceLocale = supportedFilmLocale(locale);
      final voice = _selectedFor(locale);
      final pack = voiceLocale == null || (voice?.usesDevice ?? false)
          ? null
          : _voicePackFor(voiceLocale);
      final scope = cacheScope?.call();
      final cache = playbackCache;
      final fingerprint = scope == null || cache == null
          ? null
          : sha256
                .convert(
                  utf8.encode(
                    jsonEncode([
                      chartKey,
                      scope.chart,
                      locale,
                      voice?.name,
                      voice?.deviceIdentifier,
                      pack?.engine,
                      message['openingDuration'],
                      message['closingDuration'],
                      readings,
                    ]),
                  ),
                )
                .toString();
      final audioFile = File('${workDirectory.path}/film_narration.wav');
      if (useCache &&
          scope != null &&
          cache != null &&
          fingerprint != null &&
          await _restoreCachedNarration(
            cache,
            scope,
            fingerprint,
            chartKey,
            audioFile,
            pack,
          )) {
        return;
      }
      if (_disposed || chartKey != _chartKey) return;

      Future<void> saveAudio(Map<String, Object> plan) async {
        if (scope != null && cache != null && fingerprint != null) {
          await _writeCachedNarration(
            cache,
            scope,
            scope.slot,
            fingerprint,
            audioFile,
            plan,
            current: () => !_disposed && chartKey == _chartKey,
          );
        }
      }

      Future<void> prepareAudio({FilmVoicePackStore? model}) async {
        if (readings.length > _initialFilmReadings) {
          await _prepareFilmStream(
            message,
            chartKey,
            audioFile,
            readings,
            model,
            voice,
            saveAudio,
          );
          return;
        }
        final plan = await _buildNarration(
          message,
          chartKey,
          workDirectory,
          readings,
          pack: model,
          speaker: voice?.speaker,
        );
        if (plan == null || _disposed || chartKey != _chartKey) return;
        await _loadNarration(audioFile, plan, chartKey, model?.locale);
        await saveAudio(plan);
        await _publishNarration(plan, chartKey);
      }

      if (pack != null &&
          await _ensureVoicePack(
            pack,
            chartKey,
            allowVoiceDownload: allowVoiceDownload,
          ) &&
          !_disposed &&
          chartKey == _chartKey) {
        try {
          await prepareAudio(model: pack);
          return;
        } catch (_) {
          if (_disposed || chartKey != _chartKey) return;
          await _voice.release().catchError((_) {});
        }
      }
      if (_disposed || chartKey != _chartKey) return;
      await _tts.awaitSynthCompletion(true);
      await _setVoice(locale, voice: voice);
      await prepareAudio();
    } catch (_) {
      if (_disposed || chartKey != _chartKey) return;
      await _reportNarrationError();
    }
  }

  Future<void> _prepareFilmStream(
    Map<String, dynamic> message,
    String chartKey,
    File audioFile,
    List<Map<String, dynamic>> readings,
    FilmVoicePackStore? model,
    FilmReadingVoice? voice,
    Future<void> Function(Map<String, Object>) save,
  ) async {
    double aligned(double seconds) =>
        (seconds * _filmSampleRate).round() / _filmSampleRate;
    final stream = _FilmNarrationStream(
      filmId: chartKey,
      readingCount: readings.length,
      openingDuration: aligned(
        (message['openingDuration'] as num?)?.toDouble() ?? _openingSeconds,
      ),
      closingDuration: aligned(
        (message['closingDuration'] as num?)?.toDouble() ?? _closingSeconds,
      ),
      engine: model?.engine,
    );
    _filmStream = stream;
    final locale = model?.locale ?? (message['locale'] as String? ?? 'en');
    bool streamCurrent() =>
        _filmStream == stream && !_disposed && chartKey == _chartKey;
    stream.generateNext = () async {
      final epoch = _filmSynthesisEpoch;
      bool current() => streamCurrent() && epoch == _filmSynthesisEpoch;
      final index = stream.parts.length;
      final reading = readings[index];
      final part = File('${audioFile.path}.$index.wav');
      final result = await _prepareReadingClip(
        text: reading['text'] as String? ?? '',
        locale: locale,
        useOnnx: model != null,
        audioFile: part,
        sampleRate: _filmSampleRate,
        channels: _filmChannels,
        current: current,
        closingDuration: index == readings.length - 1
            ? stream.closingDuration
            : 0,
        minimumDuration: (reading['minimumDuration'] as num?)?.toDouble() ?? 0,
        voice: voice,
        fallbackToDevice: index >= _initialFilmReadings,
      );
      if (!current() || result == null) return;
      stream.cacheable &= result.usedOnnx == (model != null);
      stream.parts.add((
        file: part,
        id: reading['id'] as String,
        start: stream.end,
        duration: result.plan['duration']!,
        speechDuration: result.plan['speechDuration']!,
      ));
    };
    stream.finish = () async {
      if (model != null) await _voice.releaseIfIdle().catchError((_) {});
      if (!streamCurrent()) return;
      final frames = ((stream.end + stream.closingDuration) * _filmSampleRate)
          .round();
      final output = audioFile.openWrite();
      try {
        output.add(
          _wavHeader(
            frames * _filmChannels * 2,
            _filmSampleRate,
            _filmChannels,
          ),
        );
        output.add(
          Uint8List(
            (stream.openingDuration * _filmSampleRate).round() *
                _filmChannels *
                2,
          ),
        );
        for (final part in stream.parts) {
          if (!streamCurrent()) return;
          await output.addStream(part.file.openRead(44));
        }
      } finally {
        await output.close();
      }
      if (!streamCurrent()) return;
      _narrationAudioPath = audioFile.path;
      if (stream.cacheable) await save(stream.plan);
    };

    for (var index = 0; index < _initialFilmReadings; index++) {
      if (!streamCurrent()) return;
      preparationProgress.value = index / _initialFilmReadings;
      await stream.generateNext();
    }
    if (!streamCurrent()) return;
    preparationProgress.value = 1;
    _onnxLocale = model?.locale;
    await _publishNarration(stream.plan, chartKey);
    _fillFilm();
  }

  void _discardFilmStream() {
    _filmSynthesisEpoch++;
    _openingVoicePaused = false;
    _filmStream = null;
    if (_filmPlayback != null) {
      _playbackClockActive = false;
      _pendingClock = null;
    }
    _filmPlayback = null;
  }

  Future<void> _pauseFilmGeneration(Object pause) async {
    _filmGenerationPause = pause;
    final filling = _filmFilling;
    final appending = _filmAppending;
    await filling;
    await appending?.catchError((_) {});
  }

  void _resumeFilmGeneration([Object? pause]) {
    if (pause != null && !identical(pause, _filmGenerationPause)) return;
    _filmGenerationPause = null;
    _fillFilm();
  }

  void _fillFilm() {
    final stream = _filmStream;
    if (_disposed ||
        !_prepared ||
        stream == null ||
        !stream.needsMore ||
        _openingVoicePaused ||
        _filmGenerationPause != null ||
        _playlist != null ||
        _upcomingClip != null ||
        _filmFilling != null) {
      return;
    }
    _filmFilling = _generateRemainingFilm(stream).whenComplete(() {
      _filmFilling = null;
      _fillFilm();
    });
  }

  Future<void> _generateRemainingFilm(_FilmNarrationStream stream) async {
    bool current() => !_disposed && _filmStream == stream;
    final reading = _readingPreparation;
    final upcoming = _upcomingPreparation;
    final filling = _filling;
    try {
      await reading;
      await upcoming;
      await filling;
      while (current() &&
          !_openingVoicePaused &&
          _filmGenerationPause == null &&
          _playlist == null &&
          _upcomingClip == null &&
          stream.needsMore) {
        final before = stream.parts.length;
        await stream.generateNext();
        if (!current()) return;
        if (stream.parts.length == before) break;
        await _publishNarration(stream.plan, stream.filmId);
        await _appendFilmParts(stream);
      }
      if (current() && !stream.needsMore) {
        try {
          await stream.finish();
        } on FileSystemException {
          // The complete playlist is still playable if joining the WAV fails.
        }
      }
    } catch (_) {
      if (!current()) return;
      _discardFilmStream();
      _prepared = false;
      _playbackClockActive = false;
      await _player.pause();
      await _reportNarrationError();
    }
  }

  Future<void> _pauseVoiceForOpening() async {
    // The system narrator is independent of the ONNX runtime and can continue.
    if (_onnxLocale == null) return;
    _openingVoicePaused = true;
    _filmSynthesisEpoch++;
    await _voice.release().catchError((_) {});
    await _filmFilling;
  }

  /// Freeze native playback while the visual renderer is replaced. Buffered
  /// WAVs, the manifest's measured timings and the voice cache stay alive.
  Future<void> suspendRenderer() async {
    _rendererGeneration++;
    _playbackGeneration++;
    _playbackClockActive = false;
    _pendingClock = null;
    _filmPlayback?.wantsPlay = false;
    await _player.pause();
  }

  /// Reinstall the current plan on a new document without synthesizing again.
  Future<bool> restoreRenderer(String filmId) async {
    if (_disposed || _filmId != filmId) return false;
    await _prepareFuture;
    final plan = _lastNarrationPlan;
    if (_disposed || _filmId != filmId || !_prepared || plan == null) {
      return false;
    }
    await runJavaScript(
      'window.AstaraFilm?.setNarrationPlan?.(${jsonEncode(plan)});',
    );
    return true;
  }

  Future<bool> _restoreCachedNarration(
    IFilmPlaybackCache cache,
    _FilmCacheScope scope,
    String fingerprint,
    String chartKey,
    File audioFile,
    FilmVoicePackStore? pack,
  ) async {
    try {
      final plan = await _readCachedNarration(
        cache,
        scope,
        scope.slot,
        fingerprint,
        audioFile,
        current: () => !_disposed && chartKey == _chartKey,
      );
      if (plan == null || _disposed || chartKey != _chartKey) return false;
      if (pack != null &&
          plan['voiceEngine'] != pack.engine &&
          await pack.isInstalled().catchError((_) => false)) {
        return false;
      }
      if (_disposed || chartKey != _chartKey) return false;
      await _loadNarration(
        audioFile,
        plan,
        chartKey,
        pack != null && plan['voiceEngine'] == pack.engine ? pack.locale : null,
      );
      await _publishNarration(plan, chartKey);
      return true;
    } on Object {
      return false;
    }
  }

  Future<Map<String, Object>?> _readCachedNarration(
    IFilmPlaybackCache cache,
    _FilmCacheScope scope,
    String slot,
    String fingerprint,
    File audioFile, {
    required bool Function() current,
  }) async {
    try {
      final bytes = await cache.readNarration(scope.owner, slot);
      if (bytes == null ||
          bytes.length < 4 ||
          !current() ||
          cacheScope?.call() != scope) {
        return null;
      }
      final offset = 4 + ByteData.sublistView(bytes).getUint32(0);
      if (offset + 44 >= bytes.length) return null;
      final data =
          jsonDecode(utf8.decode(Uint8List.sublistView(bytes, 4, offset)))
              as Map<String, dynamic>;
      if (data['key'] != fingerprint) return null;
      final plan = (data['plan'] as Map<String, dynamic>)
          .cast<String, Object>();
      await audioFile.writeAsBytes(Uint8List.sublistView(bytes, offset));
      return plan;
    } on Object {
      return null;
    }
  }

  Future<void> _writeCachedNarration(
    IFilmPlaybackCache cache,
    _FilmCacheScope scope,
    String slot,
    String fingerprint,
    File audioFile,
    Map<String, Object> plan, {
    required bool Function() current,
  }) async {
    try {
      final header = utf8.encode(
        jsonEncode({'key': fingerprint, 'plan': plan}),
      );
      final length = ByteData(4)..setUint32(0, header.length);
      final audio = await audioFile.readAsBytes();
      if (!current() || cacheScope?.call() != scope) return;
      await cache.writeNarration(
        scope.owner,
        slot,
        (BytesBuilder(copy: false)
              ..add(length.buffer.asUint8List())
              ..add(header)
              ..add(audio))
            .takeBytes(),
      );
    } on Object {
      // A cache failure must not prevent playback of the generated WAV.
    }
  }

  Future<Map<String, Object>?> _buildNarration(
    Map<String, dynamic> message,
    String chartKey,
    Directory workDirectory,
    List<Map<String, dynamic>> readings, {
    FilmVoicePackStore? pack,
    int? speaker,
  }) async {
    final segments = <Map<String, Object>>[];
    final audioParts = <Int16List>[];
    const sampleRate = _filmSampleRate;
    const channels = _filmChannels;
    final openingSeconds =
        (message['openingDuration'] as num?)?.toDouble() ?? _openingSeconds;
    final closingSeconds =
        (message['closingDuration'] as num?)?.toDouble() ?? _closingSeconds;
    final openingFrames = (openingSeconds * sampleRate).round();
    var audioFrames = openingFrames;
    audioParts.add(Int16List(openingFrames));
    final locale = pack?.locale ?? (message['locale'] as String? ?? 'en');

    for (var index = 0; index < readings.length; index++) {
      if (_disposed || chartKey != _chartKey) return null;
      preparationProgress.value = index / readings.length;
      final reading = readings[index];
      final id = reading['id'] as String;
      final text = _spokenAngles(reading['text'] as String? ?? '', locale);
      if (text.isEmpty) continue;

      final extension = Platform.isIOS ? 'caf' : 'wav';
      final synthesized = File(
        '${workDirectory.path}/speech_$index.$extension',
      );
      final source = pack == null
          ? await _synthesizeReading(text, synthesized)
          : await _voice.synthesize(pack.locale, text, speaker: speaker);
      if (source == null || source.samples.isEmpty) {
        throw StateError('The Film voice returned no audio.');
      }
      final speech = _resample(source, sampleRate, channels);
      final speechFrames = speech.length;
      final start = audioFrames / sampleRate;
      final gapFrames = _readingGapFrames(
        sampleRate,
        speechFrames,
        (reading['minimumDuration'] as num?)?.toDouble() ?? 0,
      );
      audioParts
        ..add(speech)
        ..add(Int16List(gapFrames * channels));
      audioFrames += speechFrames + gapFrames;
      segments.add({
        'id': id,
        'start': start,
        'speechDuration': speechFrames / sampleRate,
        'duration': (speechFrames + gapFrames) / sampleRate,
      });
    }

    if (segments.isEmpty) throw StateError('The Film narration has no audio.');
    if (_disposed || chartKey != _chartKey) return null;
    preparationProgress.value = 1;
    if (pack != null) {
      await _voice.releaseIfIdle().catchError((_) {});
      if (_disposed || chartKey != _chartKey) return null;
    }
    final closingFrames = (closingSeconds * sampleRate).round();
    audioParts.add(Int16List(closingFrames * channels));
    audioFrames += closingFrames;
    final samples = Int16List(audioFrames * channels);
    var offset = 0;
    for (final part in audioParts) {
      samples.setRange(offset, offset + part.length, part);
      offset += part.length;
    }
    final audioFile = File('${workDirectory.path}/film_narration.wav');
    await _writeWav(
      audioFile,
      PcmAudio(samples, sampleRate: sampleRate, channels: channels),
    );
    return {
      'filmId': ?_filmId,
      if (pack != null) 'voiceEngine': pack.engine,
      'openingDuration': openingFrames / sampleRate,
      'closingDuration': closingFrames / sampleRate,
      'totalDuration': audioFrames / sampleRate,
      'segments': segments,
    };
  }

  Future<void> _loadNarration(
    File audioFile,
    Map<String, Object> plan,
    String chartKey,
    String? onnxLocale,
  ) async {
    await _player.setFilePath(
      audioFile.path,
      initialPosition: Duration(
        microseconds:
            ((plan['openingDuration'] as num) * Duration.microsecondsPerSecond)
                .round(),
      ),
    );
    if (_disposed || chartKey != _chartKey) return;
    _narrationAudioPath = audioFile.path;
    _onnxLocale = onnxLocale;
  }

  Future<void> _publishNarration(
    Map<String, Object> plan,
    String chartKey,
  ) async {
    if (_disposed || chartKey != _chartKey) return;
    _prepared = true;
    _lastNarrationPlan = plan;
    await runJavaScript(
      'window.AstaraFilm?.setNarrationPlan?.(${jsonEncode(plan)});',
    );
  }

  Future<void> _setVoice(String locale, {FilmReadingVoice? voice}) async {
    if (await _tts
            .setLanguage(voice?.deviceLocale ?? filmVoiceLocale(locale))
            .timeout(_synthesisTimeout) !=
        1) {
      throw StateError('The Film narration language is unavailable.');
    }
    if (voice != null && voice.usesDevice) {
      final selected = await _tts
          .setVoice({
            'name': voice.displayName,
            'locale': voice.deviceLocale!,
            'identifier': ?voice.deviceIdentifier,
          })
          .timeout(_synthesisTimeout);
      if (selected != 1) {
        throw StateError('The selected Film narrator is unavailable.');
      }
    }
    await _tts.setSpeechRate(0.48);
  }

  Future<void> _reportNarrationError() async {
    final filmId = _filmId;
    if (_disposed || filmId == null) return;
    await runJavaScript(
      'window.AstaraFilm?.setNarrationError?.("Voice generation is unavailable on this device.", ${jsonEncode(filmId)});',
    );
  }

  Future<void> _playNarration(int generation) async {
    if (_disposed || !_appActive || generation != _playbackGeneration) return;
    // The shared iOS session may have been configured by another player.
    // Playback follows the media volume even when the ringer is silent.
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      if (_disposed || !_appActive || generation != _playbackGeneration) return;
      if (!await session.setActive(true)) {
        throw StateError('The Film audio session could not be activated.');
      }
      if (_disposed || !_appActive || generation != _playbackGeneration) return;
      _filmPlayback?.wantsPlay = true;
      final playback = _player.play();
      _playbackClockActive = true;
      _fillPlaylist();
      await playback;
      if (generation == _playbackGeneration) await _sendClock(_player.position);
    } catch (_) {
      if (_disposed || generation != _playbackGeneration) return;
      _playbackClockActive = false;
      if (_upcomingClock case final id?) {
        await _sendUpcomingVoice(id, null);
      } else {
        await _reportNarrationError();
      }
    }
  }

  Future<void> _playFilm(
    double seconds, {
    double? clipStart,
    double? clipEnd,
  }) async {
    _stopReading();
    final audioPath = _narrationAudioPath;
    final stream = _filmStream;
    if (!_prepared ||
        (audioPath == null && stream == null) ||
        _disposed ||
        !_appActive) {
      return;
    }
    _openingVoicePaused = false;
    final generation = ++_playbackGeneration;
    _playbackClockActive = false;
    _pendingClock = null;
    try {
      await _filmAppending?.catchError((_) {});
      await _player.pause();
      if (_disposed || generation != _playbackGeneration) return;
      if (audioPath == null && stream != null) {
        // The first few reading WAVs already exist. The remaining files are
        // appended to this playlist as their timings become available.
        await _filling;
        await _readingPreparation;
        if (_disposed || generation != _playbackGeneration) return;
        await _loadFilmStream(stream, seconds, clipStart, clipEnd);
        if (_disposed || generation != _playbackGeneration) return;
        _resumeFilmGeneration();
        await _playNarration(generation);
        return;
      }
      final uri = Uri.file(audioPath!);
      Duration position(double seconds) => Duration(
        microseconds: (seconds * Duration.microsecondsPerSecond).round(),
      );
      final start = position(seconds);
      final playingClip = clipStart != null && clipEnd != null;
      final source = _player.audioSource;
      if (!playingClip &&
          source is UriAudioSource &&
          source.uri == uri &&
          _player.processingState == ProcessingState.ready) {
        if ((_player.position - start).abs() >=
            const Duration(milliseconds: 1)) {
          await _player.seek(start);
        }
      } else {
        await _tts.stop();
        if (_disposed || generation != _playbackGeneration) return;
        final audio = AudioSource.uri(uri);
        await _player.setAudioSource(
          playingClip
              ? ClippingAudioSource(
                  child: audio,
                  start: position(clipStart),
                  end: position(clipEnd),
                )
              : audio,
          initialPosition: start,
        );
      }
      await _playNarration(generation);
    } catch (_) {
      if (_disposed || generation != _playbackGeneration) return;
      await _reportNarrationError();
    }
  }

  Future<void> _loadFilmStream(
    _FilmNarrationStream stream,
    double seconds,
    double? clipStart,
    double? clipEnd,
  ) async {
    var first = 0;
    var end = stream.readingCount;
    final clip = clipStart != null && clipEnd != null;
    if (clip) {
      first = stream.parts.indexWhere(
        (part) => (part.start - clipStart).abs() < 0.001,
      );
      end =
          stream.parts.indexWhere(
            (part) => (part.start + part.duration - clipEnd).abs() < 0.001,
          ) +
          1;
      if (first < 0 || end <= first) {
        throw StateError('The Film clip is not yet buffered.');
      }
    }
    final playback = _FilmStreamPlayback(
      stream,
      first: first,
      end: end,
      clip: clip,
    );
    final start = playback.locate(seconds);
    playback.loaded = playback.available;
    final generation = _playbackGeneration;
    await _player.setAudioSources(
      [
        for (var index = 0; index < playback.loaded; index++)
          playback.sourceAt(index),
      ],
      initialIndex: start.index,
      initialPosition: start.position,
    );
    if (_disposed ||
        _filmStream != stream ||
        generation != _playbackGeneration) {
      return;
    }
    _filmPlayback = playback;
    await _appendFilmParts(stream);
  }

  Future<void> _seekFilmStream(
    _FilmStreamPlayback playback,
    double seconds,
  ) async {
    await _appendFilmParts(playback.stream);
    if (_disposed || _filmPlayback != playback) return;
    final target = playback.locate(seconds);
    await _player.seek(target.position, index: target.index);
  }

  Future<void> _appendFilmParts(_FilmNarrationStream stream) async {
    final playback = _filmPlayback;
    if (playback == null || playback.stream != stream) return;
    final previous = _filmAppending;
    final update = () async {
      await previous;
      bool current() => !_disposed && _filmPlayback == playback;
      while (current() && playback.loaded < playback.available) {
        final index = playback.loaded;
        final stalled = _player.processingState == ProcessingState.completed;
        await _player.addAudioSource(playback.sourceAt(index));
        if (!current()) return;
        playback.loaded++;
        if (playback.wantsPlay &&
            (stalled || _player.processingState == ProcessingState.completed) &&
            (_player.currentIndex ?? 0) < index) {
          await _player.seek(Duration.zero, index: index);
          if (current() && playback.wantsPlay && !_player.playing) {
            unawaited(_playNarration(_playbackGeneration));
          }
        }
      }
    }();
    _filmAppending = update;
    try {
      await update;
    } finally {
      if (identical(_filmAppending, update)) _filmAppending = null;
    }
  }

  /// Synthesizes the selected Explore item without starting the player.
  Future<void> prepareReading(String readingId) async {
    await _requestReadingClip((id: readingId, opening: 0, closing: 0));
  }

  void _invalidateReadingClip() {
    _activeReading = null;
    _playlist = null;
    _readingClipKey = null;
    _readingSequence++;
  }

  void _stopReading() {
    if (_playlist?.streaming ?? false) _invalidateReadingClip();
    _activeReading = null;
    _playlist = null;
    _filmPlayback = null;
  }

  Future<_ReadingClip?>? _requestReadingClip(_ReadingClipKey key) {
    final reading = _readingDetails[key.id];
    final directory = _workDirectory;
    if (!_prepared ||
        _disposed ||
        !_appActive ||
        reading == null ||
        directory == null) {
      return null;
    }
    if (_readingClipKey == key) return _readingPreparation;

    _stopReading();
    final pause = Object();
    final filmPreparation = _pauseFilmGeneration(pause);
    final filling = _filling;
    final previous = _readingPreparation;
    final upcoming = _upcomingPreparation;
    final sequence = ++_readingSequence;
    _readingClipKey = key;
    bool current() => !_disposed && sequence == _readingSequence;
    final audioFile = File('${directory.path}/reading_$sequence.wav');

    // Do not overlap synthesis on the shared native voice engine. A newer
    // selection can skip earlier queued items before they reach that engine.
    return _readingPreparation = () async {
      await filmPreparation;
      await filling;
      final oldClip = await previous;
      final source = _player.audioSource;
      await oldClip?.removeExcept(source is UriAudioSource ? source.uri : null);
      await upcoming;
      if (!current()) return null;
      try {
        final locale = reading.locale;
        final text = _plainText(reading.text);
        final voice = _selectedFor(locale);
        final useOnnx =
            _onnxLocale != null &&
            _onnxLocale == supportedFilmLocale(locale) &&
            !(voice?.usesDevice ?? false);
        final pack = useOnnx ? _voicePackFor(_onnxLocale!) : null;
        final cache = playbackCache;
        final scope = cacheScope?.call();
        String? fingerprint;
        final slot = '${scope?.slot}.explore.v1.${key.id}';
        if (cache != null && scope != null) {
          fingerprint = sha256
              .convert(
                utf8.encode(
                  jsonEncode([
                    scope.chart,
                    _filmId,
                    locale,
                    text,
                    reading.minimumDuration,
                    key.opening,
                    key.closing,
                    voice?.name,
                    voice?.speaker,
                    voice?.deviceLocale,
                    voice?.deviceIdentifier,
                    useOnnx,
                    pack?.engine,
                    pack?.version,
                  ]),
                ),
              )
              .toString();
          final cached = await _readCachedNarration(
            cache,
            scope,
            slot,
            fingerprint,
            audioFile,
            current: current,
          );
          if (cached != null &&
              current() &&
              cached['duration'] is num &&
              cached['speechDuration'] is num) {
            return _ReadingClip(audioFile, cached);
          }
        }
        if (!current()) return null;
        Future<void> save(_ReadingClip clip) async {
          if (cache != null &&
              scope != null &&
              fingerprint != null &&
              clip.cacheable) {
            await _writeCachedNarration(
              cache,
              scope,
              slot,
              fingerprint,
              audioFile,
              clip.plan,
              current: current,
            );
          }
        }

        final sentences = reading.sentences;
        if (sentences.length > 1 && key.opening == 0 && key.closing == 0) {
          final clip = _ReadingClip(audioFile, {}, sentences: sentences);
          clip.generateNext = () async {
            final index = clip.parts.length;
            final part = File('${audioFile.path}.$index.wav');
            final last = index == sentences.length - 1;
            final result = await _prepareReadingClip(
              text: sentences[index],
              locale: locale,
              useOnnx: useOnnx,
              audioFile: part,
              sampleRate: _filmSampleRate,
              channels: _filmChannels,
              minimumDuration: reading.minimumDuration - clip.speech,
              current: current,
              voice: voice,
              padEnd: last,
            );
            if (result == null || !current()) {
              await part.delete().catchError((_) => part);
              return;
            }
            clip.cacheable &= result.usedOnnx == useOnnx;
            clip.add(part, result.plan['speechDuration']!);
            final duration = clip.starts.last + result.plan['duration']!;
            if (index == 0) {
              final estimate = max(
                clip.speech,
                clip.speech * text.length / sentences.first.length,
              );
              clip.plan.addAll({
                'openingDuration': 0.0,
                'closingDuration': 0.0,
                'speechDuration': estimate,
                'duration': max(
                  reading.minimumDuration,
                  estimate + _readingGapSeconds,
                ),
              });
            }
            if (last) {
              clip.plan.addAll({
                'speechDuration': clip.speech,
                'duration': duration,
                'sentenceStarts': clip.starts,
              });
            }
          };
          clip.finish = () async {
            final pcm = BytesBuilder(copy: false);
            for (final part in clip.parts) {
              if (!current()) return;
              final wav = await part.readAsBytes();
              pcm.add(Uint8List.sublistView(wav, 44));
            }
            final bytes = pcm.takeBytes();
            await _writeWav(
              audioFile,
              PcmAudio(
                Int16List.sublistView(bytes),
                sampleRate: _filmSampleRate,
                channels: _filmChannels,
              ),
            );
            if (!current()) return;
            clip.joined = true;
            await save(clip);
          };
          await clip.generateNext();
          if (current()) return clip;
        } else {
          final result = await _prepareReadingClip(
            text: sentences.singleOrNull ?? text,
            locale: locale,
            useOnnx: useOnnx,
            audioFile: audioFile,
            sampleRate: _filmSampleRate,
            channels: _filmChannels,
            openingDuration: key.opening,
            closingDuration: key.closing,
            minimumDuration: reading.minimumDuration,
            current: current,
            voice: voice,
          );
          if (result != null && current()) {
            final clip = _ReadingClip(audioFile, result.plan)
              ..cacheable = result.usedOnnx == useOnnx;
            await save(clip);
            if (current()) return clip;
          }
        }
      } catch (_) {
        // Preparation is speculative until Play; let the user retry on tap.
      }
      if (current()) _readingClipKey = null;
      await audioFile.delete().catchError((_) => audioFile);
      return null;
    }().whenComplete(() => _resumeFilmGeneration(pause));
  }

  Future<void> _startSingleReadingPlayback({
    required String readingId,
    required double openingDuration,
    required double closingDuration,
  }) async {
    final preparation = _requestReadingClip((
      id: readingId,
      opening: openingDuration,
      closing: closingDuration,
    ));
    if (preparation == null) return;
    _filmPlayback = null;
    final filmPreparation = _pauseFilmGeneration(Object());
    final generation = ++_playbackGeneration;
    final sequence = _readingSequence;
    bool current() =>
        !_disposed &&
        _appActive &&
        generation == _playbackGeneration &&
        sequence == _readingSequence;
    _playbackClockActive = false;
    _pendingClock = null;
    try {
      await filmPreparation;
      await _player.stop();
      final clip = await preparation;
      if (!current()) return;
      if (clip == null) {
        await _reportNarrationError();
        return;
      }
      await _player.setFilePath(clip.first.path);
      if (!current()) return;
      _activeReading = clip;
      _playlist = clip.streaming ? clip : null;
      final reply = {
        'filmId': _filmId,
        'readingId': readingId,
        ...clip.plan,
        if (clip.streaming) 'streaming': true,
      };
      await runJavaScript(
        'window.AstaraFilm?.setSingleNarrationPlan?.(${jsonEncode(reply)});',
      );
      if (current()) await _playNarration(generation);
    } catch (_) {
      if (current()) await _reportNarrationError();
    }
  }

  void _fillPlaylist() {
    final clip = _playlist;
    if (clip == null || _filling != null || !_appActive || !clip.needsMore) {
      return;
    }
    _filling = _appendSentences(clip).whenComplete(() {
      _filling = null;
      if (_playlist != clip) _fillPlaylist();
    });
  }

  Future<void> _appendSentences(_ReadingClip clip) async {
    try {
      while (_playlist == clip &&
          _appActive &&
          clip.needsMore &&
          clip.parts.length <= (_player.currentIndex ?? 0) + 3) {
        await clip.generateNext();
        if (_playlist != clip || _disposed) return;
        final index = clip.parts.length - 1;
        final stalled = _player.processingState == ProcessingState.completed;
        await _player.addAudioSource(AudioSource.file(clip.parts.last.path));
        if (_playlist != clip || _disposed) return;
        if ((stalled || _player.processingState == ProcessingState.completed) &&
            (_player.currentIndex ?? 0) < index) {
          await _player.seek(Duration.zero, index: index);
        }
        if (!clip.needsMore) await clip.finish();
      }
    } catch (_) {
      if (_playlist != clip || _disposed) return;
      _invalidateReadingClip();
      _playbackClockActive = false;
      await _player.pause();
      if (_upcomingClock case final id?) {
        await _sendUpcomingVoice(id, null);
      } else {
        await _reportNarrationError();
      }
    }
  }

  Future<void> _startUpcoming(
    int id,
    String locale,
    String text, {
    bool autoplay = true,
  }) async {
    if (_disposed || !_appActive) return;
    _stopReading();
    final filmPreparation = _pauseFilmGeneration(Object());
    final stopping = _stopUpcoming();
    _upcomingClip = id;
    // One native synthesizer and one audio player also serve the natal Film.
    final natal = _prepareFuture;
    final previous = _upcomingPreparation;
    final preparation = _prepareUpcoming(
      id,
      locale,
      text,
      natal,
      previous,
      stopping,
      _readingPreparation,
      filmPreparation,
      autoplay,
    );
    _upcomingPreparation = preparation;
    try {
      await preparation;
    } finally {
      if (identical(_upcomingPreparation, preparation)) {
        _upcomingPreparation = null;
      }
    }
  }

  Future<void> _prepareUpcoming(
    int id,
    String locale,
    String text,
    Future<void>? natal,
    Future<void>? previous,
    Future<void> stopping,
    Future<_ReadingClip?>? readingPreparation,
    Future<void> filmPreparation,
    bool autoplay,
  ) async {
    bool selected() => !_disposed && _appActive && _upcomingClip == id;
    await stopping;
    await previous;
    await natal;
    await readingPreparation;
    await _filling;
    await filmPreparation;
    if (!selected()) return;
    final generation = ++_playbackGeneration;
    bool current() => selected() && generation == _playbackGeneration;
    _playbackClockActive = false;
    _pendingClock = null;
    _upcomingSynthesizing = id;
    File? file;
    try {
      await _player.stop();
      final temporary = await getTemporaryDirectory();
      if (!current()) return;
      file = File(
        '${temporary.path}/astara_upcoming_${DateTime.now().microsecondsSinceEpoch}_$id.wav',
      );
      final voice = _selectedFor(locale);
      final pack = (voice?.usesDevice ?? false) ? null : _voicePackFor(locale);
      final useOnnx =
          pack != null && await pack.isInstalled().catchError((_) => false);
      if (!current()) return;
      final sentences = _upcomingSentences(text);
      if (sentences.length > 1) {
        // Speak the first sentence at once and synthesize the rest while it plays.
        bool alive() => !_disposed && _upcomingClip == id;
        final stream = _ReadingClip(file, {}, sentences: sentences);
        final base = file.path;
        stream.generateNext = () async {
          final index = stream.parts.length;
          final part = File('$base.$index.wav');
          final last = index == sentences.length - 1;
          final result = await _prepareReadingClip(
            text: sentences[index],
            locale: locale,
            useOnnx: useOnnx,
            audioFile: part,
            sampleRate: 44100,
            channels: 1,
            current: alive,
            padEnd: last,
            voice: voice,
          );
          if (result == null || !alive()) {
            await part.delete().catchError((_) => part);
            return;
          }
          stream.add(part, result.plan['speechDuration']!);
          if (last) {
            stream.plan.addAll({
              'speechDuration': stream.speech,
              'duration': stream.starts.last + result.plan['duration']!,
            });
          }
        };
        stream.finish = () async {
          if (alive()) await _sendUpcomingVoice(id, stream.plan.cast());
        };
        await stream.generateNext();
        if (stream.parts.isEmpty || !current()) {
          await stream.removeExcept(null);
          return;
        }
        // Overestimate until the final plan arrives so the clip cannot end early.
        final estimate =
            stream.speech * text.length / sentences.first.length * 1.25;
        await _player.setFilePath(stream.first.path);
        if (!current()) {
          await stream.removeExcept(null);
          return;
        }
        _upcomingStream = stream;
        _playlist = stream;
        _upcomingFile = file;
        _upcomingClock = id;
        await _sendUpcomingVoice(id, {
          'speechDuration': estimate,
          'duration': estimate + _readingGapSeconds,
        });
        if (autoplay && current()) unawaited(_playNarration(generation));
        return;
      }
      final clip = await _prepareReadingClip(
        text: text,
        locale: locale,
        useOnnx: useOnnx,
        audioFile: file,
        sampleRate: 44100,
        channels: 1,
        current: current,
        voice: voice,
      );
      if (clip == null || !current()) return;
      await _player.setFilePath(file.path);
      if (!current()) return;
      _upcomingFile = file;
      _upcomingClock = id;
      await _sendUpcomingVoice(id, clip.plan);
      if (autoplay && current()) unawaited(_playNarration(generation));
    } catch (_) {
      if (current()) await _sendUpcomingVoice(id, null);
    } finally {
      if (_upcomingSynthesizing == id) _upcomingSynthesizing = null;
      if (file != null && _upcomingFile != file) {
        await file.delete().catchError((_) => file!);
      }
    }
  }

  Future<void> _sendUpcomingVoice(int id, Map<String, double>? plan) =>
      runJavaScript(
        'window.AstaraFilm?.receiveUpcomingVoice?.($id, ${jsonEncode(plan)});',
      );

  Future<void> _stopUpcoming() async {
    final id = _upcomingClip;
    if (id == null) return;
    _upcomingClip = null;
    ++_playbackGeneration;
    final file = _upcomingFile;
    _upcomingFile = null;
    final stream = _upcomingStream;
    _upcomingStream = null;
    if (stream != null && _playlist == stream) _playlist = null;
    if (_upcomingClock == id) {
      _playbackClockActive = false;
      _pendingClock = null;
      _upcomingClock = null;
    }
    if (_upcomingSynthesizing == id) {
      await _voice.release().catchError((_) {});
      await _tts.stop();
    }
    if (file != null) {
      await _player.stop();
      await file.delete().catchError((_) => file);
    }
    await stream?.removeExcept(null);
  }

  static List<String> _upcomingSentences(String text) => text
      .split(RegExp(r'(?<=[.!?…])\s+'))
      .map((sentence) => sentence.trim())
      .where((sentence) => sentence.isNotEmpty)
      .toList();

  Future<({Map<String, double> plan, bool usedOnnx})?> _prepareReadingClip({
    required String text,
    required String locale,
    required bool useOnnx,
    required File audioFile,
    required int sampleRate,
    required int channels,
    required bool Function() current,
    double openingDuration = 0,
    double closingDuration = 0,
    double minimumDuration = 0,
    bool padEnd = true,
    bool fallbackToDevice = true,
    FilmReadingVoice? voice,
  }) async {
    final spokenText = _spokenAngles(text, locale);
    PcmAudio? source;
    if (useOnnx) {
      try {
        source = await _voice.synthesize(
          normalizeFilmLocale(locale),
          spokenText,
          speaker: voice?.speaker,
        );
      } catch (_) {
        if (!current()) return null;
        if (!fallbackToDevice) rethrow;
        await _voice.release().catchError((_) {});
      }
    }
    if (!current()) return null;
    final usedOnnx = source != null;
    if (source == null) {
      await _tts.awaitSynthCompletion(true);
      await _setVoice(locale, voice: voice);
      if (!current()) return null;
      final speechPath = Platform.isIOS
          ? '${audioFile.path}.caf'
          : '${audioFile.path}.speech.wav';
      source = await _synthesizeReading(spokenText, File(speechPath));
    }
    if (!current()) return null;
    if (source == null || source.samples.isEmpty) {
      throw StateError('The system voice returned no audio.');
    }
    final speech = _resample(source, sampleRate, channels);
    final speechFrames = speech.length ~/ channels;
    final openingFrames = (openingDuration * sampleRate).round();
    final gapFrames = padEnd
        ? _readingGapFrames(sampleRate, speechFrames, minimumDuration)
        : 0;
    final closingFrames = (closingDuration * sampleRate).round();
    final samples =
        Int16List(
          (openingFrames + speechFrames + gapFrames + closingFrames) * channels,
        )..setRange(
          openingFrames * channels,
          openingFrames * channels + speech.length,
          speech,
        );
    await _writeWav(
      audioFile,
      PcmAudio(samples, sampleRate: sampleRate, channels: channels),
    );
    return (
      usedOnnx: usedOnnx,
      plan: {
        'openingDuration': openingFrames / sampleRate,
        'closingDuration': closingFrames / sampleRate,
        'speechDuration': speechFrames / sampleRate,
        'duration': (speechFrames + gapFrames) / sampleRate,
      },
    );
  }

  // Pad the audio clock when a short reading needs more time on screen.
  static int _readingGapFrames(
    int sampleRate,
    int speechFrames,
    double minimumDuration,
  ) => max(
    (_readingGapSeconds * sampleRate).round(),
    (minimumDuration * sampleRate).ceil() - speechFrames,
  );

  Future<void> _sendClock(Duration position) {
    if (_disposed || !_playbackClockActive) return Future<void>.value();
    _pendingClock = position;
    // A buffered tick can drain without awaiting a WebView call.
    return _clockSend ??= Future<void>.microtask(_drainClockQueue);
  }

  Future<void> _drainClockQueue() async {
    try {
      while (!_disposed && _playbackClockActive && _pendingClock != null) {
        final position = _pendingClock!;
        _pendingClock = null;
        try {
          final event = _player.playbackEvent;
          final state = event.processingState;
          final playlist = _playlist;
          final index = event.currentIndex ?? 0;
          final completed = state == ProcessingState.completed;
          if (_filmPlayback case final film?) {
            if (index >= film.loaded) continue;
            final exhausted = completed && film.first + index + 1 < film.end;
            final buffering =
                _appActive &&
                film.wantsPlay &&
                (exhausted || !completed && state != ProcessingState.ready);
            final playing =
                _appActive &&
                film.wantsPlay &&
                _player.playing &&
                !completed &&
                state == ProcessingState.ready;
            final limit = film.durationAt(index) - (exhausted ? 0.002 : 0);
            final localPosition = completed
                ? _player.duration ?? position
                : _player.position;
            final local = min(
              localPosition.inMicroseconds / Duration.microsecondsPerSecond,
              limit,
            );
            final seconds = film.startAt(index) + max(0, local);
            final extra = buffering ? ', undefined, true' : '';
            await runJavaScript(
              'window.AstaraFilm?.setNarrationClock?.($seconds, $playing, ${_player.speed}, ${completed && !exhausted}$extra);',
            );
            continue;
          }
          if (completed &&
              playlist != null &&
              index < playlist.sentences.length - 1) {
            continue;
          }
          final playing = _appActive && _player.playing && !completed;
          if (playing && state != ProcessingState.ready) continue;
          // A queued position can belong to the preceding WAV even though the
          // current index has advanced. Sample the live player with this index.
          if (playlist != null && index >= playlist.starts.length) continue;
          final localPosition = completed
              ? event.duration ?? event.updatePosition
              : _player.position;
          var local =
              localPosition.inMicroseconds / Duration.microsecondsPerSecond;
          final start = playlist?.starts[index] ?? 0;
          if (playlist != null && index < playlist.sentences.length - 1) {
            final end = index + 1 < playlist.starts.length
                ? playlist.starts[index + 1]
                : playlist.speech;
            local = local.clamp(0, end - start).toDouble();
          }
          final seconds = start + local;
          final sentence = playlist != null
              ? index
              : _activeReading?.sentenceAt(seconds);
          final extra = sentence == null ? '' : ', $sentence';
          final upcoming = _upcomingClock;
          await runJavaScript(
            upcoming == null
                ? 'window.AstaraFilm?.setNarrationClock?.($seconds, $playing, ${_player.speed}, $completed$extra);'
                : 'window.AstaraFilm?.setUpcomingClock?.($upcoming, $seconds, $playing);',
          );
        } catch (_) {
          if (_disposed) return;
        }
      }
    } finally {
      _clockSend = null;
    }
  }

  Future<PcmAudio?> _synthesizeReading(String text, File file) async {
    // Android can report an error callback without completing the method call.
    final failed = Completer<Object?>();
    void onSynthesisError(dynamic _) {
      if (!failed.isCompleted) {
        failed.completeError(
          StateError('The system voice could not synthesize.'),
        );
      }
    }

    _tts.setErrorHandler(onSynthesisError);
    try {
      final result = await Future.any<Object?>([
        _tts.synthesizeToFile(text, file.path, true),
        failed.future,
      ]).timeout(_synthesisTimeout);
      if (result != 1) throw StateError('The system voice declined synthesis.');
      return await VideoFrames.decodeAudio(file.path);
    } finally {
      if (identical(_tts.errorHandler, onSynthesisError)) {
        _tts.errorHandler = null;
      }
      await file.delete().catchError((_) => file);
    }
  }

  Future<void> _writeWav(File file, PcmAudio audio) async {
    final output = await file.open(mode: FileMode.write);
    try {
      await output.writeFrom(
        _wavHeader(
          audio.samples.lengthInBytes,
          audio.sampleRate,
          audio.channels,
        ),
      );
      await output.writeFrom(
        audio.samples.buffer.asUint8List(
          audio.samples.offsetInBytes,
          audio.samples.lengthInBytes,
        ),
      );
    } finally {
      await output.close();
    }
  }

  static Uint8List _wavHeader(int dataLength, int sampleRate, int channels) {
    final header = ByteData(44);
    void ascii(int offset, String value) {
      for (var index = 0; index < value.length; index++) {
        header.setUint8(offset + index, value.codeUnitAt(index));
      }
    }

    ascii(0, 'RIFF');
    header.setUint32(4, 36 + dataLength, Endian.little);
    ascii(8, 'WAVE');
    ascii(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, channels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * channels * 2, Endian.little);
    header.setUint16(32, channels * 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    ascii(36, 'data');
    header.setUint32(40, dataLength, Endian.little);

    return header.buffer.asUint8List();
  }

  Int16List _resample(PcmAudio source, int sampleRate, int channels) {
    if (source.sampleRate == sampleRate && source.channels == channels) {
      return source.samples;
    }
    final sourceFrames = source.samples.length ~/ source.channels;
    final targetFrames = (sourceFrames * sampleRate / source.sampleRate)
        .round();
    final output = Int16List(targetFrames * channels);
    double sampleAt(int frame, int channel) {
      if (source.channels == 1) return source.samples[frame].toDouble();
      if (channels == 1) {
        var sum = 0;
        for (var index = 0; index < source.channels; index++) {
          sum += source.samples[frame * source.channels + index];
        }
        return sum / source.channels;
      }
      return source.samples[frame * source.channels + channel].toDouble();
    }

    for (var frame = 0; frame < targetFrames; frame++) {
      final position = frame * source.sampleRate / sampleRate;
      final first = position.floor().clamp(0, sourceFrames - 1);
      final second = (first + 1).clamp(0, sourceFrames - 1);
      final fraction = position - first;
      for (var channel = 0; channel < channels; channel++) {
        final sample =
            sampleAt(first, channel) * (1 - fraction) +
            sampleAt(second, channel) * fraction;
        output[frame * channels + channel] = sample.round().clamp(
          -32768,
          32767,
        );
      }
    }
    return output;
  }

  String _plainText(String markdown) => markdown
      .replaceAll(RegExp(r'```[\s\S]*?```'), ' ')
      .replaceAll(RegExp(r'!\[([^\]]*)\]\([^)]+\)'), r'$1')
      .replaceAll(RegExp(r'\[([^\]]+)\]\([^)]+\)'), r'$1')
      .replaceAll(RegExp(r'(^|\s)[#>*_~`]+'), ' ')
      .replaceAll(RegExp(r'[*_~`]+'), '')
      .replaceAll(RegExp(r'(^|\n)\s*(?:[-+*]|\d+[.)])\s+'), r'$1')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  String _spokenAngles(String text, String locale) {
    final language = supportedFilmLocale(locale);
    if (language != 'vi' && language != 'en') return text;
    return text.replaceAllMapped(_degreeNotation, (match) {
      final degree = match[1]!;
      final minutes = int.tryParse(match[2] ?? '');
      if (language == 'vi') {
        return '$degree độ${minutes == null ? '' : ' $minutes phút'}';
      }
      final value = degree.replaceAll(',', '.');
      final degreeUnit = num.parse(value) == 1 ? 'degree' : 'degrees';
      final minuteUnit = minutes == 1 ? 'minute' : 'minutes';
      return '$value $degreeUnit${minutes == null ? '' : ' $minutes $minuteUnit'}';
    });
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _discardFilmStream();
    _voicePackDownload?.cancel();
    unawaited(_voice.release().catchError((_) {}));
    _previewGeneration++;
    _playbackClockActive = false;
    _playbackGeneration++;
    _pendingClock = null;
    await _indexSubscription.cancel();
    await _positionSubscription?.cancel();
    await _playerStateSubscription?.cancel();
    await _clockSend;
    await _stopUpcoming();
    await _player.dispose();
    await _previewPlayer?.dispose();
    await _tts.stop();
    await _readingPreparation;
    await _filling;
    await _filmFilling;
    await _filmAppending;
    await _workDirectory
        ?.delete(recursive: true)
        .catchError((_) => _workDirectory!);
    preparationProgress.dispose();
  }
}
