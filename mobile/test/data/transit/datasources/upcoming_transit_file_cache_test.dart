import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/transit/datasources/upcoming_transit_file_cache.dart';
import 'package:astara/data/transit/models/local/upcoming_transit_cache_record.dart';
import 'package:astara/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';

import '../../../support/upcoming_transit_fixtures.dart';

void main() {
  late Directory directory;
  late _MemorySecureStore store;
  late UpcomingTransitFileCache cache;

  UpcomingTransitFileCache cacheOver(SecureStore store) =>
      UpcomingTransitFileCache(
        () async => directory,
        ConversationCacheCipher(
          store,
          keyPrefix: UpcomingTransitFileCache.keyPrefix,
        ),
      );

  List<File> storedFiles() => directory.existsSync()
      ? directory.listSync(recursive: true).whereType<File>().toList()
      : const [];

  setUp(() {
    directory = Directory.systemTemp.createTempSync('upcoming_transits_');
    store = _MemorySecureStore();
    cache = cacheOver(store);
  });

  tearDown(() {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  final transits = UpcomingTransitFixtures.transits;
  final fetchedAt = DateTime.utc(2026, 10, 16, 9);
  const contextKey = 'birth-1|Asia/Ho_Chi_Minh';

  Future<List<TransitEvent>?> readTransits({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  }) async => (await cache.read(
    ownerUserId: ownerUserId,
    mode: mode,
    languageCode: languageCode,
  ))?.transits;

  Future<File> storeRecord(Map<String, dynamic> record) async {
    final owner = base64Url.encode(utf8.encode('user-1')).replaceAll('=', '');
    final file = File(
      '${directory.path}/upcoming_transits/${owner}_western_en.json',
    );
    await file.parent.create(recursive: true);
    final envelope = await ConversationCacheCipher(
      store,
      keyPrefix: UpcomingTransitFileCache.keyPrefix,
    ).encrypt(ownerUserId: 'user-1', plaintext: jsonEncode(record));
    await file.writeAsString(envelope);
    return file;
  }

  test('version-2 snapshots without freshness metadata are a miss', () async {
    final legacy = await storeRecord({
      'version': 2,
      'transits': [transits.first.toCacheRecord().toJson()],
    });

    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      isNull,
    );
    expect(legacy.existsSync(), isFalse);
  });

  test('version-3 snapshots without topic metadata are a miss', () async {
    final legacyTransit = transits.first.toCacheRecord().toJson()
      ..remove('masterTitle')
      ..remove('house')
      ..remove('topics');
    final legacy = await storeRecord({
      'version': 3,
      'transits': [legacyTransit],
      'fetchedAt': fetchedAt.toIso8601String(),
      'contextKey': contextKey,
    });

    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      isNull,
    );
    expect(legacy.existsSync(), isFalse);
  });

  test(
    'version-4 snapshots saved before the backend served master titles are a miss',
    () async {
      final legacyTransit = transits.first.toCacheRecord().toJson()
        ..['masterTitle'] = null;
      final legacy = await storeRecord({
        'version': 4,
        'transits': [legacyTransit],
        'fetchedAt': fetchedAt.toIso8601String(),
        'contextKey': contextKey,
      });

      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: AstrologyMode.western,
          languageCode: 'en',
        ),
        isNull,
      );
      expect(legacy.existsSync(), isFalse);
    },
  );

  test('snapshots with missing freshness metadata are a miss', () async {
    for (final missingField in ['fetchedAt', 'contextKey']) {
      final record = {
        'version': UpcomingTransitCacheRecord.currentVersion,
        'transits': [transits.first.toCacheRecord().toJson()],
        'fetchedAt': fetchedAt.toIso8601String(),
        'contextKey': contextKey,
      }..remove(missingField);
      final file = await storeRecord(record);

      expect(
        await cache.read(
          ownerUserId: 'user-1',
          mode: AstrologyMode.western,
          languageCode: 'en',
        ),
        isNull,
        reason: 'missing $missingField cannot be treated as a fresh snapshot',
      );
      expect(file.existsSync(), isFalse);
    }
  });

  test('persists fetched time in UTC and returns its stored context', () async {
    final localFetchedAt = DateTime(2026, 10, 16, 16, 45);
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: localFetchedAt,
      contextKey: contextKey,
    );

    final plaintext =
        await ConversationCacheCipher(
          store,
          keyPrefix: UpcomingTransitFileCache.keyPrefix,
        ).decrypt(
          ownerUserId: 'user-1',
          envelope: await storedFiles().single.readAsString(),
        );
    final json = jsonDecode(plaintext) as Map<String, dynamic>;
    expect(json['version'], 5);
    expect(json['fetchedAt'], localFetchedAt.toUtc().toIso8601String());
    expect(json['contextKey'], contextKey);

    final snapshot = await cacheOver(store).read(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
    );
    expect(snapshot!.transits, transits);
    expect(snapshot.fetchedAt, localFetchedAt.toUtc());
    expect(snapshot.fetchedAt.isUtc, isTrue);
    expect(snapshot.contextKey, contextKey);
  });

  test('retains the exact milestone in a cached record', () {
    final json = transits.first.toCacheRecord().toJson();
    json['exactAt'] = '2026-09-28T06:15:00.000Z';
    final record = CachedUpcomingTransit.fromJson(json);

    expect(record.toJson()['exactAt'], '2026-09-28T06:15:00.000Z');
  });

  test('retains every timing through the encrypted cache', () async {
    final events = [
      for (final timing in UpcomingTransitTiming.values)
        transits.first.copyWith(id: 'timing-${timing.name}', timing: timing),
    ];
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: events,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      events,
    );
  });

  test('reads cached cards without timing as future', () {
    final old = transits.first.toCacheRecord().toJson()..remove('timing');
    final record = CachedUpcomingTransit.fromJson(old);
    expect(record.toEntity().timing, UpcomingTransitTiming.future);
  });

  test('reads back exactly what it wrote', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.vedic,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );

    final read = await readTransits(
      ownerUserId: 'user-1',
      mode: AstrologyMode.vedic,
      languageCode: 'en',
    );

    expect(read, transits);
    expect(read!.first.astroNote, transits.first.astroNote);
    expect(read.first.entryAt, transits.first.entryAt);
  });

  test(
    'retains chart connections when restoring the orbit from cache',
    () async {
      final card =
          jsonDecode(
                File(
                  'test/fixtures/transit/upcoming_transit_card.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      (card['milestones'] as Map<String, dynamic>)['exactAtUtc'] =
          '2026-10-04T07:00:00.000Z';
      final event = UpcomingTransitsResponse.fromJson({
        'cards': [card],
      }).toEntities().single;
      await cache.write(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
        transits: [event],
        fetchedAt: fetchedAt,
        contextKey: contextKey,
      );

      final restored = await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      );

      expect(restored!.single.why, event.why);
      expect(restored.single.exactAt, DateTime.utc(2026, 10, 4, 7).toLocal());
    },
  );

  test('legacy files without a language label are cache misses', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    final owner = base64Url.encode(utf8.encode('user-1')).replaceAll('=', '');
    final legacy = File(
      '${directory.path}/upcoming_transits/${owner}_western.json',
    );
    final stored = storedFiles().single;
    if (stored.path != legacy.path) await stored.rename(legacy.path);

    for (final languageCode in ['en', 'vi']) {
      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: AstrologyMode.western,
          languageCode: languageCode,
        ),
        isNull,
      );
    }
  });

  test('a fresh cache, or a cleared one, is a miss', () async {
    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      isNull,
    );
  });

  test('stores a quiet window as an empty list, not a miss', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: const [],
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );

    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      isEmpty,
    );
  });

  test('keeps each user and mode apart', () async {
    final western = [transits[0]];
    final vedic = [transits[1]];
    final otherUser = [transits[2]];
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: western,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.vedic,
      languageCode: 'en',
      transits: vedic,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    await cache.write(
      ownerUserId: 'user-2',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: otherUser,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );

    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      western,
    );
    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.vedic,
        languageCode: 'en',
      ),
      vedic,
    );
    expect(
      await readTransits(
        ownerUserId: 'user-2',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      otherUser,
    );
    expect(
      await readTransits(
        ownerUserId: 'user-2',
        mode: AstrologyMode.vedic,
        languageCode: 'en',
      ),
      isNull,
    );
  });

  test('keeps English and Vietnamese readings isolated in each mode', () async {
    for (final mode in AstrologyMode.values) {
      final english = [transits.first.copyWith(title: 'English ${mode.name}')];
      final vietnamese = [
        transits.first.copyWith(title: 'Tiếng Việt ${mode.name}'),
      ];
      await cache.write(
        ownerUserId: 'user-1',
        mode: mode,
        languageCode: 'en',
        transits: english,
        fetchedAt: fetchedAt,
        contextKey: contextKey,
      );
      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: mode,
          languageCode: 'vi',
        ),
        isNull,
      );
      await cache.write(
        ownerUserId: 'user-1',
        mode: mode,
        languageCode: 'vi',
        transits: vietnamese,
        fetchedAt: fetchedAt,
        contextKey: contextKey,
      );
      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: mode,
          languageCode: 'en',
        ),
        english,
      );
      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: mode,
          languageCode: 'vi',
        ),
        vietnamese,
      );
    }
    final owner = base64Url.encode(utf8.encode('user-1')).replaceAll('=', '');
    expect(
      storedFiles().map((file) => file.uri.pathSegments.last),
      unorderedEquals([
        for (final mode in AstrologyMode.values)
          for (final language in ['en', 'vi'])
            '${owner}_${mode.wireValue}_$language.json',
      ]),
    );
    expect(store.values.keys, ['${UpcomingTransitFileCache.keyPrefix}user-1']);
  });

  test('unsupported or unsafe languages use only the English path', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'vi',
      transits: [transits.last],
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    for (final languageCode in [
      'fr',
      '../../outside',
      '',
      'vi/../../outside',
    ]) {
      await cache.write(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: languageCode,
        transits: [transits.first],
        fetchedAt: fetchedAt,
        contextKey: contextKey,
      );
      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: AstrologyMode.western,
          languageCode: languageCode,
        ),
        [transits.first],
      );
      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: AstrologyMode.western,
          languageCode: 'en',
        ),
        [transits.first],
      );
      expect(
        await readTransits(
          ownerUserId: 'user-1',
          mode: AstrologyMode.western,
          languageCode: 'vi',
        ),
        [transits.last],
      );
    }
    expect(storedFiles(), hasLength(2));
    expect(
      storedFiles().every(
        (file) => file.parent.path == '${directory.path}/upcoming_transits',
      ),
      isTrue,
    );
  });

  test('a write replaces what was stored', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: [transits.last],
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );

    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      [transits.last],
    );
  });

  test(
    'clearing an owner removes all modes, languages and legacy files',
    () async {
      final owner = base64Url.encode(utf8.encode('user-1')).replaceAll('=', '');
      for (final mode in AstrologyMode.values) {
        for (final languageCode in ['en', 'vi']) {
          for (final ownerUserId in ['user-1', 'user-2']) {
            await cache.write(
              ownerUserId: ownerUserId,
              mode: mode,
              languageCode: languageCode,
              transits: transits,
              fetchedAt: fetchedAt,
              contextKey: contextKey,
            );
          }
        }
        final prefix =
            '${directory.path}/upcoming_transits/${owner}_${mode.wireValue}';
        await File('${prefix}_en.json').copy('$prefix.json');
        await File('${prefix}_en.json').copy('${prefix}_en.json.pending');
      }
      expect(storedFiles(), hasLength(12));

      await cache.clearOwner(ownerUserId: 'user-1');

      for (final mode in AstrologyMode.values) {
        for (final languageCode in ['en', 'vi']) {
          expect(
            await readTransits(
              ownerUserId: 'user-1',
              mode: mode,
              languageCode: languageCode,
            ),
            isNull,
          );
          expect(
            await readTransits(
              ownerUserId: 'user-2',
              mode: mode,
              languageCode: languageCode,
            ),
            transits,
          );
        }
      }
      expect(storedFiles(), hasLength(4));
      expect(
        storedFiles().any(
          (file) => file.uri.pathSegments.last.startsWith('${owner}_'),
        ),
        isFalse,
      );
      expect(
        store.values.keys.where((key) => key.endsWith('user-1')),
        isEmpty,
        reason: 'the owner\'s key goes too, so no copy stays decryptable',
      );
    },
  );

  test('keeps the transits encrypted at rest', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );

    final files = storedFiles();
    expect(files, isNotEmpty);
    for (final file in files) {
      final raw = file.readAsStringSync();
      expect(raw, isNot(contains(transits.first.title)));
      expect(raw, isNot(contains(transits.first.id)));
    }
  });

  test('reads a corrupt file as a miss, and drops it', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    for (final file in storedFiles()) {
      file.writeAsStringSync('not an envelope');
    }

    expect(
      await readTransits(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      isNull,
    );
    expect(storedFiles(), isEmpty);
  });

  test('reads a file it can no longer decrypt as a miss', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    store.values.clear();

    expect(
      await cacheOver(store).read(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
        languageCode: 'en',
      ),
      isNull,
    );
  });

  test('clear drains an in-flight write and deletes pending files', () async {
    final gate = Completer<void>();
    final started = Completer<void>();
    var blocked = true;
    final delayed = UpcomingTransitFileCache(
      () async {
        if (blocked) {
          blocked = false;
          started.complete();
          await gate.future;
        }
        return directory;
      },
      ConversationCacheCipher(
        store,
        keyPrefix: UpcomingTransitFileCache.keyPrefix,
      ),
    );
    final writing = delayed.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    await started.future;
    final clearing = delayed.clearOwner(ownerUserId: 'user-1');
    gate.complete();
    await Future.wait([writing, clearing]);
    expect(storedFiles(), isEmpty);
    expect(store.values.keys.where((key) => key.endsWith('user-1')), isEmpty);
  });

  test('never touches the Conversation cache\'s key', () async {
    store.values['${ConversationCacheCipher.conversationKeyPrefix}user-1'] =
        'conversation-key';

    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: transits,
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );
    await cache.clearOwner(ownerUserId: 'user-1');

    expect(
      store.values['${ConversationCacheCipher.conversationKeyPrefix}user-1'],
      'conversation-key',
    );
  });

  test('round-trips times as the same device-local instants', () async {
    final transit = TransitEvent(
      id: 'utc-check',
      planet: transits.first.planet,
      type: TransitEventType.unknown,
      sign: transits.first.sign,
      nakshatra: '',
      occursAt: DateTime.utc(2026, 11, 27, 7).toLocal(),
      exitAt: DateTime.utc(2027, 1, 10, 12, 30).toLocal(),
    );
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
      transits: [transit],
      fetchedAt: fetchedAt,
      contextKey: contextKey,
    );

    final read = await readTransits(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      languageCode: 'en',
    );

    expect(read, [transit]);
    expect(read!.single.occursAt.isUtc, isFalse);
  });
}

final class _MemorySecureStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
