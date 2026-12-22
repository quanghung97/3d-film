import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data' show BytesBuilder;

import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/data/film/film_voice_catalog.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/presentation/film/film_native_inference.dart';
import 'package:flutter/services.dart';

/// Serves the bundled Film site on an ephemeral IPv4 loopback port.
final class FilmAssetServer {
  /// Creates a server for the bundled Film assets.
  FilmAssetServer({required this._voicePackFor, this.nativeChrome = false})
    : _bundle = rootBundle;

  static const _assetRoot = 'assets/film_web/';
  static const _indexAsset = '${_assetRoot}index.html';
  static const _nativeFonts = <String, String>{
    'fonts/Lora-Variable.ttf': 'assets/fonts/Lora-Variable.ttf',
    'fonts/IBMPlexMono-Regular.ttf': 'assets/fonts/IBMPlexMono-Regular.ttf',
    'fonts/IBMPlexMono-Medium.ttf': 'assets/fonts/IBMPlexMono-Medium.ttf',
    'fonts/IBMPlexMono-SemiBold.ttf': 'assets/fonts/IBMPlexMono-SemiBold.ttf',
    'fonts/IBMPlexMono-Bold.ttf': 'assets/fonts/IBMPlexMono-Bold.ttf',
  };

  final AssetBundle _bundle;
  final FilmVoicePackStore? Function(String locale) _voicePackFor;
  final bool nativeChrome;

  HttpServer? _server;
  Set<String> _assets = const {};
  Future<Uri>? _startFuture;
  String? _voiceToken;
  FilmNativeInference? _inference;

  /// The base URL of the running site, including the requested portrait layout.
  Future<Uri> start() => _startFuture ??= _start();

  /// A voice-only document with a per-runtime capability for native inference.
  Future<Uri> startVoice() async {
    final base = await start();
    final random = Random.secure();
    final token = base64UrlEncode(
      List<int>.generate(24, (_) => random.nextInt(256)),
    );
    _voiceToken = token;
    return base.replace(
      path: '/voice.html',
      queryParameters: {'inference': token},
    );
  }

  Future<void> releaseVoice() async {
    _voiceToken = null;
    final inference = _inference;
    _inference = null;
    await inference?.dispose();
  }

  Future<Uri> _start() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    _assets =
        manifest
            .listAssets()
            .where((asset) => asset.startsWith(_assetRoot))
            .toSet()
          ..addAll(_nativeFonts.values);
    if (!_assets.contains(_indexAsset)) {
      throw StateError('The bundled Film site is missing index.html.');
    }

    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen((request) => unawaited(_serve(request)));

