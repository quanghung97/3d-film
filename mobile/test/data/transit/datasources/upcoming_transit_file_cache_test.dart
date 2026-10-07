import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/transit/datasources/upcoming_transit_file_cache.dart';
import 'package:lifelight/data/transit/models/local/upcoming_transit_cache_record.dart';
import 'package:lifelight/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_timing.dart';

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
      transits: events,
    );
    expect(
      await cache.read(ownerUserId: 'user-1', mode: AstrologyMode.western),
      events,
    );
  });

  test('reads version-2 records without timing as future', () {
    final old = transits.first.toCacheRecord().toJson()..remove('timing');
    final record = UpcomingTransitCacheRecord.fromJson({
      'version': 2,
      'transits': [old],
    });
    expect(record.version, UpcomingTransitCacheRecord.currentVersion);
    expect(
      record.transits.single.toEntity().timing,
      UpcomingTransitTiming.future,
    );
  });

  test('reads back exactly what it wrote', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.vedic,
      transits: transits,
    );

    final read = await cache.read(
      ownerUserId: 'user-1',
      mode: AstrologyMode.vedic,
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
        transits: [event],
      );

      final restored = await cache.read(
        ownerUserId: 'user-1',
        mode: AstrologyMode.western,
      );

      expect(restored!.single.why, event.why);
      expect(restored.single.exactAt, DateTime.utc(2026, 10, 4, 7).toLocal());
    },
  );

  test('a fresh cache, or a cleared one, is a miss', () async {
    expect(
      await cache.read(ownerUserId: 'user-1', mode: AstrologyMode.western),
      isNull,
    );
  });

  test('stores a quiet window as an empty list, not a miss', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      transits: const [],
    );

    expect(
      await cache.read(ownerUserId: 'user-1', mode: AstrologyMode.western),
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
      transits: western,
    );
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.vedic,
      transits: vedic,
    );
    await cache.write(
      ownerUserId: 'user-2',
      mode: AstrologyMode.western,
      transits: otherUser,
    );

    expect(
      await cache.read(ownerUserId: 'user-1', mode: AstrologyMode.western),
      western,
    );
    expect(
      await cache.read(ownerUserId: 'user-1', mode: AstrologyMode.vedic),
      vedic,
    );
    expect(
      await cache.read(ownerUserId: 'user-2', mode: AstrologyMode.western),
      otherUser,
    );
    expect(
      await cache.read(ownerUserId: 'user-2', mode: AstrologyMode.vedic),
      isNull,
    );
  });

  test('a write replaces what was stored', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      transits: transits,
    );
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      transits: [transits.last],
    );

    expect(
      await cache.read(ownerUserId: 'user-1', mode: AstrologyMode.western),
      [transits.last],
    );
  });

  test('clearing an owner removes every mode, and only theirs', () async {
    for (final mode in AstrologyMode.values) {
      await cache.write(ownerUserId: 'user-1', mode: mode, transits: transits);
    }
    await cache.write(
      ownerUserId: 'user-2',
      mode: AstrologyMode.western,
      transits: transits,
    );

    await cache.clearOwner(ownerUserId: 'user-1');

    for (final mode in AstrologyMode.values) {
      expect(await cache.read(ownerUserId: 'user-1', mode: mode), isNull);
    }
    expect(
      await cache.read(ownerUserId: 'user-2', mode: AstrologyMode.western),
      transits,
    );
    expect(
      store.values.keys.where((key) => key.endsWith('user-1')),
      isEmpty,
      reason: 'the owner\'s key goes too, so no copy stays decryptable',
    );
  });

  test('keeps the transits encrypted at rest', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      transits: transits,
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
      transits: transits,
    );
    for (final file in storedFiles()) {
      file.writeAsStringSync('not an envelope');
    }

    expect(
      await cache.read(ownerUserId: 'user-1', mode: AstrologyMode.western),
      isNull,
    );
    expect(storedFiles(), isEmpty);
  });

  test('reads a file it can no longer decrypt as a miss', () async {
    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      transits: transits,
    );
    store.values.clear();

    expect(
      await cacheOver(
        store,
      ).read(ownerUserId: 'user-1', mode: AstrologyMode.western),
      isNull,
    );
  });

  test('never touches the Conversation cache\'s key', () async {
    store.values['${ConversationCacheCipher.conversationKeyPrefix}user-1'] =
        'conversation-key';

    await cache.write(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
      transits: transits,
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
      transits: [transit],
    );

    final read = await cache.read(
      ownerUserId: 'user-1',
      mode: AstrologyMode.western,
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
