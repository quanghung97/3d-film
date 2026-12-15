import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late _PackAdapter adapter;
  late FilmVoicePackStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('film_voice_pack_test_');
    adapter = _PackAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(() => dio.close(force: true));
    addTearDown(() => directory.delete(recursive: true));
    store = FilmVoicePackStore(
      dio: dio,
      directory: () async => directory,
      assets: [
        _asset('model.onnx', 'test model'),
        _asset('words.txt', 'words'),
      ],
    );
  });

  test(
    'installs only verified files and keeps them available after reopening',
    () async {
      expect(await store.isInstalled(), isFalse);
      expect(store.downloadBytes, 15);
      final progress = <int>[];
      await store.install(cancelToken: CancelToken(), onProgress: progress.add);
      expect(progress.last, 15);
      expect(adapter.requests, ['model.onnx', 'words.txt']);
      final reopened = FilmVoicePackStore(
        directory: () async => directory,
        assets: [
          _asset('model.onnx', 'test model'),
          _asset('words.txt', 'words'),
        ],
      );
      expect(await reopened.isInstalled(), isTrue);
      await reopened.remove();
      expect(await reopened.isInstalled(), isFalse);
    },
  );

  test(
    'rejects a same-length file with a bad digest and permits retry',
    () async {
      adapter.files['words.txt'] = 'wrong';
      await expectLater(
        store.install(cancelToken: CancelToken(), onProgress: (_) {}),
        throwsA(isA<FormatException>()),
      );
      expect(await store.isInstalled(), isFalse);
      adapter.files['words.txt'] = 'words';
      await store.install(cancelToken: CancelToken(), onProgress: (_) {});
      expect(await store.isInstalled(), isTrue);
    },
  );

  test('canceling after the first file leaves no installed pack', () async {
    final token = CancelToken();
    await expectLater(
      store.install(cancelToken: token, onProgress: (_) => token.cancel()),
      throwsA(isA<DioException>()),
    );
    expect(await store.isInstalled(), isFalse);
    expect(adapter.requests, ['model.onnx']);
  });

  test(
    'playback joins the startup transfer without requesting files again',
    () async {
      final transfer = Completer<void>();
      final requested = Completer<void>();
      adapter.beforeResponse = (name) async {
        if (name != 'model.onnx') return;
        requested.complete();
        await transfer.future;
      };
      final startup = store.install(
        cancelToken: CancelToken(),
        onProgress: (_) {},
      );
      await requested.future;
      final progress = <int>[];
      final playback = store.install(
        cancelToken: CancelToken(),
        onProgress: progress.add,
      );
      transfer.complete();
      await Future.wait([startup, playback]);
      expect(adapter.requests, ['model.onnx', 'words.txt']);
      expect(progress.last, store.downloadBytes);
    },
  );

  test(
    'playback can continue after the original startup download is canceled',
    () async {
      final transfer = Completer<void>();
      final requested = Completer<void>();
      adapter.beforeResponse = (name) async {
        if (name != 'model.onnx' || requested.isCompleted) return;
        requested.complete();
        await transfer.future;
      };
      final startupToken = CancelToken();
      final startup = expectLater(
        store.install(cancelToken: startupToken, onProgress: (_) {}),
        throwsA(isA<DioException>()),
      );
      await requested.future;
      final playback = store.install(
        cancelToken: CancelToken(),
        onProgress: (_) {},
      );
      startupToken.cancel();
      transfer.complete();
      await startup;
      await playback;
      expect(adapter.requests, ['model.onnx', 'model.onnx', 'words.txt']);
      expect(await store.isInstalled(), isTrue);
    },
  );

  test(
    'installs and removes each language independently of legacy Vietnamese',
    () async {
      final dio = Dio()..httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      final spanish = FilmVoicePackStore(
        locale: 'es',
        dio: dio,
        directory: () async => directory,
        assets: [_asset('model.onnx', 'test model')],
      );
      await store.install(cancelToken: CancelToken(), onProgress: (_) {});
      expect(
        (await store.installedFile('model.onnx'))?.parent.path,
        '${directory.path}/film_voices/tiny-voca-vi-0.2.2',
      );
      expect(await spanish.isInstalled(), isFalse);
      await spanish.install(cancelToken: CancelToken(), onProgress: (_) {});
      expect(await spanish.installedFile('words.txt'), isNull);
      await spanish.remove();
      expect(await spanish.isInstalled(), isFalse);
      expect(await store.isInstalled(), isTrue);
    },
  );
}

FilmVoiceAsset _asset(String name, String content) => (
  name: name,
  url: 'https://voice.example/$name',
  bytes: content.length,
  sha256: sha256.convert(utf8.encode(content)).toString(),
);

final class _PackAdapter implements HttpClientAdapter {
  final files = {'model.onnx': 'test model', 'words.txt': 'words'};
  final requests = <String>[];
  Future<void> Function(String name)? beforeResponse;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final name = options.uri.pathSegments.last;
    requests.add(name);
    await beforeResponse?.call(name);
    return ResponseBody.fromString(
      files[name]!,
      HttpStatus.ok,
      headers: {
        Headers.contentLengthHeader: ['${files[name]!.length}'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
