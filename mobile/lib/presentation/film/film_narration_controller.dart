import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max;
import 'dart:typed_data';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_frames/video_frames.dart';

import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/domain/film/film_locale.dart';
import 'package:astara/presentation/film/film_onnx_voice.dart';

/// Owns Film narration audio and synchronized TTS playback.
final class FilmNarrationController {
  FilmNarrationController({
    required this.runJavaScript,
    required this._voicePackFor,
  }) : _voice = FilmOnnxVoice(runJavaScript) {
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

  final Future<void> Function(String script) runJavaScript;
  final FilmVoicePackStore? Function(String locale) _voicePackFor;
  final FilmOnnxVoice _voice;
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer(handleAudioSessionActivation: false);

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  Future<void>? _prepareFuture;
  Map<String, dynamic>? _prepareMessage;
  String? _onnxLocale;
  AudioPlayer? _previewPlayer;
  int _previewGeneration = 0;
  Directory? _workDirectory;
  PcmAudio? _audio;
  bool _prepared = false;
  bool _disposed = false;
  bool _appActive = true;
  int _playbackGeneration = 0;
  String? _narrationAudioPath;
  bool _playbackClockActive = false;
  Duration? _pendingClock;
  Future<void>? _clockSend;
  Map<String, ({String text, String locale, double minimumDuration})>
  _readingDetails = {};
  String? _chartKey;
  String? _filmId;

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
        if (!_appActive) return;
        final generation = ++_playbackGeneration;
        _playbackClockActive = false;
        _pendingClock = null;
        await _player.pause();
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
      case 'narration.play':
        if (!_prepared || !_appActive) return;
        final generation = ++_playbackGeneration;
        _playbackClockActive = false;
        _pendingClock = null;
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        await _player.seek(Duration(microseconds: (seconds * 1000000).round()));
        await _playNarration(generation);
      case 'narration.playFilm':
        if (message['filmId'] != _filmId) return;
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        await _playFilm(
          seconds,
          clipStart: (message['clipStart'] as num?)?.toDouble(),
          clipEnd: (message['clipEnd'] as num?)?.toDouble(),
        );
      case 'narration.playReading':
        if (message['filmId'] != _filmId) return;
        await _startSingleReadingPlayback(
          readingId: message['readingId'] as String? ?? '',
          openingDuration:
              (message['openingDuration'] as num?)?.toDouble() ?? 0,
          closingDuration:
              (message['closingDuration'] as num?)?.toDouble() ?? 0,
        );
      case 'narration.seek':
        if (!_prepared) return;
        _playbackGeneration++;
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        await _player.pause();
        await _player.seek(Duration(microseconds: (seconds * 1000000).round()));
        await _sendClock(_player.position);
      case 'narration.rate':
        final rate = (message['rate'] as num?)?.toDouble();
        if (rate != null && rate.isFinite && rate >= 0.85 && rate <= 1.2) {
          await _player.setSpeed(rate);
          await _sendClock(_player.position);
        }
      case 'narration.pause':
        _playbackGeneration++;
        await _player.pause();
        await _sendClock(_player.position);
      case 'narration.stop':
        _playbackClockActive = false;
        _playbackGeneration++;
        await _player.pause();
      case 'narration.active':
        _appActive = message['active'] == true;
        if (!_appActive) {
          _playbackGeneration++;
          await stopVoicePreview();
          await _player.pause();
          await _sendClock(_player.position);
          if (_prepared || _prepareMessage == null) {
            await _voice.release().catchError((_) {});
          }
        }
    }
  }

  /// Invalidates queued speech when Film receives a different chart.
  Future<void> clear() async {
    _prepareMessage = null;
    _chartKey = null;
    _filmId = null;
    _prepared = false;
    _onnxLocale = null;
    _playbackClockActive = false;
    _pendingClock = null;
    _playbackGeneration++;
    final release = _voice.release().catchError((_) {});
    await stopVoicePreview();
    await _player.pause();
    await release;
  }

  Future<void> _queuePreparation(
    Map<String, dynamic> message,
    String chartKey,
    String filmId,
  ) {
    _prepareMessage = message;
    _chartKey = chartKey;
    _filmId = filmId;
    final preparation = _replaceNarration(message, chartKey, _prepareFuture);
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
    // Let in-flight synthesis finish before replacing a timeline for the same ID.
    await _prepareFuture;
    if (_disposed || !identical(message, _prepareMessage)) return;
    _prepared = false;
    try {
      await runJavaScript('window.AstaraFilm?.resetNarrationForVoice?.();');
    } catch (_) {
      if (_disposed || !identical(message, _prepareMessage)) return;
      rethrow;
    }
    if (_disposed || !identical(message, _prepareMessage)) return;
    await _queuePreparation(message, filmId, filmId);
  }

  Future<void> playVoicePreview(String locale, String sample) async {
    if (_disposed || !_appActive) return;
    final generation = ++_previewGeneration;
    final speech = await _voice.synthesize(locale, sample);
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

  Future<void> releaseVoice() => _voice.release();

  Future<void> _replaceNarration(
    Map<String, dynamic> message,
    String chartKey,
    Future<void>? previousPreparation,
  ) async {
    await previousPreparation;
    if (_disposed || chartKey != _chartKey) return;
    await _player.stop();
    _prepared = false;
    _audio = null;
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
    await _prepare(message, chartKey);
  }

  Future<void> _prepare(Map<String, dynamic> message, String chartKey) async {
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
            locale: reading['locale'] as String? ?? 'en',
            minimumDuration:
                (reading['minimumDuration'] as num?)?.toDouble() ?? 0,
          ),
      };

      final temporaryDirectory = await getTemporaryDirectory();
      final workDirectory = Directory(
        '${temporaryDirectory.path}/astara_film_${DateTime.now().microsecondsSinceEpoch}',
      );
      await workDirectory.create(recursive: true);
      _workDirectory = workDirectory;

      final locale = message['locale'] as String? ?? 'en';
      final voiceLocale = supportedFilmLocale(locale);
      final pack = voiceLocale == null ? null : _voicePackFor(voiceLocale);
      if (pack != null &&
          await pack.isInstalled().catchError((_) => false) &&
          !_disposed &&
          chartKey == _chartKey) {
        try {
          await _buildNarration(
            message,
            chartKey,
            workDirectory,
            readings,
            pack: pack,
          );
          return;
        } catch (_) {
          if (_disposed || chartKey != _chartKey) return;
          await _voice.release().catchError((_) {});
        }
      }
      if (_disposed || chartKey != _chartKey) return;
      await _tts.awaitSynthCompletion(true);
      await _setVoice(locale);
      await _buildNarration(message, chartKey, workDirectory, readings);
    } catch (_) {
      if (_disposed || chartKey != _chartKey) return;
      await _reportNarrationError();
    }
  }

  Future<void> _buildNarration(
    Map<String, dynamic> message,
    String chartKey,
    Directory workDirectory,
    List<Map<String, dynamic>> readings, {
    FilmVoicePackStore? pack,
  }) async {
    final segments = <Map<String, Object>>[];
    final audioParts = <Int16List>[];
    const sampleRate = 44100;
    const channels = 1;
    final openingSeconds =
        (message['openingDuration'] as num?)?.toDouble() ?? _openingSeconds;
    final closingSeconds =
        (message['closingDuration'] as num?)?.toDouble() ?? _closingSeconds;
    final openingFrames = (openingSeconds * sampleRate).round();
    var audioFrames = openingFrames;
    audioParts.add(Int16List(openingFrames));

    for (var index = 0; index < readings.length; index++) {
      if (_disposed || chartKey != _chartKey) return;
      final reading = readings[index];
      final id = reading['id'] as String;
      final text = reading['text'] as String? ?? '';
      if (text.isEmpty) continue;

      final extension = Platform.isIOS ? 'caf' : 'wav';
      final synthesized = File(
        '${workDirectory.path}/speech_$index.$extension',
      );
      final source = pack == null
          ? await _synthesizeReading(text, synthesized)
          : await _voice.synthesize(pack.locale, text);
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
    if (_disposed || chartKey != _chartKey) return;
    final closingFrames = (closingSeconds * sampleRate).round();
    audioParts.add(Int16List(closingFrames * channels));
    audioFrames += closingFrames;
    final samples = Int16List(audioFrames * channels);
    var offset = 0;
    for (final part in audioParts) {
      samples.setRange(offset, offset + part.length, part);
      offset += part.length;
    }
    _audio = PcmAudio(samples, sampleRate: sampleRate, channels: channels);

    final audioFile = File('${workDirectory.path}/film_narration.wav');
    await _writeWav(audioFile, _audio!);
    final preparedOpeningDuration = openingFrames / sampleRate;
    await _player.setFilePath(
      audioFile.path,
      initialPosition: Duration(
        microseconds: (preparedOpeningDuration * Duration.microsecondsPerSecond)
            .round(),
      ),
    );
    _narrationAudioPath = audioFile.path;
    if (_disposed || chartKey != _chartKey) return;
    _prepared = true;
    _onnxLocale = pack?.locale;
    if (pack != null && !_appActive) {
      unawaited(_voice.release().catchError((_) {}));
    }

    final preparedClosingDuration = closingFrames / sampleRate;
    final plan = <String, Object>{
      'filmId': ?_filmId,
      if (pack != null) 'voiceEngine': pack.engine,
      'openingDuration': preparedOpeningDuration,
      'closingDuration': preparedClosingDuration,
      'totalDuration': _audio!.duration.inMicroseconds / 1000000,
      'segments': segments,
    };
    await runJavaScript(
      'window.AstaraFilm?.setNarrationPlan?.(${jsonEncode(plan)});',
    );
  }

  Future<void> _setVoice(String locale) async {
    if (await _tts
            .setLanguage(filmVoiceLocale(locale))
            .timeout(_synthesisTimeout) !=
        1) {
      throw StateError('The Film narration language is unavailable.');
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
      final playback = _player.play();
      _playbackClockActive = true;
      await playback;
      if (generation == _playbackGeneration) await _sendClock(_player.position);
    } catch (_) {
      if (_disposed || generation != _playbackGeneration) return;
      _playbackClockActive = false;
      await _reportNarrationError();
    }
  }

  Future<void> _playFilm(
    double seconds, {
    double? clipStart,
    double? clipEnd,
  }) async {
    final audioPath = _narrationAudioPath;
    if (!_prepared || audioPath == null || _disposed || !_appActive) return;
    final generation = ++_playbackGeneration;
    _playbackClockActive = false;
    _pendingClock = null;
    try {
      await _player.pause();
      if (_disposed || generation != _playbackGeneration) return;
      final uri = Uri.file(audioPath);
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

  Future<void> _startSingleReadingPlayback({
    required String readingId,
    required double openingDuration,
    required double closingDuration,
  }) async {
    if (!_prepared || _disposed || !_appActive) return;
    final reading = _readingDetails[readingId];
    final audio = _audio;
    final workDirectory = _workDirectory;
    if (reading == null || audio == null || workDirectory == null) return;
    final generation = ++_playbackGeneration;
    _playbackClockActive = false;
    _pendingClock = null;
    await _player.stop();
    await _tts.stop();
    if (_disposed || generation != _playbackGeneration) return;

    final text = _plainText(reading.text);
    final extension = Platform.isIOS ? 'caf' : 'wav';
    final speechFile = File(
      '${workDirectory.path}/reading_$generation.$extension',
    );
    PcmAudio? source;
    try {
      final locale = _onnxLocale;
      if (locale != null && supportedFilmLocale(reading.locale) == locale) {
        try {
          source = await _voice.synthesize(locale, text);
        } catch (_) {
          if (_disposed || generation != _playbackGeneration) return;
          await _voice.release().catchError((_) {});
        }
      }
      if (source == null) {
        await _tts.awaitSynthCompletion(true);
        await _setVoice(reading.locale);
        source = await _synthesizeReading(text, speechFile);
      }
      if (source == null || source.samples.isEmpty) {
        throw StateError('The system voice returned no audio.');
      }
    } catch (_) {
      if (!_disposed && generation == _playbackGeneration) {
        await _reportNarrationError();
      }
      return;
    }
    if (_disposed || generation != _playbackGeneration) return;
    final speech = _resample(source, audio.sampleRate, audio.channels);

    final channels = audio.channels;
    final sampleRate = audio.sampleRate;
    final speechFrames = speech.length ~/ channels;
    final openingFrames = (openingDuration * sampleRate).round() * channels;
    final gapFrames = _readingGapFrames(
      sampleRate,
      speechFrames,
      reading.minimumDuration,
    );
    final closingFrames = (closingDuration * sampleRate).round() * channels;
    final samples = Int16List(
      openingFrames + speech.length + gapFrames * channels + closingFrames,
    )..setRange(openingFrames, openingFrames + speech.length, speech);
    final clipAudio = PcmAudio(
      samples,
      sampleRate: sampleRate,
      channels: channels,
    );
    final audioFile = File('${workDirectory.path}/reading_$generation.wav');
    await _writeWav(audioFile, clipAudio);
    await _player.setFilePath(audioFile.path);
    if (_disposed || generation != _playbackGeneration) return;

    final plan = {
      'filmId': _filmId,
      'readingId': readingId,
      'openingDuration': openingFrames / channels / sampleRate,
      'closingDuration': closingFrames / channels / sampleRate,
      'speechDuration': speechFrames / sampleRate,
      'duration': (speechFrames + gapFrames) / sampleRate,
    };
    await runJavaScript(
      'window.AstaraFilm?.setSingleNarrationPlan?.(${jsonEncode(plan)});',
    );
    if (_disposed || generation != _playbackGeneration) return;
    await _playNarration(generation);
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
          final state = _player.processingState;
          final playing =
              _appActive &&
              _player.playing &&
              state != ProcessingState.completed;
          if (playing && state != ProcessingState.ready) continue;
          await runJavaScript(
            'window.AstaraFilm?.setNarrationClock?.(${position.inMicroseconds / 1000000}, $playing, ${_player.speed});',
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
    final dataLength = audio.samples.lengthInBytes;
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
    header.setUint16(22, audio.channels, Endian.little);
    header.setUint32(24, audio.sampleRate, Endian.little);
    header.setUint32(28, audio.sampleRate * audio.channels * 2, Endian.little);
    header.setUint16(32, audio.channels * 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    ascii(36, 'data');
    header.setUint32(40, dataLength, Endian.little);

    final output = await file.open(mode: FileMode.write);
    try {
      await output.writeFrom(header.buffer.asUint8List());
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

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    unawaited(_voice.release().catchError((_) {}));
    _previewGeneration++;
    _playbackClockActive = false;
    _playbackGeneration++;
    _pendingClock = null;
    await _positionSubscription?.cancel();
    await _playerStateSubscription?.cancel();
    await _clockSend;
    await _player.dispose();
    await _previewPlayer?.dispose();
    await _tts.stop();
    await _workDirectory
        ?.delete(recursive: true)
        .catchError((_) => _workDirectory!);
  }
}
