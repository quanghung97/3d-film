import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/conversation/datasources/conversation_list_local_data_source.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';

void main() {
  test('writes at most 20 summaries sorted by activity and id', () async {
    final secureStore = _MemorySecureStore();
    final dataSource = ConversationListLocalDataSource(secureStore);
    final summaries = List.generate(
      25,
      (index) => _summary(
        id: 'conversation-$index',
        lastMessageAt: DateTime.utc(
          2026,
        ).add(Duration(days: index == 24 ? 23 : index)),
      ),
    );

    await dataSource.write(ownerUserId: 'user-1', conversations: summaries);

    final payload =
        jsonDecode(secureStore.values.values.single) as Map<String, dynamic>;
    final cachedIds = (payload['conversations'] as List<dynamic>)
        .map((item) => (item as Map<String, dynamic>)['id'] as String)
        .toList();

    expect(cachedIds, [
      'conversation-24',
      ...List.generate(19, (index) => 'conversation-${23 - index}'),
    ]);
    expect(payload['version'], 1);
    expect(payload['ownerUserId'], 'user-1');
  });

  test(
    'breaks equal activity timestamps by descending conversation id',
    () async {
      final secureStore = _MemorySecureStore();
      final dataSource = ConversationListLocalDataSource(secureStore);
      final activity = DateTime.utc(2026, 9, 15, 10);

      await dataSource.write(
        ownerUserId: 'user-1',
        conversations: [
          _summary(id: 'conversation-a', lastMessageAt: activity),
          _summary(id: 'conversation-c', lastMessageAt: activity),
          _summary(id: 'conversation-b', lastMessageAt: activity),
        ],
      );

      final payload =
          jsonDecode(secureStore.values.values.single) as Map<String, dynamic>;
      final cachedIds = (payload['conversations'] as List<dynamic>)
          .map((item) => (item as Map<String, dynamic>)['id'] as String)
          .toList();

      expect(cachedIds, ['conversation-c', 'conversation-b', 'conversation-a']);
    },
  );

  test('reads and maps a same-owner payload to a non-paginated page', () async {
    final secureStore = _MemorySecureStore();
    final dataSource = ConversationListLocalDataSource(secureStore);
    await dataSource.write(
      ownerUserId: 'user-1',
      conversations: [
        _summary(
          id: 'conversation-1',
          title: 'Morning guidance',
          latestMessagePreview: 'Focus on one step.',
        ),
      ],
    );

    final page = await dataSource.read(ownerUserId: 'user-1');

    expect(page, isNotNull);
    expect(page!.conversations.single.id, 'conversation-1');
    expect(page.conversations.single.title, 'Morning guidance');
    expect(
      page.conversations.single.latestMessagePreview,
      'Focus on one step.',
    );
    expect(page.endCursor, isNull);
    expect(page.hasNextPage, isFalse);
  });

  test(
    'invalidates and misses when the payload belongs to another owner',
    () async {
      final secureStore = _MemorySecureStore();
      final dataSource = ConversationListLocalDataSource(secureStore);
      await dataSource.write(
        ownerUserId: 'user-1',
        conversations: [_summary(id: 'conversation-1')],
      );
      final key = secureStore.values.keys.single;

      final page = await dataSource.read(ownerUserId: 'user-2');

      expect(page, isNull);
      expect(secureStore.values, isEmpty);
      expect(secureStore.deleted, contains(key));
    },
  );

  test('invalidates and misses when the payload is corrupt', () async {
    final secureStore = _MemorySecureStore();
    final dataSource = ConversationListLocalDataSource(secureStore);
    await dataSource.write(
      ownerUserId: 'user-1',
      conversations: [_summary(id: 'conversation-1')],
    );
    final key = secureStore.values.keys.single;
    secureStore.values[key] = 'not-json';

    final page = await dataSource.read(ownerUserId: 'user-1');

    expect(page, isNull);
    expect(secureStore.values, isEmpty);
    expect(secureStore.deleted, contains(key));
  });

  test(
    'invalidates and misses when the payload version is unsupported',
    () async {
      final secureStore = _MemorySecureStore();
      final dataSource = ConversationListLocalDataSource(secureStore);
      await dataSource.write(
        ownerUserId: 'user-1',
        conversations: [_summary(id: 'conversation-1')],
      );
      final key = secureStore.values.keys.single;
      final payload =
          jsonDecode(secureStore.values[key]!) as Map<String, dynamic>;
      payload['version'] = 2;
      secureStore.values[key] = jsonEncode(payload);

      final page = await dataSource.read(ownerUserId: 'user-1');

      expect(page, isNull);
      expect(secureStore.values, isEmpty);
      expect(secureStore.deleted, contains(key));
    },
  );

  test('does not throw when writing to secure storage fails', () async {
    final dataSource = ConversationListLocalDataSource(_FailingWriteStore());

    await expectLater(
      dataSource.write(
        ownerUserId: 'user-1',
        conversations: [_summary(id: 'conversation-1')],
      ),
      completes,
    );
  });
}

ConversationSummary _summary({
  required String id,
  String title = 'Conversation',
  String latestMessagePreview = 'Preview',
  DateTime? lastMessageAt,
}) {
  return ConversationSummary(
    id: id,
    title: title,
    latestMessagePreview: latestMessagePreview,
    latestGenerationStatus: ConversationGenerationStatus.completed,
    hasUnreadReply: false,
    lastMessageAt: lastMessageAt ?? DateTime.utc(2026),
    createdAt: DateTime.utc(2025, 12, 31),
  );
}

final class _MemorySecureStore implements SecureStore {
  final Map<String, String> values = {};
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

final class _FailingWriteStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) => Future.error(Exception());
}
