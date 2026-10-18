import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/data/astrology/datasources/life_map_chart_isar_data_source.dart';
import 'package:lifelight/data/astrology/models/local/life_map_chart_cache_record.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:lifelight/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:lifelight/data/conversation/models/local/conversation_cache_record.dart';
import '../life_map_chart_cache_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeChartCacheIsar);
  late Directory directory;
  late Isar isar;
  late ChartCacheSecureStore store;
  late LifeMapChartIsarDataSource cache;
  LifeMapChartIsarDataSource createCache() => LifeMapChartIsarDataSource(
    isar,
    cipher: ConversationCacheCipher(
      store,
      keyPrefix: LifeMapChartIsarDataSource.keyPrefix,
    ),
  );
  Future<void> open() async {
    isar = await Isar.open(
      [ConversationCacheRecordSchema, LifeMapChartCacheRecordSchema],
      directory: directory.path,
      name: 'chart-test',
      inspector: false,
    );
    cache = createCache();
  }

  Future<void> write(
    String key, {
    String owner = 'owner-a',
    LifeMapChartResponse? response,
    int? generation,
  }) => cache.writeChart(
    ownerUserId: owner,
    cacheKey: key,
    response:
        response ?? LifeMapChartResponse.fromJson(chartCacheFixture('vedic')),
    ownerGeneration: generation ?? cache.ownerGeneration(owner),
  );
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('life-map-chart-cache-');
    store = ChartCacheSecureStore();
    await open();
  });
  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test(
    'persists both chart variants, nested meaning and minor periods across reopen',
    () async {
      for (final mode in ['vedic', 'western']) {
        await write(
          mode,
          response: LifeMapChartResponse.fromJson(chartCacheFixture(mode)),
        );
      }
      await cache.writeMinorPeriods(
        ownerUserId: 'owner-a',
        cacheKey: 'parent-a',
        response: PratyantardashaResponse.fromJson(minorCacheFixture()),
        ownerGeneration: 0,
      );
      await isar.close();
      await open();
      for (final mode in ['vedic', 'western']) {
        final result = await cache.readChart(
          ownerUserId: 'owner-a',
          cacheKey: mode,
        );
        expect(result, isNotNull);
        final chart = result!.toEntity()!;
        expect(chart.mode.name, mode);
        expect(chart.birthInfo!.place, 'PRIVATE_BIRTH_CITY');
        expect(chart.lifePeriods.single.start, DateTime.utc(2025));
        expect(chart.lifePeriods.single.children.single.meaning, {
          'en': 'CACHE_PRIVATE_MEANING',
          'vi': 'Tiểu vận',
        });
      }
      final minors = await cache.readMinorPeriods(
        ownerUserId: 'owner-a',
        cacheKey: 'parent-a',
      );
      expect(minors!.toEntity().single.meaning!['vi'], 'Tiểu tiểu vận');
      expect(
        await cache.readMinorPeriods(
          ownerUserId: 'owner-a',
          cacheKey: 'parent-b',
        ),
        isNull,
      );
    },
  );

  test(
    'distinguishes miss from valid null chart and empty minor periods',
    () async {
      expect(
        await cache.readChart(ownerUserId: 'owner-a', cacheKey: 'null'),
        isNull,
      );
      await write('null', response: const LifeMapChartResponse());
      final result = await cache.readChart(
        ownerUserId: 'owner-a',
        cacheKey: 'null',
      );
      expect(result, isNotNull);
      expect(result!.toEntity(), isNull);
      await cache.writeMinorPeriods(
        ownerUserId: 'owner-a',
        cacheKey: 'empty',
        response: const PratyantardashaResponse(pratyantardasas: []),
        ownerGeneration: 0,
      );
      expect(
        (await cache.readMinorPeriods(
          ownerUserId: 'owner-a',
          cacheKey: 'empty',
        ))!.toEntity(),
        isEmpty,
      );
    },
  );

  test('upserts unique owner and scope keys without crossing owners', () async {
    await write('scope');
    await write('scope');
    await write('other');
    expect(await isar.lifeMapChartCacheRecords.count(), 2);
    expect(
      await cache.readChart(ownerUserId: 'owner-b', cacheKey: 'scope'),
      isNull,
    );
    expect(
      await cache.readChart(ownerUserId: 'owner-a', cacheKey: 'missing-scope'),
      isNull,
    );
  });

  test(
    'encrypts the entire payload and treats corruption as a cache miss',
    () async {
      await write('chart');
      final record =
          (await isar.lifeMapChartCacheRecords.where().findAll()).single;
      expect(record.encryptedPayload, isNot(contains('PRIVATE_BIRTH_CITY')));
      expect(record.encryptedPayload, isNot(contains('CACHE_PRIVATE_MEANING')));
      await isar.close();
      for (final file in directory.listSync().whereType<File>()) {
        final content = utf8.decode(
          await file.readAsBytes(),
          allowMalformed: true,
        );
        expect(content, isNot(contains('PRIVATE_BIRTH_CITY')));
        expect(content, isNot(contains('CACHE_PRIVATE_MEANING')));
      }
      await open();
      await isar.writeTxn(() async {
        record.encryptedPayload = 'corrupt';
        await isar.lifeMapChartCacheRecords.put(record);
      });
      expect(
        await cache.readChart(ownerUserId: 'owner-a', cacheKey: 'chart'),
        isNull,
      );
    },
  );

  test('rejects an authenticated envelope with invalid chart shape', () async {
    final cipher = ConversationCacheCipher(
      store,
      keyPrefix: LifeMapChartIsarDataSource.keyPrefix,
    );
    final encrypted = await cipher.encrypt(
      ownerUserId: 'owner-a',
      plaintext: '{}',
    );
    await isar.writeTxn(() async {
      await isar.lifeMapChartCacheRecords.put(
        LifeMapChartCacheRecord()
          ..ownerUserId = 'owner-a'
          ..cacheKey = 'chart'
          ..encryptedPayload = encrypted,
      );
    });
    expect(
      await cache.readChart(ownerUserId: 'owner-a', cacheKey: 'chart'),
      isNull,
    );
  });

  test('clear deletes only owner rows and its separate key', () async {
    await write('chart');
    await write('chart', owner: 'owner-b');
    store.values['${ConversationCacheCipher.conversationKeyPrefix}owner-a'] =
        'conversation-key';
    final generation = cache.ownerGeneration('owner-a');
    await cache.clearOwner(ownerUserId: 'owner-a');
    expect(cache.ownerGeneration('owner-a'), greaterThan(generation));
    expect(
      await cache.readChart(ownerUserId: 'owner-a', cacheKey: 'chart'),
      isNull,
    );
    expect(
      await cache.readChart(ownerUserId: 'owner-b', cacheKey: 'chart'),
      isNotNull,
    );
    expect(
      store.values,
      isNot(contains('${LifeMapChartIsarDataSource.keyPrefix}owner-a')),
    );
    expect(
      store.values['${ConversationCacheCipher.conversationKeyPrefix}owner-a'],
      'conversation-key',
    );
  });

  test('clear fences queued writes and earlier network generations', () async {
    final entered = Completer<void>();
    final release = Completer<void>();
    final generation = cache.ownerGeneration('owner-a');
    final first = cache.writeChart(
      ownerUserId: 'owner-a',
      cacheKey: 'first',
      response: const LifeMapChartResponse(),
      ownerGeneration: generation,
      isCurrent: () async {
        if (!entered.isCompleted) entered.complete();
        await release.future;
        return true;
      },
    );
    await entered.future;
    final queued = write('queued', generation: generation);
    final clearing = cache.clearOwner(ownerUserId: 'owner-a');
    release.complete();
    await Future.wait([first, queued, clearing]);
    await write('late-network', generation: generation);
    expect(await isar.lifeMapChartCacheRecords.count(), 0);
    expect(
      store.values,
      isNot(contains('${LifeMapChartIsarDataSource.keyPrefix}owner-a')),
    );
    await write('new-session');
    expect(await isar.lifeMapChartCacheRecords.count(), 1);
  });

  test(
    'adds chart schema on reopen without changing existing conversation rows',
    () async {
      await isar.close(deleteFromDisk: true);
      isar = await Isar.open(
        [ConversationCacheRecordSchema],
        directory: directory.path,
        name: 'chart-test',
        inspector: false,
      );
      await isar.writeTxn(() async {
        await isar.conversationCacheRecords.put(
          ConversationCacheRecord()
            ..ownerUserId = 'owner-a'
            ..conversationId = 'conversation-retained',
        );
      });
      await isar.close();
      await open();
      await write('chart');
      expect(
        (await isar.conversationCacheRecords.where().findAll())
            .single
            .conversationId,
        'conversation-retained',
      );
      expect(await isar.lifeMapChartCacheRecords.count(), 1);
    },
  );
}
