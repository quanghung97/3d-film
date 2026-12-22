import 'dart:async';
import 'dart:convert';

import 'package:video_frames/video_frames.dart';

/// Exchanges synthesized PCM with the bundled Film ONNX worker.
final class FilmOnnxVoice {
  FilmOnnxVoice(this._runJavaScript, {this.releaseRuntime});

  final Future<void> Function(String script) _runJavaScript;
  final Future<void> Function()? releaseRuntime;
  final _pending = <int, Completer<PcmAudio>>{};
  int _requestId = 0;

  Future<PcmAudio> synthesize(
    String locale,
    String text, {
    int? speaker,
  }) async {
    final id = ++_requestId;
    final reply = Completer<PcmAudio>();
    _pending[id] = reply;
    try {
      unawaited(
        _runJavaScript(
          'window.AstaraFilm?.synthesizeVoice?.($id, ${jsonEncode(locale)}, ${jsonEncode(text)}${speaker == null ? '' : ', $speaker'});',
        ).then<void>(
          (_) {},
          onError: (Object error, StackTrace stack) {
            if (!reply.isCompleted) reply.completeError(error, stack);
          },
        ),
      );
      return await reply.future.timeout(const Duration(seconds: 30));
    } finally {
      _pending.remove(id);
    }
  }

  void accept(Map<String, dynamic> message) {
    final id = message['id'];
    final pending = _pending.remove(id);
    if (pending == null || pending.isCompleted) return;
    try {
      final encoded = message['pcm'];
      final sampleRate = message['sampleRate'];
      if (encoded is! String || encoded.isEmpty) {
        throw StateError('The Film ONNX voice returned no audio.');
      }
      if (sampleRate != 22050 && sampleRate != 24000) {
        throw const FormatException('Invalid Film voice sample rate.');
      }
      final bytes = base64Decode(encoded);
      if (bytes.isEmpty || bytes.length.isOdd) {
        throw const FormatException('Invalid Film voice PCM length.');
      }
      pending.complete(
        PcmAudio(
          bytes.buffer.asInt16List(bytes.offsetInBytes, bytes.length ~/ 2),
          sampleRate: sampleRate as int,
          channels: 1,
        ),
      );
    } catch (error, stack) {
      pending.completeError(error, stack);
    }
  }

  void _cancelPending() {
    for (final request in _pending.values) {
      if (!request.isCompleted) {
        request.completeError(StateError('Film voice request canceled.'));
      }
    }
    _pending.clear();
  }

  Future<void> release() {
    _cancelPending();
    return releaseRuntime?.call() ??
        _runJavaScript('window.AstaraFilm?.releaseVoice?.();');
  }

  Future<void> releaseIfIdle() async {
    if (_pending.isEmpty) await release();
  }
}
