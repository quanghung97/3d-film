import 'dart:async';
import 'dart:convert';

import 'package:video_frames/video_frames.dart';

/// Exchanges synthesized PCM with the bundled Film ONNX worker.
final class FilmVietnameseVoice {
  FilmVietnameseVoice(this._runJavaScript);

  final Future<void> Function(String script) _runJavaScript;
  final _pending = <int, Completer<PcmAudio>>{};
  int _requestId = 0;

  Future<PcmAudio> synthesize(String text) async {
    final id = ++_requestId;
    final reply = Completer<PcmAudio>();
    _pending[id] = reply;
    try {
      unawaited(
        _runJavaScript(
          'window.AstaraFilm?.synthesizeVietnameseVoice?.($id, ${jsonEncode(text)});',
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
      if (encoded is! String || encoded.isEmpty) {
        throw StateError('The Vietnamese Film voice returned no audio.');
      }
      final bytes = base64Decode(encoded);
      if (bytes.isEmpty || bytes.length.isOdd) {
        throw const FormatException('Invalid Film voice PCM length.');
      }
      pending.complete(
        PcmAudio(
          bytes.buffer.asInt16List(bytes.offsetInBytes, bytes.length ~/ 2),
          sampleRate: 24000,
          channels: 1,
        ),
      );
    } catch (error, stack) {
      pending.completeError(error, stack);
    }
  }

  void cancelPending() {
    for (final request in _pending.values) {
      if (!request.isCompleted) {
        request.completeError(StateError('Film voice request canceled.'));
      }
    }
    _pending.clear();
  }

  Future<void> release() {
    cancelPending();
    return _runJavaScript('window.AstaraFilm?.releaseVietnameseVoice?.();');
  }
}
