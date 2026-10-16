import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/data/conversation/datasources/conversation_isar_data_source.dart';
import 'package:lifelight/data/conversation/datasources/conversation_list_local_data_source.dart';
import 'package:lifelight/data/conversation/models/local/conversation_cache_record.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final packageConfig =
        jsonDecode(await File('.dart_tool/package_config.json').readAsString())
            as Map<String, dynamic>;
    final packages = packageConfig['packages'] as List<dynamic>;
    final package = packages.cast<Map<String, dynamic>>().firstWhere(
      (entry) => entry['name'] == 'isar_community_flutter_libs',
    );
    final packageRoot = Directory.fromUri(
      Uri.parse(package['rootUri'] as String),
    );
    final libraryRelativePath = switch (true) {
      _ when Platform.isMacOS => 'macos/libisar.dylib',
      _ when Platform.isLinux => 'linux/libisar.so',
      _ when Platform.isWindows => 'windows/libisar.dll',
      _ => throw UnsupportedError('Unsupported Isar test platform'),
    };
    final library = File(
      '${packageRoot.path}${Platform.pathSeparator}$libraryRelativePath',
    );
    if (!library.existsSync()) {
      throw StateError('Missing Isar test library: ${library.path}');
    }
    await Isar.initializeIsarCore(libraries: {Abi.current(): library.path});
  });

  late Directory directory;
  late Isar isar;
  late ConversationIsarDataSource cache;
  late _MemorySecureStore secureStore;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('conversation-cache-');
    isar = await Isar.open(
      [ConversationCacheRecordSchema],
      directory: directory.path,
      name: 'test-cache',
      inspector: false,
    );
    secureStore = _MemorySecureStore();
    cache = ConversationIsarDataSource(
      isar,
      cipher: ConversationCacheCipher(secureStore),
      clock: () => DateTime.utc(2026, 9, 16),
    );
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test('filters reads by owner', () async {
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: _entry('conversation-a', minute: 1),
    );

    expect(
      await cache.readConversation(
        ownerUserId: 'owner-b',
        conversationId: 'conversation-a',
      ),
      isNull,
    );
    expect(await cache.readRecent(ownerUserId: 'owner-b'), isEmpty);
    expect(
      (await cache.readRecent(ownerUserId: 'owner-a')).single.conversationId,
      'conversation-a',
    );
  });

  test('persists no plaintext marker in the Isar artifact', () async {
    const marker = 'CACHE_PLAINTEXT_MARKER_8fca0b0b';
    final summary = ConversationSummary(
      id: 'conversation-marker',
      title: marker,
      latestMessagePreview: marker,
      latestGenerationStatus: ConversationGenerationStatus.completed,
      hasUnreadReply: false,
      lastMessageAt: DateTime.utc(2026, 9, 16),
      createdAt: DateTime.utc(2026, 9, 15),
    );
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: ConversationCacheEntry(
        conversationId: 'conversation-marker',
        summary: summary,
        updatedAt: DateTime.utc(2026, 9, 16),
      ),
    );
    final path = directory.path;
    await isar.close();

    var markerFound = false;
    for (final entity in Directory(path).listSync()) {
      if (entity is File) {
        final content = utf8.decode(
          await entity.readAsBytes(),
          allowMalformed: true,
        );
        markerFound = markerFound || content.contains(marker);
      }
    }

    expect(markerFound, isFalse);
    isar = await Isar.open(
      [ConversationCacheRecordSchema],
      directory: path,
      name: 'test-cache',
      inspector: false,
    );
  });

  test('purges a legacy plaintext record instead of exposing it', () async {
    final record = ConversationCacheRecord()
      ..ownerUserId = 'owner-a'
      ..conversationId = 'conversation-legacy'
      ..hasSummary = true
      ..summaryTitle = 'LEGACY_PLAINTEXT_TITLE'
      ..summaryPreview = 'LEGACY_PLAINTEXT_PREVIEW'
      ..summaryGenerationStatus = 'completed'
      ..summaryHasUnreadReply = false
      ..lastMessageAt = DateTime.utc(2026, 9, 16)
      ..createdAt = DateTime.utc(2026, 9, 15)
      ..updatedAt = DateTime.utc(2026, 9, 16);
    await isar.writeTxn(() async {
      await isar.conversationCacheRecords.put(record);
    });

    expect(await cache.readRecent(ownerUserId: 'owner-a'), isEmpty);
    expect(await isar.conversationCacheRecords.where().findAll(), isEmpty);
  });

  test(
    'purges mixed plaintext and encrypted state atomically on read',
    () async {
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: _entry('conversation-mixed', minute: 1),
      );
      final record =
          (await isar.conversationCacheRecords.where().findAll()).single;
      await isar.writeTxn(() async {
        record.summaryPreview = 'MIXED_PLAINTEXT_PREVIEW';
        await isar.conversationCacheRecords.put(record);
      });

      expect(
        await cache.readConversation(
          ownerUserId: 'owner-a',
          conversationId: record.conversationId,
        ),
        isNull,
      );
      expect(await isar.conversationCacheRecords.where().findAll(), isEmpty);
    },
  );

  test('purges ciphertext after its owner key is missing', () async {
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: _entry('conversation-keyless', minute: 1),
    );
    await ConversationCacheCipher(
      secureStore,
    ).deleteKey(ownerUserId: 'owner-a');

    expect(await cache.readRecent(ownerUserId: 'owner-a'), isEmpty);
    expect(await isar.conversationCacheRecords.where().findAll(), isEmpty);
  });

  test('purges a cache record with a tampered envelope', () async {
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: _entry('conversation-tampered', minute: 1),
    );
    final record =
        (await isar.conversationCacheRecords.where().findAll()).single;
    await isar.writeTxn(() async {
      final envelope = record.summaryTitle!;
      record.summaryTitle = '${envelope.substring(0, envelope.length - 2)}AA';
      await isar.conversationCacheRecords.put(record);
    });

    expect(await cache.readRecent(ownerUserId: 'owner-a'), isEmpty);
    expect(await isar.conversationCacheRecords.where().findAll(), isEmpty);
  });

  test('leaves no partial row when secure key persistence fails', () async {
    final failingCache = ConversationIsarDataSource(
      isar,
      cipher: ConversationCacheCipher(_FailingWriteSecureStore()),
    );

    await failingCache.upsert(
      ownerUserId: 'owner-a',
      entry: _entry('conversation-failed', minute: 1),
    );

    expect(await isar.conversationCacheRecords.where().findAll(), isEmpty);
  });

  test('same-owner cache survives a data-source restart', () async {
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: _entry('conversation-restart', minute: 1),
    );
    cache = ConversationIsarDataSource(
      isar,
      cipher: ConversationCacheCipher(secureStore),
      clock: () => DateTime.utc(2026, 9, 16),
    );

    final restored = await cache.readConversation(
      ownerUserId: 'owner-a',
      conversationId: 'conversation-restart',
    );

    expect(restored?.summary?.title, 'Title conversation-restart');
  });

  test(
    'clears one owner without exposing or deleting another owner cache',
    () async {
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: _entry('conversation-a', minute: 1),
      );
      await cache.upsert(
        ownerUserId: 'owner-b',
        entry: _entry('conversation-b', minute: 2),
      );

      await cache.clearOwner(ownerUserId: 'owner-a');

      expect(await cache.readRecent(ownerUserId: 'owner-a'), isEmpty);
      expect(
        secureStore.values.keys,
        isNot(contains('app.conversation_cache_key.v1.owner-a')),
      );
      expect(
        (await cache.readRecent(ownerUserId: 'owner-b')).single.conversationId,
        'conversation-b',
      );
    },
  );

  test('keeps only the newest twenty conversations per owner', () async {
    for (var minute = 0; minute < 21; minute++) {
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: _entry('conversation-$minute', minute: minute),
      );
    }

    final entries = await cache.readRecent(ownerUserId: 'owner-a');
    expect(entries, hasLength(20));
    expect(
      entries.map((entry) => entry.conversationId),
      isNot(contains('conversation-0')),
    );
    expect(entries.first.conversationId, 'conversation-20');
  });

  test('summary refresh preserves the cached detail transcript', () async {
    final detailMessages = [_message('message-1', minute: 1)];
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: ConversationCacheEntry(
        conversationId: 'conversation-1',
        summary: _summary('conversation-1', minute: 1),
        detail: _detail('conversation-1', messages: detailMessages),
        messages: detailMessages,
        updatedAt: DateTime.utc(2026, 9, 16),
      ),
    );

    final refreshedSummary = _summary('conversation-1', minute: 2);
    await cache.upsertSummaries(
      ownerUserId: 'owner-a',
      summaries: [refreshedSummary],
    );

    final entry = await cache.readConversation(
      ownerUserId: 'owner-a',
      conversationId: 'conversation-1',
    );
    expect(entry!.summary!.id, refreshedSummary.id);
    expect(
      entry.summary!.lastMessageAt.toUtc(),
      refreshedSummary.lastMessageAt,
    );
    expect(
      entry.summary!.latestMessagePreview,
      refreshedSummary.latestMessagePreview,
    );
    expect(entry.detail!.messages.messages.map((message) => message.id), [
      'message-1',
    ]);
    expect(entry.messages.map((message) => message.content), [
      'Message message-1',
    ]);
  });

  test(
    'upsertSummaries evicts a stale summary-only record the fresh page '
    'no longer returns, but keeps one with a cached detail transcript',
    () async {
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: _entry('conversation-stale', minute: 1),
      );
      final detailMessages = [_message('message-1', minute: 2)];
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: ConversationCacheEntry(
          conversationId: 'conversation-detail',
          summary: _summary('conversation-detail', minute: 2),
          detail: _detail('conversation-detail', messages: detailMessages),
          messages: detailMessages,
          updatedAt: DateTime.utc(2026, 9, 16),
        ),
      );

      await cache.upsertSummaries(
        ownerUserId: 'owner-a',
        summaries: [_summary('conversation-fresh', minute: 3)],
      );

      final ids = (await cache.readRecent(
        ownerUserId: 'owner-a',
      )).map((entry) => entry.conversationId).toSet();
      expect(ids, isNot(contains('conversation-stale')));
      expect(ids, containsAll(['conversation-detail', 'conversation-fresh']));
    },
  );

  group('asked from a transit', () {
    final transit = ConversationTransit(
      eventId: 'evt-mars-leo',
      title: 'A changing rhythm around marriage',
      planet: AstrologyPlanet.mars,
      occursAt: DateTime.utc(2026, 3, 12, 2, 41),
      description: 'Mars enters Leo.',
    );
    const quote = 'QUOTE_PLAINTEXT_MARKER_5b1d Năng lượng của Sao Hỏa';

    test('keeps the transit and the quoted message across a restart', () async {
      final messages = [
        _message('message-1', minute: 1).copyWith(quote: quote),
        _message(
          'message-2',
          minute: 2,
          role: ConversationMessageRole.assistant,
        ),
      ];
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: ConversationCacheEntry(
          conversationId: 'conversation-transit',
          summary: _summary('conversation-transit', minute: 2),
          detail: _detail(
            'conversation-transit',
            messages: messages,
          ).copyWith(transit: transit),
          messages: messages,
          updatedAt: DateTime.utc(2026, 9, 16),
        ),
      );
      cache = ConversationIsarDataSource(
        isar,
        cipher: ConversationCacheCipher(secureStore),
        clock: () => DateTime.utc(2026, 9, 16),
      );

      final restored = await cache.readConversation(
        ownerUserId: 'owner-a',
        conversationId: 'conversation-transit',
      );

      expect(restored!.detail!.transit, transit);
      expect(restored.messages.first.quote, quote);
      expect(restored.messages.last.quote, isNull);
    });

    test('keeps the quote on an accepted seed', () async {
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: _entry('conversation-seed', minute: 1),
      );
      const seed = ConversationAcceptedSeed(
        conversationId: 'conversation-seed',
        userMessageId: 'user-message-1',
        assistantMessageId: 'assistant-message-1',
        clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
        userMessage: 'Is this a good time to start?',
        generationStatus: ConversationGenerationStatus.queued,
        latestEventSequence: 1,
        userQuote: quote,
      );
      await cache.upsertAcceptedSeed(
        ownerUserId: 'owner-a',
        seed: seed,
        updatedAt: DateTime.utc(2026, 9, 16, 1),
      );

      final entry = await cache.readConversation(
        ownerUserId: 'owner-a',
        conversationId: 'conversation-seed',
      );

      expect(entry!.acceptedSeed, seed);
    });

    test('stores no plaintext quote in the Isar artifact', () async {
      final messages = [
        _message('message-1', minute: 1).copyWith(quote: quote),
      ];
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: ConversationCacheEntry(
          conversationId: 'conversation-marker',
          summary: _summary('conversation-marker', minute: 1),
          detail: _detail('conversation-marker', messages: messages),
          messages: messages,
          updatedAt: DateTime.utc(2026, 9, 16),
        ),
      );
      final path = directory.path;
      await isar.close();

      var markerFound = false;
      for (final entity in Directory(path).listSync()) {
        if (entity is File) {
          final content = utf8.decode(
            await entity.readAsBytes(),
            allowMalformed: true,
          );
          markerFound =
              markerFound || content.contains('QUOTE_PLAINTEXT_MARKER');
        }
      }

      expect(markerFound, isFalse);
      isar = await Isar.open(
        [ConversationCacheRecordSchema],
        directory: path,
        name: 'test-cache',
        inspector: false,
      );
    });
  });

  test('keeps the newest twenty messages in chronological order', () async {
    final summary = _summary('conversation-1', minute: 25);
    final messages = [
      for (var minute = 0; minute < 25; minute++)
        _message('message-$minute', minute: minute),
    ];
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: ConversationCacheEntry(
        conversationId: 'conversation-1',
        summary: summary,
        detail: _detail('conversation-1', messages: messages),
        messages: messages,
        updatedAt: DateTime.utc(2026, 9, 16),
      ),
    );

    final entry = await cache.readConversation(
      ownerUserId: 'owner-a',
      conversationId: 'conversation-1',
    );
    expect(entry, isNotNull);
    expect(entry!.messages.map((message) => message.id), [
      for (var minute = 5; minute < 25; minute++) 'message-$minute',
    ]);
    expect(entry.detail!.messages.messages, entry.messages);
  });

  test('orders a same-timestamp turn as user then assistant', () async {
    // Real ids from conversation 613ab9d3, where the assistant UUID sorts
    // before the user UUID. Both rows of a turn share one server timestamp.
    final messages = [
      _message(
        '5b608f7b-e2eb-4a95-aa01-94711d823b70',
        minute: 1,
        role: ConversationMessageRole.assistant,
      ),
      _message('9aa55d06-33f2-499b-a41c-b768ef897dfb', minute: 1),
    ];
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: ConversationCacheEntry(
        conversationId: 'conversation-1',
        summary: _summary('conversation-1', minute: 1),
        detail: _detail('conversation-1', messages: messages),
        messages: messages,
        updatedAt: DateTime.utc(2026, 9, 16),
      ),
    );

    final entry = await cache.readConversation(
      ownerUserId: 'owner-a',
      conversationId: 'conversation-1',
    );
    expect(entry!.messages.map((message) => message.role), [
      ConversationMessageRole.user,
      ConversationMessageRole.assistant,
    ]);
  });

  test('keeps the cached transcript when an accepted seed arrives', () async {
    final summary = _summary('conversation-1', minute: 2);
    final messages = [
      _message('message-1', minute: 1),
      _message('message-2', minute: 2),
    ];
    await cache.upsert(
      ownerUserId: 'owner-a',
      entry: ConversationCacheEntry(
        conversationId: 'conversation-1',
        summary: summary,
        detail: _detail('conversation-1', messages: messages),
        messages: messages,
        olderCursor: 'older-1',
        hasOlderMessages: true,
        updatedAt: DateTime.utc(2026, 9, 16),
      ),
    );

    const seed = ConversationAcceptedSeed(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      userMessage: 'A pending follow-up',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
    await cache.upsertAcceptedSeed(
      ownerUserId: 'owner-a',
      seed: seed,
      updatedAt: DateTime.utc(2026, 9, 16, 1),
    );

    final entry = await cache.readConversation(
      ownerUserId: 'owner-a',
      conversationId: 'conversation-1',
    );
    expect(entry!.acceptedSeed, seed);
    expect(entry.summary!.id, summary.id);
    expect(entry.summary!.latestMessagePreview, summary.latestMessagePreview);
    expect(entry.summary!.lastMessageAt.toUtc(), summary.lastMessageAt);
    expect(entry.messages.map((message) => message.id), [
      'message-1',
      'message-2',
    ]);
    expect(entry.detail!.messages.messages, entry.messages);
    expect(entry.olderCursor, 'older-1');
    expect(entry.hasOlderMessages, isTrue);
  });

  test(
    'persists accepted seed without inventing a message timestamp',
    () async {
      const seed = ConversationAcceptedSeed(
        conversationId: 'conversation-1',
        userMessageId: 'user-message-1',
        assistantMessageId: 'assistant-message-1',
        clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
        userMessage: 'A pending question',
        generationStatus: ConversationGenerationStatus.queued,
        latestEventSequence: 1,
      );
      await cache.upsert(
        ownerUserId: 'owner-a',
        entry: ConversationCacheEntry(
          conversationId: seed.conversationId,
          acceptedSeed: seed,
          updatedAt: DateTime.utc(2026, 9, 16),
        ),
      );

      final entry = await cache.readConversation(
        ownerUserId: 'owner-a',
        conversationId: seed.conversationId,
      );
      final record =
          (await isar.conversationCacheRecords.where().findAll()).single;
      expect(entry!.acceptedSeed, seed);
      expect(entry.messages, isEmpty);
      expect(record.createdAt, isNull);
      expect(record.updatedAt.toUtc(), DateTime.utc(2026, 9, 16));
      expect(await cache.readRecent(ownerUserId: 'owner-a'), isEmpty);
    },
  );

  test(
    'imports legacy summaries and deletes the old payload after commit',
    () async {
      final store = _MemorySecureStore({
        'app.conversation_list_cache': jsonEncode({
          'version': 1,
          'ownerUserId': 'owner-a',
          'conversations': [_summaryJson('conversation-legacy')],
        }),
      });
      final reader = ConversationListLocalDataSource(store);
      final importingCache = ConversationIsarDataSource(
        isar,
        cipher: ConversationCacheCipher(store),
        legacyReader: reader,
      );

      await importingCache.importLegacySummaries(ownerUserId: 'owner-a');

      expect(
        (await importingCache.readRecent(
          ownerUserId: 'owner-a',
        )).single.summary!.id,
        'conversation-legacy',
      );
      expect(store.values.keys, [startsWith('app.conversation_cache_key.v1.')]);
      expect(store.deleted, contains('app.conversation_list_cache'));
    },
  );

  test(
    'logout clears legacy summaries before they can be imported again',
    () async {
      final store = _MemorySecureStore({
        'app.conversation_list_cache': jsonEncode({
          'version': 1,
          'ownerUserId': 'owner-a',
          'conversations': [_summaryJson('conversation-legacy')],
        }),
      });
      final ownerCache = ConversationIsarDataSource(
        isar,
        cipher: ConversationCacheCipher(store),
        legacyReader: ConversationListLocalDataSource(store),
      );
      await ownerCache.clearOwner(ownerUserId: 'owner-a');
      await ownerCache.importLegacySummaries(ownerUserId: 'owner-a');
      expect(await ownerCache.readRecent(ownerUserId: 'owner-a'), isEmpty);
      expect(store.values, isEmpty);
    },
  );

  test('deletes corrupt legacy payload and behaves as a cache miss', () async {
    final store = _MemorySecureStore({
      'app.conversation_list_cache': '{invalid-json',
    });
    final importingCache = ConversationIsarDataSource(
      isar,
      cipher: ConversationCacheCipher(store),
      legacyReader: ConversationListLocalDataSource(store),
    );

    await importingCache.importLegacySummaries(ownerUserId: 'owner-a');

    expect(await importingCache.readRecent(ownerUserId: 'owner-a'), isEmpty);
    expect(store.values, isEmpty);
    expect(store.deleted, contains('app.conversation_list_cache'));
  });

  test('deletes a cache record with an unknown persisted enum', () async {
    final record = ConversationCacheRecord()
      ..ownerUserId = 'owner-a'
      ..conversationId = 'conversation-corrupt'
      ..hasSummary = true
      ..summaryTitle = 'Corrupt'
      ..summaryPreview = 'Corrupt'
      ..summaryGenerationStatus = 'new-status'
      ..summaryHasUnreadReply = false
      ..lastMessageAt = DateTime.utc(2026, 9, 16)
      ..createdAt = DateTime.utc(2026, 9, 15)
      ..updatedAt = DateTime.utc(2026, 9, 16);
    await isar.writeTxn(() async {
      await isar.conversationCacheRecords.put(record);
    });

    expect(
      await cache.readConversation(
        ownerUserId: 'owner-a',
        conversationId: 'conversation-corrupt',
      ),
      isNull,
    );
    expect(await isar.conversationCacheRecords.where().findAll(), isEmpty);
  });

  for (final corruptField in const ['mode', 'personaId', 'language']) {
    test('deletes cached detail with unknown $corruptField', () async {
      final record = ConversationCacheRecord()
        ..ownerUserId = 'owner-a'
        ..conversationId = 'conversation-corrupt'
        ..hasDetail = true
        ..summaryTitle = 'Corrupt'
        ..lastMessageAt = DateTime.utc(2026, 9, 16)
        ..createdAt = DateTime.utc(2026, 9, 15)
        ..detailMode = corruptField == 'mode' ? 'future-mode' : 'western'
        ..detailPersonaId = corruptField == 'personaId'
            ? 'future-persona'
            : 'digital-soulmate'
        ..detailLanguage = corruptField == 'language' ? 'xx' : 'en'
        ..updatedAt = DateTime.utc(2026, 9, 16);
      await isar.writeTxn(() async {
        await isar.conversationCacheRecords.put(record);
      });

      expect(
        await cache.readConversation(
          ownerUserId: 'owner-a',
          conversationId: 'conversation-corrupt',
        ),
        isNull,
      );
      expect(await isar.conversationCacheRecords.where().findAll(), isEmpty);
    });
  }
}

