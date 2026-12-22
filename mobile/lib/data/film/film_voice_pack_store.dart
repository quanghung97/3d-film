import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import 'film_voice_catalog.dart';

export 'film_voice_catalog.dart' show FilmVoiceAsset;

/// Provides one Film language's bundled or downloadable voice pack.
class FilmVoicePackStore {
  FilmVoicePackStore({
    Dio? dio,
    this.locale = 'vi',
    this._directory = getApplicationSupportDirectory,
    List<FilmVoiceAsset>? assets,
  }) : _pack =
           filmVoicePacks[locale] ??
           (throw ArgumentError.value(
             locale,
             'locale',
             'Unsupported Film voice',
           )),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(seconds: 40),
             ),
           ) {
    _assets = assets ?? _pack.assets;
  }

  final Dio _dio;
  final String locale;
  final FilmVoicePack _pack;
  final Future<Directory> Function() _directory;
  late final List<FilmVoiceAsset> _assets;

  String get engine => _pack.engine;
  String get version => _pack.version;
  static final _shared = <String, FilmVoicePackStore>{};

  /// Uses the same install for app startup, playback and voice settings.
  static FilmVoicePackStore shared(String locale) =>
      _shared.putIfAbsent(locale, () => FilmVoicePackStore(locale: locale));

  ({CancelToken token, Future<void> done})? _installation;
  final _progress = <void Function(int)>{};
  int _received = 0;

  int get downloadBytes =>
      _assets.fold(0, (bytes, asset) => bytes + asset.bytes);

  /// A voice that is available from the application bundle on first launch.
  bool get isBundled => locale == 'en' && _assets.isEmpty;

  Future<Directory> _location() async =>
      Directory('${(await _directory()).path}/film_voices/${_pack.version}');

  Future<bool> isInstalled() async {
    if (isBundled) return true;
    final folder = await _location();
    for (final asset in _assets) {
      final stat = File('${folder.path}/${asset.name}').statSync();
      if (stat.type != FileSystemEntityType.file || stat.size != asset.bytes) {
        return false;
      }
    }
    return true;
  }

  /// Looks up a file from the installed version for the local Film server.
  Future<File?> installedFile(String name) async {
    if (!_assets.any((asset) => asset.name == name) || !await isInstalled()) {
      return null;
    }
    return File('${(await _location()).path}/$name');
  }

  Future<void> install({
    required CancelToken cancelToken,
    required void Function(int bytes) onProgress,
  }) async {
    void report(int received) {
      if (!cancelToken.isCancelled) onProgress(received);
    }

    while (!cancelToken.isCancelled) {
      if (_installation == null) {
        _received = 0;
        final done = _install(cancelToken, (received) {
          _received = received;
          for (final listener in _progress.toList()) {
            listener(received);
          }
        }).whenComplete(() => _installation = null);
        _installation = (token: cancelToken, done: done);
      }
      final active = _installation!;
      _progress.add(report);
      try {
        if (_received > 0) report(_received);
        if (identical(active.token, cancelToken)) {
          await active.done;
        } else {
          await Future.any<void>([
            active.done,
            cancelToken.whenCancel.then<void>((error) => throw error),
          ]);
        }
        return;
      } on DioException catch (error) {
        if (cancelToken.isCancelled || !CancelToken.isCancel(error)) rethrow;
        // The startup language changed. Wait for its temporary files to be
        // removed before continuing this user's explicit installation.
        if (!active.token.isCancelled) rethrow;
      } finally {
        _progress.remove(report);
      }
    }
    throw cancelToken.cancelError!;
  }

  Future<void> _install(CancelToken token, void Function(int) progress) async {
    final folder = await _location();
    if (isBundled) {
      await _cleanupEnglishDownloads(folder);
      return;
    }
    if (await isInstalled()) return;
    await folder.parent.create(recursive: true);
    final staged = await folder.parent.createTemp('.download-');
    try {
      var completedBytes = 0;
      for (final asset in _assets) {
        if (token.cancelError case final error?) throw error;
        final file = File('${staged.path}/${asset.name}');
        await _dio.download(
          asset.url,
          file.path,
          cancelToken: token,
          onReceiveProgress: (received, _) {
            if (received > asset.bytes) {
              token.cancel('Film voice download exceeded its expected size.');
              return;
            }
            progress(completedBytes + received);
          },
        );
        if (token.cancelError case final error?) throw error;
        if (await file.length() != asset.bytes ||
            (await sha256.bind(file.openRead()).single).toString() !=
                asset.sha256) {
          throw const FormatException('Film voice checksum mismatch.');
        }
        completedBytes += asset.bytes;
      }
      if (token.cancelError case final error?) throw error;
      if (await isInstalled()) return;
      if (folder.existsSync()) await folder.delete(recursive: true);
      await staged.rename(folder.path);
    } finally {
      if (staged.existsSync()) await staged.delete(recursive: true);
    }
  }

  Future<void> _cleanupEnglishDownloads(Directory folder) async {
    for (final obsolete in [
      folder,
      Directory('${folder.parent.path}/paradee-1.3-en'),
    ]) {
      try {
        if (obsolete.existsSync()) await obsolete.delete(recursive: true);
      } on FileSystemException {
        // The bundled voice remains usable if an old download cannot be removed.
      }
    }
  }

  Future<void> remove() async {
    if (isBundled) return;
    // The voice sheet only offers removal for a completed install.
    await _installation?.done;
    final folder = await _location();
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
