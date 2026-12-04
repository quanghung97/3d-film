import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import 'film_voice_catalog.dart';

export 'film_voice_catalog.dart' show FilmVoiceAsset;

/// Installs the pinned model and dictionaries for one Film language.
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
  Future<void>? _installation;

  int get downloadBytes =>
      _assets.fold(0, (bytes, asset) => bytes + asset.bytes);

  Future<Directory> _location() async =>
      Directory('${(await _directory()).path}/film_voices/${_pack.version}');

  Future<bool> isInstalled() async {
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
  }) => _installation ??= _install(cancelToken, onProgress).whenComplete(() {
    _installation = null;
  });

  Future<void> _install(CancelToken token, void Function(int) progress) async {
    if (await isInstalled()) return;
    final folder = await _location();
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

  Future<void> remove() async {
    // The voice sheet only offers removal for a completed install.
    await _installation;
    final folder = await _location();
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