ConversationCacheEntry _entry(String id, {required int minute}) =>
    ConversationCacheEntry(
      conversationId: id,
      summary: _summary(id, minute: minute),
      updatedAt: DateTime.utc(2026, 9, 16, 0, minute),
    );

ConversationSummary _summary(String id, {required int minute}) =>
    ConversationSummary(
      id: id,
      title: 'Title $id',
      latestMessagePreview: 'Preview $id',
      latestGenerationStatus: ConversationGenerationStatus.completed,
      hasUnreadReply: false,
      lastMessageAt: DateTime.utc(2026, 9, 16, 0, minute),
      createdAt: DateTime.utc(2026, 9, 15),
    );

Map<String, dynamic> _summaryJson(String id) => {
  'id': id,
  'title': 'Legacy title',
  'latestMessagePreview': 'Legacy preview',
  'latestGenerationStatus': 'completed',
  'hasUnreadReply': false,
  'lastMessageAt': '2026-09-16T00:00:00.000Z',
  'createdAt': '2026-09-15T00:00:00.000Z',
};

ConversationDetail _detail(
  String id, {
  required List<ConversationMessage> messages,
}) => ConversationDetail(
  id: id,
  title: 'Title $id',
  settings: const ConversationSettings(
    mode: AstrologyMode.western,
    personaId: ConversationPersona.digitalSoulmate,
    language: ConversationLanguage.en,
  ),
  messages: ConversationMessagePage(
    messages: messages,
    startCursor: null,
    endCursor: 'older-cursor',
    hasNextPage: true,
    hasPreviousPage: false,
  ),
  lastMessageAt: messages.last.createdAt,
  createdAt: DateTime.utc(2026, 9, 15),
);

ConversationMessage _message(
  String id, {
  required int minute,
  ConversationMessageRole role = ConversationMessageRole.user,
}) => ConversationMessage(
  id: id,
  role: role,
  content: 'Message $id',
  status: ConversationMessageStatus.completed,
  isComplete: true,
  createdAt: DateTime.utc(2026, 9, 16, 0, minute),
  latestEventSequence: 0,
);

final class _MemorySecureStore implements SecureStore {
  _MemorySecureStore([Map<String, String>? initialValues])
    : values = {...?initialValues};

  final Map<String, String> values;
  final List<String> deleted = [];

  @override
  Future<void> delete(String key) async {
    deleted.add(key);
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final class _FailingWriteSecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('secure storage unavailable');
}
