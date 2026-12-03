import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

typedef FilmVoiceAsset = ({String name, String url, int bytes, String sha256});

/// Installs the pinned Vietnamese voice model and dictionary as a unit.
class FilmVoicePackStore {
  FilmVoicePackStore({
    Dio? dio,
    this._directory = getApplicationSupportDirectory,
    this._assets = _vietnameseAssets,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(seconds: 40),
             ),
           );

  static const _version = 'tiny-voca-vi-0.2.2';
  static const _modelRevision = '74caa6228cad0175eeb29c163af794a9f95176de';
  static const _sourceRevision = '870251601de9276b480d0a0d9064f70b25e3bcb1';
  static const _vietnameseAssets = <FilmVoiceAsset>[
    (
      name: 'model.onnx',
      url:
          'https://huggingface.co/datmt24/tiny-voca-vi/resolve/$_modelRevision/onnx/tiny-voca-vi-v0.2.2-hnvocos-fp16.onnx',
      bytes: 14328012,
      sha256:
          '5364cbf35cd55d7546dce91d6d48b93a67c2bd2426bd952ab267362c07b8915c',
    ),
    (
      name: 'words.txt',
      url:
          'https://raw.githubusercontent.com/datmt/tiny-voca-vi/$_sourceRevision/src/tiny_voca_vi/en_lexicon.txt',
      bytes: 750523,
      sha256:
          '91031b4b6513ab1d1746e001528bf8103c1f772eb009c01d1395039cef52ccf6',
    ),
  ];

  final Dio _dio;
  final Future<Directory> Function() _directory;
  final List<FilmVoiceAsset> _assets;
  Future<void>? _installation;

  int get downloadBytes =>
      _assets.fold(0, (bytes, asset) => bytes + asset.bytes);

  Future<Directory> _location() async =>
      Directory('${(await _directory()).path}/film_voices/$_version');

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
