import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_frames/video_frames.dart';

import 'package:astara/core/storage/film_opening_state.dart';
import 'film_asset_server.dart';

final class _FilmReadingData {
  const _FilmReadingData({required this.label, required this.text});

  final String label;
  final String text;
}

/// Owns Film narration audio and its native MP4 export pipeline.
final class FilmNarrationExport {
  FilmNarrationExport({
    required this.assetServer,
    required this.baseUri,
    required this.runJavaScript,
  }) {
    _positionSubscription = _player
        .createPositionStream(
          steps: 3000,
          minPeriod: const Duration(milliseconds: 120),
        )
        .listen((position) {
          unawaited(_sendClock(position));
        });
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        unawaited(_sendClock(_player.duration ?? _player.position));
      }
    });
  }

  static const _openingSeconds = 596 / 24;
  static const _closingSeconds = 209 / 24;
  static const _readingGapSeconds = 1.25;
  static const _frameRate = 24.0;
  static const _width = 1080;
  static const _height = 1920;

  final FilmAssetServer assetServer;
  final Uri baseUri;
  final Future<void> Function(String script) runJavaScript;
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static const _notificationChannel = AndroidNotificationChannel(
    'film_exports',
    'Film exports',
    description: 'Updates when an exported Film is saved.',
  );

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  Future<void>? _prepareFuture;
  Future<void>? _notificationsInitialization;
  Directory? _workDirectory;
  PcmAudio? _audio;
  VideoWriter? _writer;
  File? _videoFile;
  Future<void> _frameWrites = Future<void>.value();
  int _nextFrame = 0;
  int _totalFrames = 0;
  bool _prepared = false;
  bool _disposed = false;
  bool _appActive = true;
  bool _resumePlayback = false;
  bool _exportActive = false;
  bool _canNotify = false;
  Duration _resumePosition = Duration.zero;
  int _exportGeneration = 0;
  int _playbackGeneration = 0;
  Int16List? _overviewSpeech;
  String? _narrationAudioPath;
  bool _playbackClockActive = false;
  Duration? _pendingClock;
  Future<void>? _clockSend;
  Map<String, _FilmReadingData> _exportReadings = {};
  String? _exportReadingTitle;
  String? _chartKey;

  Future<void> handleWebMessage(Map<String, dynamic> message) async {
    if (_disposed) return;
    switch (message['type']) {
      case 'narration.prepare':
        final chartKey = message['chartKey'] as String? ?? '';
        if (chartKey == _chartKey) {
          await _prepareFuture;
          return;
        }
        _chartKey = chartKey;
        final previousPreparation = _prepareFuture;
        final preparation = _replaceNarration(
          message,
          chartKey,
          previousPreparation,
        );
        _prepareFuture = preparation;
        await preparation;
      case 'narration.play':
        if (!_prepared) return;
        _playbackClockActive = true;
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        await _player.seek(Duration(microseconds: (seconds * 1000000).round()));
        if (_appActive) {
          await _player.play();
          await _sendClock(_player.position);
        }
      case 'narration.playFilm':
        final seconds = (message['seconds'] as num?)?.toDouble() ?? 0;
        await _playFilm(seconds);
      case 'narration.playReading':
        await _startSingleReadingPlayback(
          readingId: message['readingId'] as String? ?? '',
          openingDuration:
              (message['openingDuration'] as num?)?.toDouble() ?? 0,
          closingDuration:
              (message['closingDuration'] as num?)?.toDouble() ?? 0,
        );
      case 'narration.pause':
        await _player.pause();
        await _sendClock(_player.position);
      case 'narration.stop':
        _playbackClockActive = false;
        _playbackGeneration++;
        await _player.pause();
      case 'narration.initialOverviewPlayed':
        try {
          await FilmOpeningState.markInitialOverviewPlayed();
        } catch (_) {
          // A preference write failure must not interrupt Film playback.
        }
      case 'narration.active':
        _appActive = message['active'] == true;
        if (!_appActive) {
          await _player.pause();
          await _sendClock(_player.position);
        }
      case 'export.request':
        await _startExport(
          message['readingId'] as String? ?? '',
          openingDuration:
              (message['openingDuration'] as num?)?.toDouble() ?? 0,
          closingDuration:
              (message['closingDuration'] as num?)?.toDouble() ?? 0,
        );
      case 'export.captureReady':
        // The WebView has remounted its WebGL canvas for frame capture.
        break;
      case 'export.progress':
        break;
      case 'export.complete':
        await _finishExport();
      case 'export.cancel':
      case 'export.failed':
        await _cancelExport(
          message['type'] == 'export.failed'
              ? (message['message'] as String? ?? 'Video export failed.')
              : null,
        );
    }
  }

  Future<void> _replaceNarration(
    Map<String, dynamic> message,
    String chartKey,
    Future<void>? previousPreparation,
  ) async {
    await previousPreparation;
    if (_disposed || chartKey != _chartKey) return;
    if (_exportActive) {
      await _cancelExport(null, resumePlayback: false);
    }
    await _player.stop();
    _prepared = false;
    _audio = null;
    _overviewSpeech = null;
    _narrationAudioPath = null;
    _playbackClockActive = false;
    _playbackGeneration++;
    _exportReadings = {};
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
      final exportReadings = (message['exportReadings'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      _exportReadings = {
        for (final reading in exportReadings)
          reading['id'] as String: _FilmReadingData(
            label: reading['label'] as String? ?? '',
            text: reading['text'] as String? ?? '',
          ),
      };

      final temporaryDirectory = await getTemporaryDirectory();
      final workDirectory = Directory(
        '${temporaryDirectory.path}/astara_film_${DateTime.now().microsecondsSinceEpoch}',
      );
      await workDirectory.create(recursive: true);
      _workDirectory = workDirectory;

      if (Platform.isIOS) await _tts.setSharedInstance(true);
      await _tts.awaitSynthCompletion(true);
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);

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
        final reading = readings[index];
        final id = reading['id'] as String;
        final text = _plainText(reading['text'] as String? ?? '');
        if (text.isEmpty) continue;

        final extension = Platform.isIOS ? 'caf' : 'wav';
        final synthesized = File(
          '${workDirectory.path}/speech_$index.$extension',
        );
        await _tts.synthesizeToFile(text, synthesized.path, true);
        final source = await VideoFrames.decodeAudio(synthesized.path);
        await synthesized.delete().catchError((_) => synthesized);
        if (source == null || source.samples.isEmpty) {
          throw StateError('The system voice returned no audio.');
        }
        final speech = _resample(source, sampleRate, channels);
        if (id == 'overview') _overviewSpeech = speech;
        final speechFrames = speech.length;
        final start = audioFrames / sampleRate;
        final gapFrames = (_readingGapSeconds * sampleRate).round();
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

      if (segments.isEmpty) {
        throw StateError(
          'The system voice did not produce any Film narration.',
        );
      }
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
      await _player.setFilePath(audioFile.path);
      _narrationAudioPath = audioFile.path;
      if (_disposed || chartKey != _chartKey) return;
      _prepared = true;

      final preparedOpeningDuration = openingFrames / sampleRate;
      final preparedClosingDuration = closingFrames / sampleRate;
      final plan = <String, Object>{
        'openingDuration': preparedOpeningDuration,
        'closingDuration': preparedClosingDuration,
        'totalDuration': _audio!.duration.inMicroseconds / 1000000,
        'segments': segments,
      };
      final playInitialOverview =
          !await FilmOpeningState.hasPlayedInitialOverview();
      await runJavaScript(
        'window.AstaraFilm?.setNarrationPlan?.(${jsonEncode(plan)}, $playInitialOverview);',
      );
    } catch (_) {
      if (_disposed || chartKey != _chartKey) return;
      final playInitialOverview =
          !await FilmOpeningState.hasPlayedInitialOverview();
      await runJavaScript(
        'window.AstaraFilm?.setNarrationError?.("Voice generation is unavailable on this device.", $playInitialOverview);',
      );
    }
  }

  Future<void> _playFilm(double seconds) async {
    final audioPath = _narrationAudioPath;
    if (!_prepared || audioPath == null || _disposed) return;
    final generation = ++_playbackGeneration;
    _playbackClockActive = false;
    _pendingClock = null;
    await _player.stop();
    await _tts.stop();
    if (_disposed || generation != _playbackGeneration) return;
    await _player.setFilePath(audioPath);
    await _player.seek(Duration(microseconds: (seconds * 1000000).round()));
    if (_disposed || generation != _playbackGeneration) return;
    _playbackClockActive = true;
    if (_appActive) await _player.play();
    await _sendClock(_player.position);
  }

  Future<void> _startSingleReadingPlayback({
    required String readingId,
    required double openingDuration,
    required double closingDuration,
  }) async {
    if (!_prepared || _exportActive || _disposed) return;
    final reading = _exportReadings[readingId];
    final audio = _audio;
    final workDirectory = _workDirectory;
    if (reading == null || audio == null || workDirectory == null) return;
    final generation = ++_playbackGeneration;
    _playbackClockActive = false;
    _pendingClock = null;
    await _player.stop();
    await _tts.stop();
    if (_disposed || generation != _playbackGeneration) return;

    var speech = readingId == 'overview' ? _overviewSpeech : null;
    if (speech == null) {
      final text = _plainText(reading.text);
      if (text.isEmpty) return;
      final extension = Platform.isIOS ? 'caf' : 'wav';
      final speechFile = File(
        '${workDirectory.path}/reading_$generation.$extension',
      );
      PcmAudio? source;
      try {
        await _tts.synthesizeToFile(text, speechFile.path, true);
        if (_disposed || generation != _playbackGeneration) return;
        source = await VideoFrames.decodeAudio(speechFile.path);
      } finally {
        await speechFile.delete().catchError((_) => speechFile);
      }
      if (source == null || source.samples.isEmpty) return;
      speech = _resample(source, audio.sampleRate, audio.channels);
    }
    if (_disposed || generation != _playbackGeneration) return;

    final channels = audio.channels;
    final sampleRate = audio.sampleRate;
    final openingFrames = (openingDuration * sampleRate).round() * channels;
    final gapFrames = (_readingGapSeconds * sampleRate).round() * channels;
    final closingFrames = (closingDuration * sampleRate).round() * channels;
    final samples = Int16List(
      openingFrames + speech.length + gapFrames + closingFrames,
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

    final speechFrames = speech.length ~/ channels;
    final plan = {
      'readingId': readingId,
      'openingDuration': openingFrames / channels / sampleRate,
      'closingDuration': closingFrames / channels / sampleRate,
      'speechDuration': speechFrames / sampleRate,
      'duration': (speechFrames + gapFrames ~/ channels) / sampleRate,
    };
    await runJavaScript(
      'window.AstaraFilm?.setSingleNarrationPlan?.(${jsonEncode(plan)});',
    );
    if (_disposed || generation != _playbackGeneration) return;
    _playbackClockActive = true;
    if (_appActive) await _player.play();
    await _sendClock(_player.position);
  }

  Future<void> _sendClock(Duration position) {
    if (_disposed || !_playbackClockActive) return Future<void>.value();
    _pendingClock = position;
    final inFlight = _clockSend;
    if (inFlight != null) return inFlight;
    final sending = _drainClockQueue();
    _clockSend = sending;
    return sending;
  }

  Future<void> _drainClockQueue() async {
    try {
      while (!_disposed && _playbackClockActive && _pendingClock != null) {
        final position = _pendingClock!;
        _pendingClock = null;
        try {
          await runJavaScript(
            'window.AstaraFilm?.setNarrationClock?.(${position.inMicroseconds / 1000000}, ${_player.playing && _appActive});',
          );
        } catch (_) {
          if (_disposed) return;
        }
      }
    } finally {
      _clockSend = null;
    }
  }

  Future<void> _startExport(
    String readingId, {
    required double openingDuration,
    required double closingDuration,
  }) async {
    if (!_prepared || _audio == null || _exportActive || _disposed) return;
    final reading = _exportReadings[readingId];
    if (reading == null) {
      await runJavaScript(
        'window.AstaraFilm?.setExportError?.("This reading is not available for export.");',
      );
      return;
    }
    _exportActive = true;
    final generation = ++_exportGeneration;
    _exportReadingTitle = reading.label;
    try {
      _resumePosition = _player.position;
      _resumePlayback = _player.playing;
      await _player.pause();
      await _sendClock(_resumePosition);
      if (!_isCurrentExport(generation)) return;
      if (!await Gal.requestPermission()) {
        await _cancelExport('Allow Photos access to save this video.');
        return;
      }
      await _requestNotificationPermission();
      if (!_isCurrentExport(generation)) return;

      final text = _plainText(reading.text);
      if (text.isEmpty) throw StateError('The selected reading has no text.');
      final extension = Platform.isIOS ? 'caf' : 'wav';
      final speechFile = File(
        '${_workDirectory!.path}/export_speech.$extension',
      );
      PcmAudio? source;
      try {
        await _tts.synthesizeToFile(text, speechFile.path, true);
        if (!_isCurrentExport(generation)) return;
        source = await VideoFrames.decodeAudio(speechFile.path);
      } finally {
        await speechFile.delete().catchError((_) => speechFile);
      }
      if (!_isCurrentExport(generation)) return;
      if (source == null || source.samples.isEmpty) {
        throw StateError('The system voice returned no audio.');
      }
      final speech = _resample(source, _audio!.sampleRate, _audio!.channels);
      final speechFrames = speech.length ~/ _audio!.channels;
      final speechDuration = speechFrames / _audio!.sampleRate;
      final gapFrames = (_readingGapSeconds * _audio!.sampleRate).round();
      final includeBookends = readingId == 'overview';
      final openingFrames =
          ((includeBookends ? openingDuration : 0) * _audio!.sampleRate)
              .round() *
          _audio!.channels;
      final closingFrames =
          ((includeBookends ? closingDuration : 0) * _audio!.sampleRate)
              .round() *
          _audio!.channels;
      final readingDuration = (speechFrames + gapFrames) / _audio!.sampleRate;
      final clipSamples = Int16List(
        openingFrames +
            speech.length +
            gapFrames * _audio!.channels +
            closingFrames,
      )..setRange(openingFrames, openingFrames + speech.length, speech);
      final clipAudio = PcmAudio(
        clipSamples,
        sampleRate: _audio!.sampleRate,
        channels: _audio!.channels,
      );
      final durationSeconds = clipAudio.duration.inMicroseconds / 1000000;
      final token = List<int>.generate(
        24,
        (_) => Random.secure().nextInt(256),
      ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
      final temporaryDirectory = await getTemporaryDirectory();
      final videoFile = File(
        '${temporaryDirectory.path}/astara_film_${DateTime.now().microsecondsSinceEpoch}.mp4',
      );
      final writer = await VideoWriter.create(
        videoFile.path,
        width: _width,
        height: _height,
        frameRate: _frameRate,
        audio: clipAudio,
      );
      if (!_isCurrentExport(generation)) {
        await writer.cancel();
        await videoFile.delete().catchError((_) => videoFile);
        return;
      }
      _writer = writer;
      _videoFile = videoFile;
      _nextFrame = 0;
      _frameWrites = Future<void>.value();
      _totalFrames = (durationSeconds * _frameRate).ceil();
      assetServer.beginExport(token, _addFrame);
      final config = <String, Object>{
        'token': token,
        'readingId': readingId,
        'totalFrames': _totalFrames,
        'durationSeconds': durationSeconds,
        'speechDuration': speechDuration,
        'readingDuration': readingDuration,
        'openingDuration':
            openingFrames / _audio!.channels / _audio!.sampleRate,
        'closingDuration':
            closingFrames / _audio!.channels / _audio!.sampleRate,
        'fps': _frameRate,
        'width': _width,
        'height': _height,
        'origin': baseUri.origin,
      };
      await runJavaScript(
        'window.AstaraFilm?.startExport?.(${jsonEncode(config)});',
      );
    } catch (_) {
      if (_isCurrentExport(generation)) {
        await _cancelExport(
          'Could not prepare the selected reading for export.',
        );
      }
    }
  }

  bool _isCurrentExport(int generation) =>
      _exportActive && generation == _exportGeneration && !_disposed;

  Future<void> _addFrame(Uint8List jpeg, int index) {
    final write = _frameWrites.then((_) async {
      final writer = _writer;
      if (writer == null || index != _nextFrame) {
        throw StateError('Unexpected Film frame order.');
      }
      final decoded = img.decodeImage(jpeg);
      if (decoded == null ||
          decoded.width != _width ||
          decoded.height != _height) {
        throw StateError('Film frame has an unexpected size.');
      }
      final rgba = decoded.getBytes(order: img.ChannelOrder.rgba);
      await writer.addFrame(
        rgba,
        Duration(
          microseconds: (index * Duration.microsecondsPerSecond / _frameRate)
              .round(),
        ),
      );
      _nextFrame++;
    });
    _frameWrites = write;
    return write;
  }

  Future<void> _finishExport() async {
    final writer = _writer;
    final videoFile = _videoFile;
    if (writer == null || videoFile == null) return;
    try {
      await _frameWrites;
      if (_nextFrame != _totalFrames) {
        throw StateError('Film export ended before all frames were written.');
      }
      await writer.finish();
      _writer = null;
      assetServer.endExport();
      await Gal.putVideo(videoFile.path);
      await _showSavedNotification(_exportReadingTitle ?? 'Your Film');
      await runJavaScript('window.AstaraFilm?.finishExport?.();');
      _videoFile = null;
      await videoFile.delete().catchError((_) => videoFile);
      _exportActive = false;
      _exportGeneration++;
      _exportReadingTitle = null;
      await _restorePlayback();
    } catch (_) {
      await _cancelExport('Could not save the video to Photos.');
    }
  }

  Future<void> _cancelExport(
    String? error, {
    bool resumePlayback = true,
  }) async {
    if (!_exportActive) return;
    _exportActive = false;
    _exportGeneration++;
    assetServer.endExport();
    try {
      if (!_disposed) {
        await runJavaScript('window.AstaraFilm?.cancelExport?.();');
      }
    } catch (_) {
      // The WebView can already be closing during cancellation.
    }
    try {
      await _tts.stop();
    } catch (_) {
      // TTS may already have completed or been disposed.
    }
    try {
      await _frameWrites;
    } catch (_) {
      // A failed frame write is expected on cancellation.
    }
    final writer = _writer;
    _writer = null;
    if (writer != null) await writer.cancel();
    final videoFile = _videoFile;
    _videoFile = null;
    if (videoFile != null) {
      await videoFile.delete().catchError((_) => videoFile);
    }
    _exportReadingTitle = null;
    if (error != null && !_disposed) {
      await runJavaScript(
        'window.AstaraFilm?.setExportError?.(${jsonEncode(error)});',
      );
    }
    if (!resumePlayback) _resumePlayback = false;
    if (_disposed) {
      await _player.pause();
    } else {
      await _restorePlayback();
    }
  }

  Future<void> _restorePlayback() async {
    await _player.seek(_resumePosition);
    if (_resumePlayback && _appActive) await _player.play();
    await _sendClock(_player.position);
    _resumePlayback = false;
  }

  Future<void> _requestNotificationPermission() async {
    try {
      _notificationsInitialization ??= _notifications
          .initialize(
            const InitializationSettings(
              android: AndroidInitializationSettings('@mipmap/launcher_icon'),
              iOS: DarwinInitializationSettings(
                requestAlertPermission: false,
                requestBadgePermission: false,
                requestSoundPermission: false,
              ),
            ),
          )
          .then<void>((_) {});
      await _notificationsInitialization;

      if (Platform.isIOS) {
        final result = await _notifications
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true);
        _canNotify = result != false;
      } else if (Platform.isAndroid) {
        final android = _notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final result = await android?.requestNotificationsPermission();
        await android?.createNotificationChannel(_notificationChannel);
        _canNotify = result != false;
      }
    } catch (_) {
      _canNotify = false;
    }
  }

  Future<void> _showSavedNotification(String readingTitle) async {
    if (!_canNotify) return;
    try {
      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch.remainder(0x7fffffff),
        'Film video saved',
        '$readingTitle is ready in Photos.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'film_exports',
            'Film exports',
            channelDescription: 'Updates when an exported Film is saved.',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
          ),
        ),
      );
    } catch (_) {
      // Saving the video is successful even if the OS cannot show a notice.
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
    _playbackClockActive = false;
    _playbackGeneration++;
    _pendingClock = null;
    await _positionSubscription?.cancel();
    await _playerStateSubscription?.cancel();
    await _cancelExport(null, resumePlayback: false);
    await _clockSend;
    await _player.dispose();
    await _tts.stop();
    await _workDirectory
        ?.delete(recursive: true)
        .catchError((_) => _workDirectory!);
  }
}
