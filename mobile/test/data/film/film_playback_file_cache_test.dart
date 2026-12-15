import 'dart:io';
import 'dart:typed_data';

import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/film/film_playback_file_cache.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Film files survive reopening, stay scoped and are cleared on logout',
    () async {
      final root = await Directory.systemTemp.createTemp('film-playback-cache');
      addTearDown(() => root.delete(recursive: true));
      final store = _SecureStore();
      FilmPlaybackFileCache cache() => FilmPlaybackFileCache(
        () async => root,
        ConversationCacheCipher(
          store,
          keyPrefix: FilmPlaybackFileCache.keyPrefix,
        ),
      );
      final manifest = FilmManifest(
        filmId: 'film-a',
        locale: 'vi',
        chartRevision: 'revision',
        dashaAsOf: '2026-12-15',
        registryVersion: '1.0',
        policyVersion: '1.0',
        knowledgeVersion: '1.0',
        readings: [],
      );
      final audio = Uint8List.fromList(List.generate(128, (index) => index));
      final first = cache();
      await first.writeManifest('a', 'vedic.vi', 'chart-a', manifest);
      await first.writeNarration('a', 'vedic.vi', audio);
      await first.writeNarration('b', 'western.en', audio);

      final reopened = cache();
      expect(
        (await reopened.readManifest('a', 'vedic.vi', 'chart-a'))?.toJson(),
        manifest.toJson(),
      );
      expect(await reopened.readManifest('a', 'vedic.vi', 'chart-b'), isNull);
      expect(await reopened.readManifest('a', 'western.vi', 'chart-a'), isNull);
      expect(await reopened.readManifest('b', 'vedic.vi', 'chart-a'), isNull);
      expect(await reopened.readNarration('a', 'vedic.vi'), audio);
      final files = (await root.list(recursive: true).toList())
          .whereType<File>();
      expect(files, hasLength(3));
      expect(
        files.map((file) => file.readAsBytesSync()),
        isNot(contains(audio)),
      );

      await reopened.clearOwner(ownerUserId: 'a');
      expect(store.entries, hasLength(1));
      expect(await reopened.readManifest('a', 'vedic.vi', 'chart-a'), isNull);
      expect(await reopened.readNarration('a', 'vedic.vi'), isNull);
      expect(await reopened.readNarration('b', 'western.en'), audio);
    },
  );
}

final class _SecureStore implements SecureStore {
  final entries = <String, String>{};

  @override
  Future<String?> read(String key) async => entries[key];

  @override
  Future<void> write(String key, String value) async {
    entries[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    entries.remove(key);
  }
}
