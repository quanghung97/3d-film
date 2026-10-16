import 'package:isar_community/isar.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/core/storage/owner_write_fence.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/data/conversation/datasources/conversation_list_local_data_source.dart';
import 'package:lifelight/data/conversation/models/local/conversation_cache_record.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';

/// Isar-backed owner-scoped Conversation cache.
///
/// This source exposes domain values only. Isar records are an implementation
/// detail and all writes that can evict records share one transaction.
final class ConversationIsarDataSource implements IConversationCache {
  /// Creates a cache using an already-open Isar instance.
  ConversationIsarDataSource(
    this._isar, {
    required this._cipher,
    DateTime Function()? clock,
    this._legacyReader,
  }) : _clock = clock ?? DateTime.now;

  /// Maximum number of cached conversations per owner.
  static const maxCachedConversations = 20;

  /// Maximum number of newest messages persisted in one conversation.
  static const maxCachedMessages = 20;

  final Isar _isar;
  final ConversationCacheCipher _cipher;
  final DateTime Function() _clock;
  final ConversationListLocalDataSource? _legacyReader;
  final _fence = OwnerWriteFence();

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async {
    late List<ConversationCacheRecord> records;
    try {
      records = await _isar.conversationCacheRecords.where().findAll();
    } on Object {
      return null;
    }
    final record = records.firstWhereOrNull(
      (candidate) =>
          candidate.ownerUserId == ownerUserId &&
          candidate.conversationId == conversationId,
    );
    if (record == null) return null;

    try {
      return await _toEntry(record, ownerUserId);
    } on Object {
      await _deleteRecord(record.id);
      return null;
    }
  }

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async {
    late List<ConversationCacheRecord> allRecords;
    try {
      allRecords = await _isar.conversationCacheRecords.where().findAll();
    } on Object {
      return const <ConversationCacheEntry>[];
    }
    final records = allRecords
        .where((record) => record.ownerUserId == ownerUserId)
        .toList(growable: true);
    final invalidIds = <int>[];
    final entries = <ConversationCacheEntry>[];
    for (final record in records) {
      try {
        final entry = await _toEntry(record, ownerUserId);
        if (entry.summary != null) entries.add(entry);
      } on Object {
        invalidIds.add(record.id);
      }
    }
    if (invalidIds.isNotEmpty) {
      try {
        await _isar.writeTxn(() async {
          await _isar.conversationCacheRecords.deleteAll(invalidIds);
        });
      } on Object {
        // Cache cleanup is best effort and must never block the transcript.
      }
    }
    entries.sort(_compareEntries);
    return entries.take(maxCachedConversations).toList(growable: false);
  }

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) => _fence.write(
    ownerUserId,
    () => _upsert(ownerUserId: ownerUserId, entry: entry),
  );

  Future<void> _upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {
    final normalized = _normalizeEntry(entry);
    try {
      await _isar.writeTxn(() async {
        final records = await _isar.conversationCacheRecords.where().findAll();
        final existing = records.firstWhereOrNull(
          (record) =>
              record.ownerUserId == ownerUserId &&
              record.conversationId == entry.conversationId,
        );
        final record = await _toRecord(ownerUserId, normalized, existing?.id);
        await _isar.conversationCacheRecords.put(record);

        final ownerRecords =
            records
                .where(
                  (candidate) =>
                      candidate.ownerUserId == ownerUserId &&
                      candidate.id != record.id,
                )
                .toList(growable: true)
              ..add(record);
        ownerRecords.sort(_compareRecords);
        final evictedIds = ownerRecords
            .skip(maxCachedConversations)
            .map((candidate) => candidate.id)
            .toList(growable: false);
        if (evictedIds.isNotEmpty) {
          await _isar.conversationCacheRecords.deleteAll(evictedIds);
        }
      });
    } on Object {
      // Cache persistence is an optimization and must not fail chat.
    }
  }

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) => _fence.write(
    ownerUserId,
    () => _upsertSummaries(ownerUserId: ownerUserId, summaries: summaries),
  );

  Future<void> _upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {
    if (summaries.isEmpty) return;
    try {
      await _isar.writeTxn(() async {
        final records = await _isar.conversationCacheRecords.where().findAll();
        for (final summary in summaries) {
          final existing = records.firstWhereOrNull(
            (record) =>
                record.ownerUserId == ownerUserId &&
                record.conversationId == summary.id,
          );
          final existingEntry = existing == null
              ? null
              : await _toEntry(existing, ownerUserId);
          final entry = ConversationCacheEntry(
            conversationId: summary.id,
            updatedAt: _clock().toUtc(),
            summary: summary,
            detail: existingEntry?.detail,
            messages: existingEntry?.messages ?? const [],
            olderCursor: existingEntry?.olderCursor,
            hasOlderMessages: existingEntry?.hasOlderMessages ?? false,
            acceptedSeed: existingEntry?.acceptedSeed,
          );
          await _isar.conversationCacheRecords.put(
            await _toRecord(ownerUserId, entry, existing?.id),
          );
        }

        // Reconcile: a fresh authoritative page no longer returning a
        // conversation means it's gone (deleted/archived/fallen out of the
        // owner's recent window). Drop cached records with nothing else
        // worth keeping so they cannot resurface as stale/phantom entries
        // through readRecent's next cold-start paint.
        final fetchedIds = summaries.map((summary) => summary.id).toSet();
        final staleIds = records
            .where(
              (record) =>
                  record.ownerUserId == ownerUserId &&
                  !record.hasDetail &&
                  record.acceptedSeed == null &&
                  !fetchedIds.contains(record.conversationId),
            )
            .map((record) => record.id)
            .toList(growable: false);
        if (staleIds.isNotEmpty) {
          await _isar.conversationCacheRecords.deleteAll(staleIds);
        }

        await _evictOwnerRecords(ownerUserId);
      });
    } on Object {
      // Cache persistence is an optimization and must not fail its caller.
    }
  }

  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) => _fence.write(
    ownerUserId,
    () => _upsertAcceptedSeed(
      ownerUserId: ownerUserId,
      seed: seed,
      updatedAt: updatedAt,
    ),
  );

  Future<void> _upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {
    try {
      await _isar.writeTxn(() async {
        final records = await _isar.conversationCacheRecords.where().findAll();
        final existing = records.firstWhereOrNull(
          (record) =>
              record.ownerUserId == ownerUserId &&
              record.conversationId == seed.conversationId,
        );
        final existingEntry = existing == null
            ? null
            : await _toEntry(existing, ownerUserId);
        final entry = ConversationCacheEntry(
          conversationId: seed.conversationId,
          updatedAt: updatedAt.toUtc(),
          summary: existingEntry?.summary,
          detail: existingEntry?.detail,
          messages: existingEntry?.messages ?? const [],
          olderCursor: existingEntry?.olderCursor,
          hasOlderMessages: existingEntry?.hasOlderMessages ?? false,
          acceptedSeed: seed,
        );
        await _isar.conversationCacheRecords.put(
          await _toRecord(ownerUserId, _normalizeEntry(entry), existing?.id),
        );
        await _evictOwnerRecords(ownerUserId);
      });
    } on Object {
      // Cache persistence is an optimization and must not fail chat.
    }
  }

  @override
  Future<void> clearOwner({required String ownerUserId}) =>
      _fence.clear(ownerUserId, () => _clearOwner(ownerUserId));

  Future<void> _clearOwner(String ownerUserId) async {
    try {
      // The old unencrypted summary payload is not owner-keyed.
      await _legacyReader?.clear();
    } on Object {
      // Independent of the encrypted records below.
    }
    try {
      await _cipher.deleteKey(ownerUserId: ownerUserId);
    } on Object {
      // Record deletion below still removes the sensitive material itself.
    }
    try {
      await _isar.writeTxn(() async {
        final ids = (await _isar.conversationCacheRecords.where().findAll())
            .where((record) => record.ownerUserId == ownerUserId)
            .map((record) => record.id)
            .toList(growable: false);
        if (ids.isNotEmpty) {
          await _isar.conversationCacheRecords.deleteAll(ids);
        }
      });
    } on Object {
      // Missing-key ciphertext is unreadable and will be purged on next read.
    }
  }

  /// Imports the old SecureStore summary payload once, then removes it only
  /// after the Isar transaction succeeds.
  Future<void> importLegacySummaries({required String ownerUserId}) =>
      _fence.write(ownerUserId, () => _importLegacySummaries(ownerUserId));

  Future<void> _importLegacySummaries(String ownerUserId) async {
    final reader = _legacyReader;
    if (reader == null) return;
    final page = await reader.read(ownerUserId: ownerUserId);
    if (page == null || page.conversations.isEmpty) return;

    final entries = page.conversations
        .map(
          (summary) => ConversationCacheEntry(
            conversationId: summary.id,
            summary: summary,
            updatedAt: _clock().toUtc(),
          ),
        )
        .toList(growable: false);
    try {
      await _isar.writeTxn(() async {
        final existing = await _isar.conversationCacheRecords.where().findAll();
        for (final entry in entries) {
          final current = existing.firstWhereOrNull(
            (record) =>
                record.ownerUserId == ownerUserId &&
                record.conversationId == entry.conversationId,
          );
          await _isar.conversationCacheRecords.put(
            await _toRecord(ownerUserId, entry, current?.id),
          );
        }
        final ownerRecords =
            (await _isar.conversationCacheRecords.where().findAll())
                .where((record) => record.ownerUserId == ownerUserId)
                .toList(growable: true)
              ..sort(_compareRecords);
        final evictedIds = ownerRecords
            .skip(maxCachedConversations)
            .map((record) => record.id)
            .toList(growable: false);
        if (evictedIds.isNotEmpty) {
          await _isar.conversationCacheRecords.deleteAll(evictedIds);
        }
      });
    } on Object {
      return;
    }
    await reader.clear();
  }

  Future<void> _evictOwnerRecords(String ownerUserId) async {
    final ownerRecords =
        (await _isar.conversationCacheRecords.where().findAll())
            .where((record) => record.ownerUserId == ownerUserId)
            .toList(growable: true)
          ..sort(_compareRecords);
    final evictedIds = ownerRecords
        .skip(maxCachedConversations)
        .map((record) => record.id)
        .toList(growable: false);
    if (evictedIds.isNotEmpty) {
      await _isar.conversationCacheRecords.deleteAll(evictedIds);
    }
  }

  Future<void> _deleteRecord(int id) async {
    try {
      await _isar.writeTxn(() async {
        await _isar.conversationCacheRecords.delete(id);
      });
    } on Object {
      // Corrupt-record cleanup is best effort.
    }
  }

  Future<ConversationCacheEntry> _toEntry(
    ConversationCacheRecord record,
    String ownerUserId,
  ) async {
    final title = record.summaryTitle == null
        ? null
        : await _decryptSensitive(
            ownerUserId: ownerUserId,
            value: record.summaryTitle!,
          );
    final preview = record.summaryPreview == null
        ? null
        : await _decryptSensitive(
            ownerUserId: ownerUserId,
            value: record.summaryPreview!,
          );
    final messages = <ConversationMessage>[];
    for (final message in record.messages) {
      messages.add(await _messageFromRecord(message, ownerUserId));
    }
    final acceptedSeed = record.acceptedSeed == null
        ? null
        : await _seedFromRecord(record.acceptedSeed!, ownerUserId);
    final summary = record.hasSummary
        ? ConversationSummary(
            id: record.conversationId,
            title: _required(title, 'summaryTitle'),
            latestMessagePreview: _required(preview, 'summaryPreview'),
            latestGenerationStatus: _generationStatus(
              record.summaryGenerationStatus,
            ),
            hasUnreadReply: record.summaryHasUnreadReply ?? false,
            lastMessageAt: _required(record.lastMessageAt, 'lastMessageAt'),
            createdAt: _required(record.createdAt, 'createdAt'),
          )
        : null;
    final detail = record.hasDetail
        ? ConversationDetail(
            id: record.conversationId,
            title: summary?.title ?? _required(title, 'title'),
            settings: ConversationSettings(
              mode: AstrologyMode.fromWireValue(
                _required(record.detailMode, 'detailMode'),
              ),
              personaId: ConversationPersona.fromWireValue(
                _required(record.detailPersonaId, 'detailPersonaId'),
              ),
              language: ConversationLanguage.fromWireValue(
                _required(record.detailLanguage, 'detailLanguage'),
              ),
              currentLatitude: record.detailCurrentLatitude,
              currentLongitude: record.detailCurrentLongitude,
            ),
            messages: ConversationMessagePage(
              messages: messages,
              startCursor: null,
              endCursor: record.olderCursor,
              hasNextPage: record.hasOlderMessages,
              hasPreviousPage: false,
            ),
            lastMessageAt: _required(record.lastMessageAt, 'lastMessageAt'),
            lastReadAt: record.detailLastReadAt,
            createdAt: _required(record.createdAt, 'createdAt'),
            transit: _transitFromRecord(record),
          )
        : null;
    return ConversationCacheEntry(
      conversationId: record.conversationId,
      summary: summary,
      detail: detail,
      messages: messages,
      olderCursor: record.olderCursor,
      hasOlderMessages: record.hasOlderMessages,
      acceptedSeed: acceptedSeed,
      updatedAt: record.updatedAt.toUtc(),
    );
  }

  ConversationCacheEntry _normalizeEntry(ConversationCacheEntry entry) {
    final messages = entry.messages.toList(growable: true)
      ..sort(_compareMessages);
    return entry.copyWith(
      messages: messages.length <= maxCachedMessages
          ? messages
          : messages.sublist(messages.length - maxCachedMessages),
      updatedAt: entry.updatedAt.toUtc(),
    );
  }

  Future<ConversationCacheRecord> _toRecord(
    String ownerUserId,
    ConversationCacheEntry entry,
    int? existingId,
  ) async {
    final summary = entry.summary;
    final detail = entry.detail;
    final record = ConversationCacheRecord()
      ..id = existingId ?? Isar.autoIncrement
      ..ownerUserId = ownerUserId
      ..conversationId = entry.conversationId
      ..summaryTitle = await _encryptNullable(
        ownerUserId,
        summary?.title ?? detail?.title,
      )
      ..summaryPreview = await _encryptNullable(
        ownerUserId,
        summary?.latestMessagePreview,
      )
      ..summaryGenerationStatus = summary == null
          ? null
          : _generationStatusName(summary.latestGenerationStatus)
      ..summaryHasUnreadReply = summary?.hasUnreadReply
      ..lastMessageAt = summary?.lastMessageAt ?? detail?.lastMessageAt
      ..createdAt = summary?.createdAt ?? detail?.createdAt
      ..hasSummary = summary != null
      ..hasDetail = detail != null
      ..detailMode = detail?.settings.mode.wireValue
      ..detailPersonaId = detail?.settings.personaId.wireValue
      ..detailLanguage = detail?.settings.language.wireValue
      ..detailCurrentLatitude = detail?.settings.currentLatitude
      ..detailCurrentLongitude = detail?.settings.currentLongitude
      ..detailLastReadAt = detail?.lastReadAt
      ..detailTransitEventId = detail?.transit?.eventId
      ..detailTransitTitle = detail?.transit?.title
      ..detailTransitPlanet = detail?.transit?.planet.wireValue
      ..detailTransitOccursAt = detail?.transit?.occursAt.toUtc()
      ..detailTransitDescription = detail?.transit?.description
      ..olderCursor = entry.olderCursor
      ..hasOlderMessages = entry.hasOlderMessages
      ..messages = await Future.wait(
        entry.messages.map((message) => _messageToRecord(message, ownerUserId)),
      )
      ..acceptedSeed = entry.acceptedSeed == null
          ? null
          : await _seedToRecord(entry.acceptedSeed!, ownerUserId)
      ..updatedAt = entry.updatedAt.toUtc();
    return record;
  }

  Future<ConversationCacheMessageRecord> _messageToRecord(
    ConversationMessage message,
    String ownerUserId,
  ) async => ConversationCacheMessageRecord()
    ..messageId = message.id
    ..role = _roleName(message.role)
    ..content = await _cipher.encrypt(
      ownerUserId: ownerUserId,
      plaintext: message.content,
    )
    ..status = _messageStatusName(message.status)
    ..isComplete = message.isComplete
    ..failureCode = message.failureCode
    ..replyToMessageId = message.replyToMessageId
    ..clientMessageId = message.clientMessageId
    ..createdAt = message.createdAt.toUtc()
    ..latestEventSequence = message.latestEventSequence
    ..quote = await _encryptNullable(ownerUserId, message.quote);

  Future<ConversationMessage> _messageFromRecord(
    ConversationCacheMessageRecord message,
    String ownerUserId,
  ) async => ConversationMessage(
    id: message.messageId,
    role: _role(message.role),
    content: await _decryptSensitive(
      ownerUserId: ownerUserId,
      value: message.content,
    ),
    status: _messageStatus(message.status),
    isComplete: message.isComplete,
    failureCode: message.failureCode,
    replyToMessageId: message.replyToMessageId,
    clientMessageId: message.clientMessageId,
    createdAt: _required(message.createdAt, 'message.createdAt'),
    latestEventSequence: message.latestEventSequence,
    quote: message.quote == null
        ? null
        : await _decryptSensitive(
            ownerUserId: ownerUserId,
            value: message.quote!,
          ),
  );

  Future<ConversationAcceptedSeedRecord> _seedToRecord(
    ConversationAcceptedSeed seed,
    String ownerUserId,
  ) async => ConversationAcceptedSeedRecord()
    ..conversationId = seed.conversationId
    ..userMessageId = seed.userMessageId
    ..assistantMessageId = seed.assistantMessageId
    ..clientMessageId = seed.clientMessageId
    ..userMessage = await _cipher.encrypt(
      ownerUserId: ownerUserId,
      plaintext: seed.userMessage,
    )
    ..generationStatus = _generationStatusName(seed.generationStatus)
    ..latestEventSequence = seed.latestEventSequence
    ..userQuote = await _encryptNullable(ownerUserId, seed.userQuote);

  Future<ConversationAcceptedSeed> _seedFromRecord(
    ConversationAcceptedSeedRecord seed,
    String ownerUserId,
  ) async => ConversationAcceptedSeed(
    conversationId: seed.conversationId,
    userMessageId: seed.userMessageId,
    assistantMessageId: seed.assistantMessageId,
    clientMessageId: seed.clientMessageId,
    userMessage: await _decryptSensitive(
      ownerUserId: ownerUserId,
      value: seed.userMessage,
    ),
    generationStatus: _generationStatus(seed.generationStatus),
    latestEventSequence: seed.latestEventSequence,
    userQuote: seed.userQuote == null
        ? null
        : await _decryptSensitive(
            ownerUserId: ownerUserId,
            value: seed.userQuote!,
          ),
  );

  int _compareEntries(
    ConversationCacheEntry first,
    ConversationCacheEntry second,
  ) {
    final firstDate = first.summary?.lastMessageAt ?? first.updatedAt;
    final secondDate = second.summary?.lastMessageAt ?? second.updatedAt;
    final activity = secondDate.compareTo(firstDate);
    if (activity != 0) return activity;
    return second.conversationId.compareTo(first.conversationId);
  }

  int _compareRecords(
    ConversationCacheRecord first,
    ConversationCacheRecord second,
  ) {
    final firstDate = first.lastMessageAt ?? first.updatedAt;
    final secondDate = second.lastMessageAt ?? second.updatedAt;
    final activity = secondDate.compareTo(firstDate);
    if (activity != 0) return activity;
    return second.conversationId.compareTo(first.conversationId);
  }

  int _compareMessages(ConversationMessage first, ConversationMessage second) {
    final createdAt = first.createdAt.compareTo(second.createdAt);
    if (createdAt != 0) return createdAt;
    // Both rows of one turn are persisted with a single server timestamp, so
    // createdAt ties on every turn. The question always precedes its reply;
    // id is only a last resort for a deterministic total order.
    if (first.role != second.role) {
      return first.role == ConversationMessageRole.user ? -1 : 1;
    }
    return first.id.compareTo(second.id);
  }

  ConversationGenerationStatus _generationStatus(String? value) =>
      switch (value) {
        'queued' => ConversationGenerationStatus.queued,
        'generating' => ConversationGenerationStatus.generating,
        'completed' => ConversationGenerationStatus.completed,
        'failed' => ConversationGenerationStatus.failed,
        _ => throw const FormatException('Unknown generation status'),
      };

  ConversationMessageRole _role(String value) => switch (value) {
    'user' => ConversationMessageRole.user,
    'assistant' => ConversationMessageRole.assistant,
    _ => throw const FormatException('Unknown message role'),
  };

  ConversationMessageStatus _messageStatus(String value) => switch (value) {
    'queued' => ConversationMessageStatus.queued,
    'generating' => ConversationMessageStatus.generating,
    'completed' => ConversationMessageStatus.completed,
    'failed' => ConversationMessageStatus.failed,
    _ => throw const FormatException('Unknown message status'),
  };

  String _generationStatusName(ConversationGenerationStatus value) =>
      switch (value) {
        ConversationGenerationStatus.queued => 'queued',
        ConversationGenerationStatus.generating => 'generating',
        ConversationGenerationStatus.completed => 'completed',
        ConversationGenerationStatus.failed => 'failed',
      };

  String _roleName(ConversationMessageRole value) => switch (value) {
    ConversationMessageRole.user => 'user',
    ConversationMessageRole.assistant => 'assistant',
  };

  String _messageStatusName(ConversationMessageStatus value) => switch (value) {
    ConversationMessageStatus.queued => 'queued',
    ConversationMessageStatus.generating => 'generating',
    ConversationMessageStatus.completed => 'completed',
    ConversationMessageStatus.failed => 'failed',
  };

  /// The cached transit, or null when the conversation has none. A record
  /// missing part of it is corrupt, like any other required detail field.
  ConversationTransit? _transitFromRecord(ConversationCacheRecord record) {
    final eventId = record.detailTransitEventId;
    if (eventId == null) return null;
    final planet = _required(record.detailTransitPlanet, 'detailTransitPlanet');
    return ConversationTransit(
      eventId: eventId,
      title: _required(record.detailTransitTitle, 'detailTransitTitle'),
      planet: AstrologyPlanet.values.firstWhere(
        (value) => value.wireValue == planet,
        orElse: () => AstrologyPlanet.unknown,
      ),
      occursAt: _required(
        record.detailTransitOccursAt,
        'detailTransitOccursAt',
      ).toUtc(),
      description: record.detailTransitDescription,
    );
  }

  Future<String?> _encryptNullable(String ownerUserId, String? value) async =>
      value == null
      ? null
      : _cipher.encrypt(ownerUserId: ownerUserId, plaintext: value);

  Future<String> _decryptSensitive({
    required String ownerUserId,
    required String value,
  }) => _cipher.decrypt(ownerUserId: ownerUserId, envelope: value);

  T _required<T>(T? value, String field) {
    if (value == null) throw FormatException('Missing $field');
    return value;
  }
}

extension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T value) test) {
    for (final value in this) {
      if (test(value)) return value;
    }
    return null;
  }
}
