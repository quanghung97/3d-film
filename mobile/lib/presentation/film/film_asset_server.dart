import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Serves the bundled Film site on an ephemeral IPv4 loopback port.
final class FilmAssetServer {
  /// Creates a server for the bundled Film assets.
  FilmAssetServer() : _bundle = rootBundle;

  static const _assetRoot = 'assets/film_web/';
  static const _indexAsset = '${_assetRoot}index.html';
  static const _nativeFonts = <String, String>{
    'fonts/Lora-Variable.ttf': 'assets/fonts/Lora-Variable.ttf',
    'fonts/Manjari-Regular.ttf': 'assets/fonts/Manjari-Regular.ttf',
  };

  final AssetBundle _bundle;

  HttpServer? _server;
  Set<String> _assets = const {};
  Future<Uri>? _startFuture;
  String? _exportToken;
  Future<void> Function(Uint8List jpeg, int index)? _onExportFrame;

  /// The base URL of the running site, including the requested portrait layout.
  Future<Uri> start() => _startFuture ??= _start();

  Future<Uri> _start() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    _assets = manifest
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
      queryParameters: const {'layout': 'portrait'},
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
      if (request.method == 'POST' &&
          await _serveExportFrame(request, response)) {
        return;
      }
      if (request.method != 'GET' && request.method != 'HEAD') {
        response.statusCode = HttpStatus.methodNotAllowed;
        response.headers.set('allow', 'GET, HEAD');
        response.headers.contentLength = 0;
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

  /// Opens the frame-upload route for one in-progress MP4 export.
  void beginExport(
    String token,
    Future<void> Function(Uint8List jpeg, int index) onFrame,
  ) {
    _exportToken = token;
    _onExportFrame = onFrame;
  }

  /// Closes the frame-upload route once export finishes or is cancelled.
  void endExport() {
    _exportToken = null;
    _onExportFrame = null;
  }

  Future<bool> _serveExportFrame(
    HttpRequest request,
    HttpResponse response,
  ) async {
    final segments = request.uri.pathSegments;
    if (segments.length != 3 ||
        segments[0] != '_film-export' ||
        segments[2] != 'frame') {
      return false;
    }

    final token = _exportToken;
    final onFrame = _onExportFrame;
    final index = int.tryParse(request.uri.queryParameters['index'] ?? '');
    if (token == null ||
        segments[1] != token ||
        onFrame == null ||
        index == null ||
        index < 0 ||
        request.headers.contentType?.mimeType != 'image/jpeg' ||
        request.contentLength > 12 * 1024 * 1024) {
      response
        ..statusCode = HttpStatus.badRequest
        ..headers.contentLength = 0;
      return true;
    }

    final bytes = BytesBuilder(copy: false);
    var length = 0;
    await for (final chunk in request) {
      length += chunk.length;
      if (length > 12 * 1024 * 1024) {
        response
          ..statusCode = HttpStatus.badRequest
          ..headers.contentLength = 0;
        return true;
      }
      bytes.add(chunk);
    }
    await onFrame(bytes.takeBytes(), index);
    response
      ..statusCode = HttpStatus.noContent
      ..headers.contentLength = 0;
    return true;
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
    endExport();
    await _server?.close(force: true);
    _server = null;
  }
}
