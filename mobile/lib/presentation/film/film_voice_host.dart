import 'dart:async';
import 'dart:convert';

import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/presentation/film/film_asset_server.dart';
import 'package:astara/presentation/film/film_onnx_voice.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// A headless, voice-only WebView runs the existing phonemizers and communicates
/// with the native CPU ONNX isolate over the authenticated loopback endpoint.
/// It never loads the Film canvas or its textures.
final class FilmVoiceHost {
  FilmVoiceHost(this._assets);

  final FilmAssetServer _assets;
  late final FilmOnnxVoice voice = FilmOnnxVoice(
    _send,
    releaseRuntime: _release,
  );
  WebViewController? _controller;
  Future<WebViewController>? _opening;
  Completer<void>? _ready;
  Future<void> _releasing = Future<void>.value();
  int _generation = 0;

  Future<WebViewController> _open(int generation) async {
    await _releasing;
    if (generation != _generation) throw StateError('Film voice was released.');
    final uri = await _assets.startVoice();
    if (generation != _generation) throw StateError('Film voice was released.');
    final controller = WebViewController();
    _controller = controller;
    final ready = Completer<void>();
    _ready = ready;
    final handshake = ready.future.timeout(const Duration(seconds: 15));
    // An error can reach the delegate while the native controller is created.
    unawaited(
      handshake.then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    );
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.addJavaScriptChannel(
      'AstaraFilmChannel',
      onMessageReceived: (message) {
        if (generation != _generation) return;
        if (message.message == 'voiceReady') {
          if (!ready.isCompleted) ready.complete();
          return;
        }
        try {
          final data = jsonDecode(message.message);
          if (data is Map<String, dynamic> &&
              data['type'] == 'narration.voiceResult') {
            voice.accept(data);
          }
        } on FormatException {
          // Only voice replies belong to this document.
        }
      },
    );
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) {
          if (generation != _generation && request.url == 'about:blank') {
            return NavigationDecision.navigate;
          }
          final next = Uri.tryParse(request.url);
          return next != null &&
                  next.scheme == uri.scheme &&
                  next.host == uri.host &&
                  next.port == uri.port
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
        onWebResourceError: (error) {
          if (generation != _generation || error.isForMainFrame != true) return;
          appTalker.warning(
            'Film voice host failed (${error.errorType}, ${error.errorCode})',
          );
          if (!ready.isCompleted) {
            ready.completeError(StateError('Film voice document failed.'));
          }
          unawaited(voice.release().catchError((_) {}));
        },
      ),
    );
    await controller.loadRequest(uri);
    await handshake;
    if (generation != _generation) throw StateError('Film voice was released.');
    return controller;
  }

  Future<void> _send(String script) async {
    final generation = _generation;
    try {
      final controller = await (_opening ??= _open(generation));
      if (generation != _generation) {
        throw StateError('Film voice was released.');
      }
      await controller.runJavaScript(script);
    } catch (error) {
      if (generation == _generation) {
        appTalker.warning(
          'Film voice host command failed (${error.runtimeType}).',
        );
        await _release().catchError((_) {});
      }
      rethrow;
    }
  }

  Future<void> _release() {
    _generation++;
    final controller = _controller;
    final ready = _ready;
    _controller = null;
    _opening = null;
    _ready = null;
    if (ready != null && !ready.isCompleted) {
      ready.completeError(StateError('Film voice was released.'));
    }
    final previous = _releasing;
    return _releasing = () async {
      await previous.catchError((_) {});
      // Invalidate the native model capability immediately, even if WebKit
      // already destroyed the lightweight document.
      final releaseModels = _assets.releaseVoice();
      if (controller != null) {
        try {
          await controller
              .runJavaScript('window.AstaraFilm?.releaseVoice?.();')
              .timeout(const Duration(seconds: 2));
        } catch (_) {
          // A terminated voice process has already lost its worker.
        }
        try {
          await controller
              .removeJavaScriptChannel('AstaraFilmChannel')
              .timeout(const Duration(seconds: 2));
          await controller
              .loadRequest(Uri.parse('about:blank'))
              .timeout(const Duration(seconds: 2));
        } catch (_) {
          // Drop the controller even when the underlying document is gone.
        }
      }
      await releaseModels;
    }();
  }
}