    return Uri(
      scheme: 'http',
      host: _server!.address.address,
      port: _server!.port,
      queryParameters: {
        'layout': 'portrait',
        if (nativeChrome) 'chrome': 'native',
      },
    );
  }

  Future<void> _serve(HttpRequest request) async {
    final response = request.response;
    var responseStarted = false;
    try {
      if (!_isLoopbackRequest(request)) {
        response.statusCode = HttpStatus.forbidden;
        response.headers.contentLength = 0;
        return;
      }
      if (request.uri.pathSegments.firstOrNull == 'native-voice') {
        final data = await _serveNativeVoice(request);
        if (data != null) {
          response.headers
            ..set('cache-control', 'no-store')
            ..contentType = ContentType.binary
            ..contentLength = data.length;
          responseStarted = true;
          response.add(data);
        }
        return;
      }
      if (request.method != 'GET' && request.method != 'HEAD') {
        response.statusCode = HttpStatus.methodNotAllowed;
        response.headers.set('allow', 'GET, HEAD');
        response.headers.contentLength = 0;
        return;
      }

      if (request.uri.pathSegments case ['voice', final locale, final name]) {
        final bundled = locale == 'en'
            ? filmEnglishVoiceBundledAssets[name]
            : null;
        if (bundled != null && _assets.contains(bundled)) {
          final data = await _bundle.load(bundled);
          _setVoiceHeaders(
            response,
            name,
            data.lengthInBytes,
            compressed: bundled.endsWith('.gz'),
          );
          if (request.method == 'GET') {
            responseStarted = true;
            response.add(Uint8List.sublistView(data));
          }
          return;
        }
        final file = await _voicePackFor(locale)?.installedFile(name);
        if (file == null) {
          response.statusCode = HttpStatus.notFound;
          response.headers.contentLength = 0;
          return;
        }
        _setVoiceHeaders(
          response,
          name,
          await file.length(),
          compressed: name.endsWith('.gz'),
        );
        if (request.method == 'GET') {
          responseStarted = true;
          await response.addStream(file.openRead());
        }
        return;
      }

      final asset = _assetForPath(request.uri.pathSegments);
      if (asset == null) {
        response.statusCode = HttpStatus.notFound;
        response.headers.contentLength = 0;
        return;
      }

      final data = await _bundle.load(asset);
      final bytes = Uint8List.sublistView(data);
      final requestedRange = request.method == 'GET'
          ? request.headers.value('range')
          : null;
      final byteRange = requestedRange == null
          ? null
          : _parseByteRange(requestedRange, bytes.length);
      if (requestedRange != null && byteRange == null) {
        response
          ..statusCode = HttpStatus.requestedRangeNotSatisfiable
          ..headers.set('accept-ranges', 'bytes')
          ..headers.set('content-range', 'bytes */${bytes.length}')
          ..headers.contentLength = 0;
        return;
      }

      final start = byteRange?.$1 ?? 0;
      final end = byteRange?.$2 ?? bytes.length - 1;
      final responseLength = bytes.isEmpty ? 0 : end - start + 1;
      response
        ..statusCode = byteRange == null
            ? HttpStatus.ok
            : HttpStatus.partialContent
        ..headers.set('content-type', _contentType(asset))
        ..headers.set('cache-control', 'no-store')
        ..headers.set('accept-ranges', 'bytes')
        ..headers.contentLength = responseLength;
      if (byteRange != null) {
        response.headers.set(
          'content-range',
          'bytes ${byteRange.$1}-${byteRange.$2}/${bytes.length}',
        );
      }
      if (request.method == 'GET' && responseLength > 0) {
        responseStarted = true;
        response.add(bytes.sublist(start, end + 1));
      }
    } catch (_) {
      if (!responseStarted) {
        response.statusCode = HttpStatus.internalServerError;
        response.headers.contentLength = 0;
      }
    } finally {
      try {
        await response.close();
      } on HttpException {
        // A WebView may close an asset request before all bytes are read.
      }
    }
  }

  Future<Uint8List?> _serveNativeVoice(HttpRequest request) async {
    final segments = request.uri.pathSegments;
    final token = _voiceToken;
    if (token == null || segments.length < 3 || segments[1] != token) {
      request.response.statusCode = HttpStatus.forbidden;
      return null;
    }
    if (request.method != 'POST') {
      request.response.statusCode = HttpStatus.methodNotAllowed;
      return null;
    }
    final limit = segments[2] == 'open' ? 4096 : FilmTensorPacket.maxBytes;
    final body = BytesBuilder(copy: false);
    if (request.contentLength > limit) {
      request.response.statusCode = HttpStatus.requestEntityTooLarge;
      return null;
    }
    await for (final chunk in request) {
      if (body.length + chunk.length > limit) {
        request.response.statusCode = HttpStatus.requestEntityTooLarge;
        return null;
      }
      body.add(chunk);
    }
    if (_voiceToken != token) {
      request.response.statusCode = HttpStatus.gone;
      return null;
    }
    try {
      final inference = _inference ??= FilmNativeInference(
        loadModel: _loadNativeModel,
      );
      final packet = body.takeBytes();
      if (segments.length == 3 && segments[2] == 'open') {
        final model = jsonDecode(utf8.decode(packet)) as Map<String, dynamic>;
        return await inference.open(
          model['locale'] as String,
          model['name'] as String,
        );
      }
      if (segments.length == 4 && segments[2] == 'run') {
        final session = int.tryParse(segments[3]);
        if (session != null) return await inference.run(session, packet);
      }
      request.response.statusCode = HttpStatus.notFound;
    } catch (error) {
      // The Film controller can retry or use system speech. The native
      // inference request contains model inputs and must not reach the log.
      if (_voiceToken == token) {
        appTalker.warning(
          'Film native ONNX ${segments[2]} failed (${error.runtimeType}).',
        );
      }
      request.response.statusCode = HttpStatus.internalServerError;
    }
    return null;
  }

  Future<Uint8List> _loadNativeModel(String locale, String name) async {
    if (!name.endsWith('.onnx')) {
      throw const FormatException('Invalid Film ONNX model name.');
    }
    final bundled = locale == 'en' ? filmEnglishVoiceBundledAssets[name] : null;
    if (bundled != null && _assets.contains(bundled)) {
      final data = Uint8List.sublistView(await _bundle.load(bundled));
      return bundled.endsWith('.gz')
          ? Uint8List.fromList(gzip.decode(data))
          : data;
    }
    final file = await _voicePackFor(locale)?.installedFile(name);
    if (file == null) throw StateError('The Film ONNX model is unavailable.');
    return file.readAsBytes();
  }

  void _setVoiceHeaders(
    HttpResponse response,
    String name,
    int length, {
    required bool compressed,
  }) {
    response.headers
      ..set('content-type', _contentType(name))
      ..set('cache-control', 'no-store')
      ..contentLength = length;
    if (compressed) {
      response.headers.set(HttpHeaders.contentEncodingHeader, 'gzip');
    }
  }

  bool _isLoopbackRequest(HttpRequest request) {
    final server = _server;
    if (server == null ||
        request.connectionInfo?.remoteAddress.isLoopback != true) {
      return false;
    }

    final authority = '${server.address.address}:${server.port}';
    if (request.headers.value('host') != authority) return false;
    final origin = request.headers.value('origin');
    return origin == null || origin == 'http://$authority';
  }

  String? _assetForPath(List<String> pathSegments) {
    if (pathSegments.any(
      (segment) =>
          segment == '.' ||
          segment == '..' ||
          segment.contains('/') ||
          segment.contains('\\') ||
          segment.contains('\u0000'),
    )) {
      return null;
    }

    final relativePath = pathSegments.isEmpty
        ? 'index.html'
        : pathSegments.join('/');
    final asset = _nativeFonts[relativePath] ?? '$_assetRoot$relativePath';
    return _assets.contains(asset) ? asset : null;
  }

  (int, int)? _parseByteRange(String header, int length) {
    final match = RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(header.trim());
    if (match == null || length == 0) return null;

    final requestedStart = int.tryParse(match.group(1)!);
    final requestedEnd = int.tryParse(match.group(2)!);
    if (requestedStart == null) {
      if (requestedEnd == null || requestedEnd <= 0) return null;
      return (length - requestedEnd.clamp(0, length), length - 1);
    }
    if (requestedStart >= length) return null;
    if (requestedEnd != null && requestedEnd < requestedStart) return null;
    final end = (requestedEnd ?? length - 1).clamp(0, length - 1);
    return (requestedStart, end);
  }

  String _contentType(String asset) =>
      switch (asset.split('.').last.toLowerCase()) {
        'html' => 'text/html; charset=utf-8',
        'js' || 'mjs' => 'text/javascript; charset=utf-8',
        'wasm' => 'application/wasm',
        'txt' => 'text/plain; charset=utf-8',
        'json' => 'application/json',
        'css' => 'text/css; charset=utf-8',
        'mp3' => 'audio/mpeg',
        'mp4' => 'video/mp4',
        'glb' => 'model/gltf-binary',
        'jpg' || 'jpeg' => 'image/jpeg',
        'ttf' => 'font/ttf',
        _ => 'application/octet-stream',
      };

  /// Stops the loopback server.
  Future<void> close() async {
    try {
      await releaseVoice();
    } finally {
      await _server?.close(force: true);
      _server = null;
    }
  }
}
