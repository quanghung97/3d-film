import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/analytics/event_tracking_manager.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';
import 'package:lifelight/domain/conversation/entities/conversation_stream_event.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';

import '../../../support/conversation_location_test_doubles.dart';

void main() {
  test('treats stream EOF without a terminal event as reconnecting', () async {
    final repository = _Repository();
    final bloc = _createBloc(repository);
    addTearDown(() async {
      await bloc.close();
      await repository.controller.close();
    });

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    await repository.controller.close();
    await _settle();

    expect(
      bloc.state.connectionState,
      ConversationConnectionState.reconnecting,
    );
    expect(bloc.state.nonBlockingError, isA<AppFailure>());
  });

  test('keeps the terminal outcome when EOF arrives after done', () async {
    final repository = _Repository();
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();

    // Terminal event and EOF land in the same microtask drain, so the BLoC
    // queues `streamEnded` before it has finished applying `done`.
    bloc
      ..add(
        ConversationDetailEvent.streamEventReceived(
          ConversationDoneStreamEvent(
            sequence: 2,
            assistantMessageId: 'assistant-1',
            completedAt: DateTime.utc(2026, 9, 16, 1),
          ),
        ),
      )
      ..add(const ConversationDetailEvent.streamEnded('assistant-1'));
    await _settle();

    final message = bloc.state.conversation!.messages.messages.single;
    expect(message.status, ConversationMessageStatus.completed);
    expect(message.isComplete, isTrue);
    expect(bloc.state.connectionState, ConversationConnectionState.idle);
    expect(bloc.state.nonBlockingError, isNull);
  });

  test('pause is not overwritten by a queued EOF or failure', () async {
    final repository = _ReopeningRepository();
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    final opensAfterStart = repository.streamOpenCount;

    // Backgrounding cancels the stream; the socket's EOF and a transport error
    // are already queued behind it and must not revive the connection.
    bloc
      ..add(
        const ConversationDetailEvent.appLifecycleChanged(
          AppLifecycleState.paused,
        ),
      )
      ..add(const ConversationDetailEvent.streamEnded('assistant-1'))
      ..add(
        const ConversationDetailEvent.streamFailed(
          ConversationStreamException('socket closed by cancel'),
        ),
      );
    await _settle();

    expect(bloc.state.connectionState, ConversationConnectionState.idle);
    expect(bloc.state.nonBlockingError, isNull);

    // No reconnect may be scheduled while backgrounded.
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    expect(repository.streamOpenCount, opensAfterStart);
  }, timeout: const Timeout(Duration(seconds: 30)));

  test('increments the backoff once per failed reconnect cycle', () async {
    // The reconnect GET fails, so the cycle must produce exactly one attempt
    // increment. Two scheduling owners would jump 1s, 4s instead of 1s, 2s.
    final repository = _ReopeningRepository()..failDetailAfterFirst = true;
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();

    final waits = <Duration>[];
    for (var attempt = 0; attempt < 2; attempt++) {
      final detailsBefore = repository.detailCallCount;
      final start = DateTime.now();
      if (attempt == 0) {
        bloc.add(
          const ConversationDetailEvent.streamFailed(
            ConversationStreamException('transport down'),
          ),
        );
      }
      while (repository.detailCallCount == detailsBefore &&
          DateTime.now().difference(start) < const Duration(seconds: 12)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      waits.add(DateTime.now().difference(start));
    }

    // 1s then 2s. A double increment per cycle would make the second wait ~4s.
    expect(waits[0], lessThan(const Duration(milliseconds: 1500)));
    expect(waits[1], greaterThan(const Duration(milliseconds: 1500)));
    expect(waits[1], lessThan(const Duration(milliseconds: 3000)));
  }, timeout: const Timeout(Duration(seconds: 40)));

  test('foreground resume keeps the accumulated backoff', () async {
    final repository = _ReopeningRepository();
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();

    // One failure moves the backoff past its initial step.
    var opensBefore = repository.streamOpenCount;
    bloc.add(
      const ConversationDetailEvent.streamFailed(
        ConversationStreamException('transport down'),
      ),
    );
    var start = DateTime.now();
    while (repository.streamOpenCount == opensBefore &&
        DateTime.now().difference(start) < const Duration(seconds: 10)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    bloc
      ..add(
        const ConversationDetailEvent.appLifecycleChanged(
          AppLifecycleState.paused,
        ),
      )
      ..add(
        const ConversationDetailEvent.appLifecycleChanged(
          AppLifecycleState.resumed,
        ),
      );
    await _settle();

    // The next outage must continue the accumulated backoff, not restart at 1s.
    opensBefore = repository.streamOpenCount;
    start = DateTime.now();
    bloc.add(
      const ConversationDetailEvent.streamFailed(
        ConversationStreamException('transport down again'),
      ),
    );
    while (repository.streamOpenCount == opensBefore &&
        DateTime.now().difference(start) < const Duration(seconds: 10)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(
      DateTime.now().difference(start),
      greaterThan(const Duration(milliseconds: 1500)),
    );
  }, timeout: const Timeout(Duration(seconds: 40)));

  test('does not reset reconnect backoff on a detail fetch alone', () async {
    // Each reconnect performs a successful detail GET before reopening SSE.
    // If that success resets the attempt counter, the scheduled delay collapses
    // back to 1s instead of growing 1s, 2s, 4s.
    final repository = _ReopeningRepository();
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();

    // Measure the real wait between an SSE failure and the reconnect actually
    // reopening the stream. Reconnect fetches detail successfully first, so a
    // reset-on-detail-success pins every wait near 1s.
    final waits = <Duration>[];
    for (var attempt = 0; attempt < 2; attempt++) {
      final opensBefore = repository.streamOpenCount;
      final start = DateTime.now();
      bloc.add(
        const ConversationDetailEvent.streamFailed(
          ConversationStreamException('transport down'),
        ),
      );
      while (repository.streamOpenCount == opensBefore &&
          DateTime.now().difference(start) < const Duration(seconds: 10)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      waits.add(DateTime.now().difference(start));
    }

    expect(waits[0], lessThan(const Duration(milliseconds: 1500)));
    expect(waits[1], greaterThan(const Duration(milliseconds: 1500)));
    expect(waits[1], greaterThan(waits[0]));
  }, timeout: const Timeout(Duration(seconds: 30)));
}

ConversationDetailBloc _createBloc(IConversationRepository repository) =>
    ConversationDetailBloc(
      repository,
      _Cache(),
      FakeLocationManager(),
      testLanguageManager(),
      _Ids(),
      EventTrackingManager(const NoopAnalyticsService()),
      'user-1',
    );

Future<void> _settle() async {
  for (var index = 0; index < 8; index++) {
    await Future<void>.delayed(Duration.zero);
  }
}

final class _Repository implements IConversationRepository {
  @override
  Future<bool> hasUnreadReplies() async => false;

  // Closed by the test tear-down after the EOF assertion.
  // ignore: close_sinks
  final controller = StreamController<ConversationStreamEvent>();

  /// Number of times the BLoC opened an SSE subscription.
  int streamOpenCount = 0;

  @override
  Future<ConversationPage> getConversations({String? after, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async => _detail();

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) => throw UnimplementedError();

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) {
    streamOpenCount++;
    return controller.stream;
  }

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async {}

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async {}

  @override
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) => throw UnimplementedError();
}

/// Yields a fresh stream per subscribe so reconnects can actually reopen.
final class _ReopeningRepository implements IConversationRepository {
  @override
  Future<bool> hasUnreadReplies() async => false;

  int streamOpenCount = 0;

  /// Number of detail GETs served.
  int detailCallCount = 0;

  /// Makes every detail GET after the first one fail, so a reconnect cycle
  /// exercises the retain-cache failure path.
  bool failDetailAfterFirst = false;

  @override
  Future<ConversationPage> getConversations({String? after, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async {
    detailCallCount++;
    if (failDetailAfterFirst && detailCallCount > 1) {
      throw const ConversationStreamException('detail unavailable');
    }
    return _detail();
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) => throw UnimplementedError();

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) {
    streamOpenCount++;
    return StreamController<ConversationStreamEvent>().stream;
  }

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async {}

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async {}

  @override
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) => throw UnimplementedError();
}

final class _Cache implements IConversationCache {
  @override
  Future<void> clearOwner({required String ownerUserId}) async {}

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => null;

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => const [];

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}

  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {}
}

final class _Ids implements IClientMessageIdGenerator {
  @override
  String generate() => '550e8400-e29b-41d4-a716-446655440000';
}

ConversationDetail _detail() => ConversationDetail(
  id: 'conversation-1',
  title: 'Conversation',
  settings: const ConversationSettings(
    mode: AstrologyMode.western,
    personaId: ConversationPersona.digitalSoulmate,
    language: ConversationLanguage.en,
  ),
  messages: ConversationMessagePage(
    messages: [
      ConversationMessage(
        id: 'assistant-1',
        role: ConversationMessageRole.assistant,
        content: '',
        status: ConversationMessageStatus.generating,
        isComplete: false,
        createdAt: DateTime.utc(2026, 9, 16),
        latestEventSequence: 1,
      ),
    ],
    startCursor: null,
    endCursor: null,
    hasNextPage: false,
    hasPreviousPage: false,
  ),
  lastMessageAt: DateTime.utc(2026, 9, 16),
  createdAt: DateTime.utc(2026, 9, 16),
);
