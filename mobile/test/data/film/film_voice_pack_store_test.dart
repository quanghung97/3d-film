import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:astara/data/film/film_voice_catalog.dart';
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

  test('the English Nano INT4 voice is available with no download', () async {
    final pack = filmVoicePacks['en']!;
    expect(pack.engine, 'kitten-tts-2-nano-int4');
    expect(pack.version, 'kitten-tts-2-nano-int4-en-1');
    expect(pack.assets, isEmpty);
    final english = FilmVoicePackStore(
      locale: 'en',
      directory: () async => directory,
    );
    expect(english.downloadBytes, 0);
    expect(await english.isInstalled(), isTrue);
    expect(filmVoicePacks['fr']!.engine, 'paradee');
    expect(filmVoicePacks['es']!.engine, 'paradee');
    expect(FilmVoicePackStore(locale: 'fr').downloadBytes, greaterThan(0));
  });

  test(
    'bundles the pinned model, used styles and lossless pronunciation data',
    () {
      const root = 'assets/film_web/voice_en';
      const hashes = {
        'model.onnx.gz':
            'f6a5c905c0cdc079c224dd569e934dd7aa1a3fd10b045624b34d3128779c21c2',
        'eleanor.f32.gz':
            '6baadbe110e4e52c51422825f8c522f14e5d162765abcc0942fc8e8ae08558e7',
        'iris.f32.gz':
            '6765b3b01b2bc14707bebafe0688dff441e0fce37dc820dd67c8babe7d1d81fd',
        'vincent.f32.gz':
            '47aab073557d57131b19437399f8255f6d367b80a70419147abd7f21d6e51256',
        'vocab.json':
            'f96ba7baac25095152c28d9d23bca33685cd7411aad802f9fb1c9a3d2b06d046',
        'cmudict.json.gz':
            'f78ed3bfa40146b70b9de78a7c67ef3be6b6c11671bb2a050442f232252a3f01',
        'g2p.onnx.gz':
            '121609f7860de960e329b882695b46b208232af0b05f8a00918dbd91bc3c5be8',
        'g2p.json.gz':
            'a2efe781d394e0e21641b96f5386f6334cbb6c316899f6f2018f2e58044d16c0',
      };
      var bytes = 0;
      for (final entry in hashes.entries) {
        final file = File('$root/${entry.key}');
        expect(file.existsSync(), isTrue, reason: entry.key);
        final packed = file.readAsBytesSync();
        bytes += packed.length;
        final data = entry.key.endsWith('.gz') ? gzip.decode(packed) : packed;
        expect(sha256.convert(data).toString(), entry.value, reason: entry.key);
        if (entry.key.endsWith('.f32.gz')) expect(data.length, 353 * 256 * 4);
        if (entry.key == 'model.onnx.gz') expect(data.length, 8832023);
      }
      expect(bytes, lessThan(11000000));
    },
  );

  test(
    'startup clears old English downloads without requesting any assets',
    () async {
      final dio = Dio()..httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      final installed = Directory(
        '${directory.path}/film_voices/kitten-tts-2-nano-int4-en-1',
      );
      await installed.create(recursive: true);
      final model = File('${installed.path}/model.onnx');
      await model.writeAsString('test model');
      final oldStyles = File('${installed.path}/voices_en.npz');
      final oldDictionary = File('${installed.path}/cmudict.json');
      await oldStyles.writeAsString('old voice styles');
      await oldDictionary.writeAsString('old dictionary');
      final old = Directory('${directory.path}/film_voices/paradee-1.3-en');
      await old.create(recursive: true);
      await File('${old.path}/model.onnx').writeAsString('test model');
      final french = Directory('${directory.path}/film_voices/paradee-1.3-fr');
      await french.create(recursive: true);
      await File('${french.path}/model.onnx').writeAsString('French model');
      final english = FilmVoicePackStore(
        locale: 'en',
        dio: dio,
        directory: () async => directory,
      );
      expect(await english.isInstalled(), isTrue);
      await english.install(cancelToken: CancelToken(), onProgress: (_) {});
      expect(adapter.requests, isEmpty);
      expect(installed.existsSync(), isFalse);
      expect(old.existsSync(), isFalse);
      expect(french.existsSync(), isTrue);
      expect(await english.isInstalled(), isTrue);
    },
  );

  test('the bundled English voice is always available', () async {
    final english = FilmVoicePackStore(
      locale: 'en',
      directory: () async => directory,
    );
    expect(await english.isInstalled(), isTrue);
    await english.remove();
    expect(await english.isInstalled(), isTrue);
    expect(await english.installedFile('model.onnx'), isNull);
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
