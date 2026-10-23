import 'dart:async';

import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/analytics/event_tracking_manager.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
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
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';
import '../../../support/conversation_location_test_doubles.dart';
import '../../../support/test_auth_bloc.dart';

void main() {
  group('analytics', () {
    test('records an accepted question without its content', () async {
      final analytics = FakeAnalyticsService();
      final repository = _FakeConversationRepository()
        ..detail = _detail(messages: [_message('assistant-message-1')]);
      final bloc = _createBloc(
        repository,
        _FakeConversationCache(),
        eventTracking: EventTrackingManager(analytics),
      );
      addTearDown(bloc.close);

      bloc
        ..add(const ConversationDetailEvent.draftStarted())
        ..add(const ConversationDetailEvent.messageSubmitted('Where next?'));
      await _settle();

      expect(analytics.parametersOf(AnalyticsEvent.askQuestionSubmit), {
        'length': 11,
        'structure_ok': 'true',
      });
    });

    test('records a rejected malformed question without its content', () async {
      final analytics = FakeAnalyticsService();
      final repository = _FakeConversationRepository()
        ..createError = const AppFailure(AppFailureReason.contentTooShort);
      final bloc = _createBloc(
        repository,
        _FakeConversationCache(),
        eventTracking: EventTrackingManager(analytics),
      );
      addTearDown(bloc.close);

      bloc
        ..add(const ConversationDetailEvent.draftStarted())
        ..add(const ConversationDetailEvent.messageSubmitted('No'));
      await _settle();

      expect(analytics.parametersOf(AnalyticsEvent.askQuestionRejected), {
        'reason': 'contentTooShort',
      });
    });

    test(
      'records a quota rejection with the authoritative entitlement',
      () async {
        final analytics = FakeAnalyticsService();
        final authBloc = TestAuthBloc(
          user: const UserEntity(
            id: 'user-1',
            language: 'en',
            isNewUser: false,
            hasCompletedOnboarding: true,
          ),
          paymentState: const PaymentStateSnapshotEntity(
            entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
            conversationQuota: ConversationQuotaEntity(remaining: 0, limit: 1),
          ),
        );
        final repository = _FakeConversationRepository()
          ..createError = const AppFailure(AppFailureReason.quotaExhausted);
        final bloc = _createBloc(
          repository,
          _FakeConversationCache(),
          authBloc: authBloc,
          eventTracking: EventTrackingManager(analytics),
        );
        addTearDown(() async {
          await bloc.close();
          await authBloc.close();
        });

        bloc
          ..add(const ConversationDetailEvent.draftStarted())
          ..add(const ConversationDetailEvent.messageSubmitted('Where next?'));
        await _settle();

        expect(analytics.parametersOf(AnalyticsEvent.askQuotaExhausted), {
          'plan': 'free',
          'quota': 1,
        });
      },
    );
  });

  test(
    'renders cache before network and opens SSE after snapshot watermark',
    () async {
      final detail = _detail(
        messages: [
          _message(
            'assistant-1',
            status: ConversationMessageStatus.generating,
            content: '',
            latestSequence: 3,
          ),
        ],
        hasOlderMessages: true,
        olderCursor: 'older-1',
        latestSequence: 3,
      );
      final cache = _FakeConversationCache()
        ..cached = ConversationCacheEntry(
          conversationId: 'conversation-1',
          updatedAt: DateTime.utc(2026, 9, 16),
          detail: detail,
          messages: detail.messages.messages,
          olderCursor: 'older-cache',
          hasOlderMessages: true,
        );
      final repository = _FakeConversationRepository()..detail = detail;
      final bloc = _createBloc(repository, cache);
      addTearDown(() async {
        await bloc.close();
        await repository.closeStreams();
      });
      final states = <ConversationDetailState>[];
      final subscription = bloc.stream.listen(states.add);
      addTearDown(subscription.cancel);

      bloc.add(const ConversationDetailEvent.started('conversation-1'));
      await _settle();

      expect(
        states.any(
          (state) => state.snapshotSource == ConversationSnapshotSource.cache,
        ),
        isTrue,
      );
      expect(bloc.state.snapshotSource, ConversationSnapshotSource.network);
      expect(repository.detailCursors, [null]);
      expect(repository.streamAfter, [3]);
      expect(bloc.state.activeAssistantMessageId, 'assistant-1');
      expect(repository.readConversationIds, isEmpty);
    },
  );

  test('retains cached transcript when the authoritative load fails', () async {
    final cached = _detail(
      messages: [_message('assistant-1', content: 'cached answer')],
    );
    const error = AppFailure(AppFailureReason.network);
    final cache = _FakeConversationCache()
      ..cached = ConversationCacheEntry(
        conversationId: 'conversation-1',
        updatedAt: DateTime.utc(2026, 9, 16),
        detail: cached,
        messages: cached.messages.messages,
      );
    final repository = _FakeConversationRepository()..detailError = error;
    final bloc = _createBloc(repository, cache);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();

    expect(bloc.state.status, AppBlocStatus.success);
    expect(
      bloc.state.conversation?.messages.messages.single.content,
      'cached answer',
    );
    expect(identical(bloc.state.nonBlockingError, error), isTrue);
    expect(bloc.state.pageError, isNull);
  });

  test(
    'applies each sequence once and terminal events stop generation',
    () async {
      final detail = _detail(
        messages: [
          _message(
            'assistant-1',
            status: ConversationMessageStatus.generating,
            content: '',
            latestSequence: 1,
          ),
        ],
        latestSequence: 1,
      );
      final repository = _FakeConversationRepository()..detail = detail;
      final bloc = _createBloc(repository, _FakeConversationCache());
      addTearDown(() async {
        await bloc.close();
        await repository.closeStreams();
      });

      bloc.add(const ConversationDetailEvent.started('conversation-1'));
      await _settle();
      repository.streamControllers.single.add(
        const ConversationStatusStreamEvent(
          sequence: 2,
          assistantMessageId: 'assistant-1',
          status: ConversationMessageStatus.generating,
        ),
      );
      repository.streamControllers.single.add(
        const ConversationTextDeltaStreamEvent(
          sequence: 3,
          assistantMessageId: 'assistant-1',
          content: 'A',
        ),
      );
      repository.streamControllers.single.add(
        const ConversationTextDeltaStreamEvent(
          sequence: 3,
          assistantMessageId: 'assistant-1',
          content: 'duplicate',
        ),
      );
      repository.streamControllers.single.add(
        ConversationDoneStreamEvent(
          sequence: 4,
          assistantMessageId: 'assistant-1',
          completedAt: DateTime.utc(2026, 9, 16, 1),
        ),
      );
      await _settle();

      final message = bloc.state.conversation!.messages.messages.single;
      expect(message.content, 'A');
      expect(message.status, ConversationMessageStatus.completed);
      expect(message.isComplete, isTrue);
      expect(bloc.state.lastAppliedSequences['assistant-1'], 4);
      expect(bloc.state.activeAssistantMessageId, isNull);
      expect(bloc.state.connectionState, ConversationConnectionState.idle);
    },
  );

  test('serializes older-page requests and prepends unique messages', () async {
    final newest = _detail(
      messages: [
        _message('user-2', role: ConversationMessageRole.user, createdAt: 3),
        _message('assistant-2', createdAt: 4),
      ],
      hasOlderMessages: true,
      olderCursor: 'older-1',
    );
    final older = _detail(
      messages: [
        _message('user-1', role: ConversationMessageRole.user),
        _message('assistant-1', createdAt: 2),
      ],
    );
    final repository = _FakeConversationRepository()
      ..detail = newest
      ..olderDetail = older;
    final bloc = _createBloc(repository, _FakeConversationCache());
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    bloc.add(const ConversationDetailEvent.olderMessagesRequested());
    bloc.add(const ConversationDetailEvent.olderMessagesRequested());
    await _settle();

    expect(repository.detailCursors, [null, 'older-1']);
    expect(bloc.state.isLoadingOlder, isFalse);
    expect(bloc.state.hasOlderMessages, isFalse);
    expect(
      bloc.state.conversation?.messages.messages.map((message) => message.id),
      ['user-1', 'assistant-1', 'user-2', 'assistant-2'],
    );
  });

  test('orders a same-timestamp turn as user then assistant', () async {
    // The backend stamps both rows of one turn with a single `now`, so
    // `createdAt` ties and the tiebreak decides the order. These ids are the
    // real ones from conversation 613ab9d3: the assistant's UUID sorts before
    // the user's, so an id-only tiebreak renders the reply above the question.
    final newest = _detail(
      messages: [
        _message(
          '9aa55d06-33f2-499b-a41c-b768ef897dfb',
          role: ConversationMessageRole.user,
          createdAt: 3,
        ),
        _message('5b608f7b-e2eb-4a95-aa01-94711d823b70', createdAt: 3),
      ],
      hasOlderMessages: true,
      olderCursor: 'older-1',
    );
    final older = _detail(
      messages: [
        _message(
          '7124381e-1985-44e8-b7fd-ea915a445d38',
          role: ConversationMessageRole.user,
        ),
        _message('18860412-ceef-4a20-a524-8de7cf9a3eed'),
      ],
    );
    final repository = _FakeConversationRepository()
      ..detail = newest
      ..olderDetail = older;
    final bloc = _createBloc(repository, _FakeConversationCache());
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    bloc.add(const ConversationDetailEvent.olderMessagesRequested());
    await _settle();

    expect(
      bloc.state.conversation?.messages.messages
          .map((message) => message.role)
          .toList(),
      [
        ConversationMessageRole.user,
        ConversationMessageRole.assistant,
        ConversationMessageRole.user,
        ConversationMessageRole.assistant,
      ],
    );
  });

  test('offers a retry for a trailing unanswered user message', () async {
    // A failed generation is withheld from the payload, so an unanswered
    // trailing user message is what a failure looks like to this client.
    final repository = _FakeConversationRepository()
      ..detail = _detail(
        messages: [
          _message('user-1', role: ConversationMessageRole.user),
          _message('assistant-1', createdAt: 2),
          _message('user-2', role: ConversationMessageRole.user, createdAt: 3),
        ],
      );
    final bloc = _createBloc(repository, _FakeConversationCache());
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();

    expect(bloc.state.retryableUserMessage?.id, 'user-2');
  });

  test('does not offer a retry while a generation is still running', () async {
    final repository = _FakeConversationRepository()
      ..detail = _detail(
        messages: [
          _message('user-1', role: ConversationMessageRole.user),
          _message(
            'assistant-1',
            status: ConversationMessageStatus.generating,
            createdAt: 2,
          ),
        ],
      );
    final bloc = _createBloc(repository, _FakeConversationCache());
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();

    expect(bloc.state.retryableUserMessage, isNull);
  });

  test('re-runs a failed generation and reconciles the snapshot', () async {
    final repository = _FakeConversationRepository()
      ..detail = _detail(
        messages: [_message('user-1', role: ConversationMessageRole.user)],
      )
      ..sendResult = const SendMessageResult(
        conversationId: 'conversation-1',
        userMessageId: 'user-1',
        assistantMessageId: 'assistant-1',
        generationStatus: ConversationGenerationStatus.queued,
        latestEventSequence: 3,
      );
    final bloc = _createBloc(repository, _FakeConversationCache());
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    bloc.add(const ConversationDetailEvent.generationRetryRequested('user-1'));
    await _settle();

    expect(repository.retriedUserMessageIds, ['user-1']);
    // A reconcile must follow so the revived assistant row and its SSE
    // subscription come from the authoritative snapshot.
    expect(repository.detailCursors, [null, null]);
    expect(bloc.state.isSubmitting, isFalse);
  });

  test('never caches a failed assistant message', () async {
    // A live SSE error marks the message failed in memory; persisting it would
    // outlive the session as history the server no longer returns.
    final repository = _FakeConversationRepository()
      ..detail = _detail(
        messages: [
          _message('user-1', role: ConversationMessageRole.user),
          _message(
            'assistant-1',
            status: ConversationMessageStatus.queued,
            createdAt: 2,
            latestSequence: 1,
          ),
        ],
      );
    final cache = _FakeConversationCache();
    final bloc = _createBloc(repository, cache);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    repository.streamControllers.single.add(
      const ConversationErrorStreamEvent(
        assistantMessageId: 'assistant-1',
        sequence: 2,
        code: 'AI-001',
        partial: false,
        refunded: true,
      ),
    );
    await _settle();

    expect(
      bloc.state.conversation?.messages.messages.last.status,
      ConversationMessageStatus.failed,
    );
    expect(
      cache.writes.every(
        (entry) => entry.messages.every(
          (message) => message.status != ConversationMessageStatus.failed,
        ),
      ),
      isTrue,
    );
  });

  test('persists an accepted seed without rewriting the transcript', () async {
    final repository = _FakeConversationRepository()
      ..detail = _detail(messages: [_message('assistant-1')])
      ..sendResult = const SendMessageResult(
        conversationId: 'conversation-1',
        userMessageId: 'user-2',
        assistantMessageId: 'assistant-2',
        generationStatus: ConversationGenerationStatus.queued,
        latestEventSequence: 1,
      );
    final cache = _FakeConversationCache();
    final bloc = _createBloc(repository, cache);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    bloc.add(const ConversationDetailEvent.messageSubmitted('Follow up'));
    await _settle();

    expect(
      cache.seedWrites.map((seed) => seed.assistantMessageId),
      contains('assistant-2'),
    );
    expect(
      cache.writes.any(
        (entry) => entry.detail == null && entry.messages.isEmpty,
      ),
      isFalse,
    );
  });

  test('retries a failed follow-up with the same client id', () async {
    final repository = _FakeConversationRepository()
      ..detail = _detail(messages: [_message('assistant-1')])
      ..sendErrors.add(const AppFailure(AppFailureReason.network))
      ..sendResult = const SendMessageResult(
        conversationId: 'conversation-1',
        userMessageId: 'user-2',
        assistantMessageId: 'assistant-2',
        generationStatus: ConversationGenerationStatus.queued,
        latestEventSequence: 1,
      );
    final ids = _FakeClientMessageIdGenerator(
      '550e8400-e29b-41d4-a716-446655440000',
    );
    final bloc = _createBloc(repository, _FakeConversationCache(), ids: ids);
    addTearDown(bloc.close);

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    bloc.add(const ConversationDetailEvent.messageSubmitted('Try again'));
    await _settle();
    bloc.add(const ConversationDetailEvent.retryRequested());
    await _settle();

    expect(ids.generateCount, 1);
    expect(repository.sentInputs.map((input) => input.clientMessageId), [
      '550e8400-e29b-41d4-a716-446655440000',
      '550e8400-e29b-41d4-a716-446655440000',
    ]);
  });

  test(
    'ignores inactive, cancels on pause, and reconciles on resume',
    () async {
      final detail = _detail(
        messages: [
          _message(
            'assistant-1',
            status: ConversationMessageStatus.generating,
            content: '',
            latestSequence: 1,
          ),
        ],
        latestSequence: 1,
      );
      final repository = _FakeConversationRepository()..detail = detail;
      final bloc = _createBloc(repository, _FakeConversationCache());
      addTearDown(() async {
        await bloc.close();
        await repository.closeStreams();
      });

      bloc.add(const ConversationDetailEvent.started('conversation-1'));
      await _settle();
      bloc.add(
        const ConversationDetailEvent.appLifecycleChanged(
          AppLifecycleState.inactive,
        ),
      );
      await _settle();
      expect(repository.detailCursors, [null]);
      expect(repository.streamCancelCount, 0);

      bloc.add(
        const ConversationDetailEvent.appLifecycleChanged(
          AppLifecycleState.paused,
        ),
      );
      await _settle();
      expect(repository.streamCancelCount, 1);

      bloc.add(
        const ConversationDetailEvent.appLifecycleChanged(
          AppLifecycleState.resumed,
        ),
      );
      await _settle();
      expect(repository.detailCursors, [null, null]);
      expect(repository.streamAfter, [1, 1]);
    },
  );

  group('draft', () {
    test(
      'does not create a conversation while location permission is pending',
      () async {
        final permission = Completer<LocationPermissionState>();
        final location = FakeLocationManager()..pendingPermission = permission;
        final repository = _FakeConversationRepository()
          ..detail = _detail(messages: [_message('assistant-message-1')]);
        final bloc = _createBloc(
          repository,
          _FakeConversationCache(),
          location: location,
        );
        addTearDown(bloc.close);
        bloc.add(
          const ConversationDetailEvent.draftStarted(
            quote: 'Selected description',
          ),
        );
        bloc.add(const ConversationDetailEvent.locationPermissionRequested());
        await _settle();
        bloc.add(
          const ConversationDetailEvent.messageSubmitted('Prepared question'),
        );
        bloc.add(
          const ConversationDetailEvent.messageSubmitted(
            'Duplicate while native prompt is open',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 550));
        expect(repository.createdInputs, isEmpty);
        expect(bloc.state.pendingUserMessage, isNull);
        permission.complete(LocationPermissionState.whileInUse);
        await _settle();
        expect(repository.createdInputs, hasLength(1));
        expect(repository.createdInputs.single.quote, 'Selected description');
        expect(location.ensurePermissionCalls, 1);
      },
    );

    for (final permission in [
      LocationPermissionState.denied,
      LocationPermissionState.deniedForever,
    ]) {
      test(
        'does not send a first message after location $permission',
        () async {
          final repository = _FakeConversationRepository()
            ..detail = _detail(messages: [_message('assistant-message-1')]);
          final bloc = _createBloc(
            repository,
            _FakeConversationCache(),
            location: FakeLocationManager(null, permission),
          );
          addTearDown(bloc.close);
          bloc.add(
            const ConversationDetailEvent.draftStarted(
              quote: 'Keep this description',
            ),
          );
          bloc.add(
            const ConversationDetailEvent.messageSubmitted('Do not send yet'),
          );
          await _settle();
          expect(repository.createdInputs, isEmpty);
          expect(bloc.state.draftQuote, 'Keep this description');
          expect(bloc.state.pendingUserMessage, isNull);
        },
      );
    }

    test(
      'forwards AuthBloc reading preferences in the first-turn request',
      () async {
        final authBloc = TestAuthBloc(
          user: const UserEntity(
            id: 'user-1',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'en',
            mode: AstrologyMode.vedic,
            readingVoice: ReadingVoiceEnum.warmFriend,
            readingLength: ReadingDepthEnum.deep,
          ),
        );
        final repository = _FakeConversationRepository()
          ..detail = _detail(messages: [_message('assistant-message-1')]);
        final bloc = _createBloc(
          repository,
          _FakeConversationCache(),
          authBloc: authBloc,
        );
        addTearDown(() async {
          await bloc.close();
          await authBloc.close();
        });

        bloc.add(const ConversationDetailEvent.draftStarted());
        bloc.add(
          const ConversationDetailEvent.messageSubmitted('Use my preferences'),
        );
        await _settle();

        final input = repository.createdInputs.single;
        expect(input.mode, AstrologyMode.vedic);
        expect(input.readingVoice, ReadingVoiceEnum.warmFriend);
        expect(input.readingLength, ReadingDepthEnum.deep);
      },
    );

    test('posts the current coordinate with the active language', () async {
      final current = testCoordinate(latitude: 10.8231, longitude: 106.6297);
      final location = FakeLocationManager(current);
      final repository = _FakeConversationRepository()
        ..detail = _detail(messages: [_message('assistant-message-1')]);
      final ids = _FakeClientMessageIdGenerator(
        '550e8400-e29b-41d4-a716-446655440000',
      );
      final bloc = _createBloc(
        repository,
        _FakeConversationCache(),
        location: location,
        language: testLanguageManager('en'),
        ids: ids,
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.draftStarted());
      bloc.add(
        const ConversationDetailEvent.messageSubmitted(
          '  What should I focus on?  ',
        ),
      );
      await _settle();

      expect(location.ownerUserIds, ['user-1']);
      expect(repository.createdInputs, hasLength(1));
      final input = repository.createdInputs.single;
      expect(input.clientMessageId, ids.generatedIds.single);
      expect(input.message, 'What should I focus on?');
      expect(input.language, 'en');
      expect(input.currentLatitude, current.latitude);
      expect(input.currentLongitude, current.longitude);
      // The accepted conversation continues in place: no second route, so the
      // snapshot and its SSE subscription must open from this same bloc, and
      // the transient seed is replaced by the authoritative transcript.
      expect(repository.detailCursors, [null]);
      expect(bloc.state.conversationId, 'conversation-1');
      expect(bloc.state.isDraft, isFalse);
      expect(
        bloc.state.conversation?.messages.messages.single.id,
        'assistant-message-1',
      );
    });

    test('forwards a persisted fallback coordinate to POST', () async {
      final persisted = testCoordinate(latitude: 21.0278, longitude: 105.8342);
      final repository = _FakeConversationRepository()
        ..detail = _detail(messages: [_message('assistant-message-1')]);
      final bloc = _createBloc(
        repository,
        _FakeConversationCache(),
        location: FakeLocationManager(persisted),
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.draftStarted());
      bloc.add(
        const ConversationDetailEvent.messageSubmitted('Use my saved place'),
      );
      await _settle();

      expect(
        repository.createdInputs.single.currentLatitude,
        persisted.latitude,
      );
      expect(
        repository.createdInputs.single.currentLongitude,
        persisted.longitude,
      );
    });

    test('forwards a last-known fallback coordinate to POST', () async {
      final lastKnown = testCoordinate(latitude: 40.7128, longitude: -74.0060);
      final repository = _FakeConversationRepository()
        ..detail = _detail(messages: [_message('assistant-message-1')]);
      final bloc = _createBloc(
        repository,
        _FakeConversationCache(),
        location: FakeLocationManager(lastKnown),
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.draftStarted());
      bloc.add(
        const ConversationDetailEvent.messageSubmitted(
          'Use my last known place',
        ),
      );
      await _settle();

      expect(
        repository.createdInputs.single.currentLatitude,
        lastKnown.latitude,
      );
      expect(
        repository.createdInputs.single.currentLongitude,
        lastKnown.longitude,
      );
    });

    test('submits without coordinates when no fresh location exists', () async {
      final repository = _FakeConversationRepository()
        ..detail = _detail(messages: [_message('assistant-message-1')]);
      final bloc = _createBloc(
        repository,
        _FakeConversationCache(),
        location: FakeLocationManager(),
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.draftStarted());
      bloc.add(
        const ConversationDetailEvent.messageSubmitted('No location is okay'),
      );
      await _settle();

      expect(repository.createdInputs, hasLength(1));
      expect(repository.createdInputs.single.currentLatitude, isNull);
      expect(repository.createdInputs.single.currentLongitude, isNull);
      expect(bloc.state.nonBlockingError, isNull);
    });

    test('submits without coordinates when location lookup fails', () async {
      final repository = _FakeConversationRepository()
        ..detail = _detail(messages: [_message('assistant-message-1')]);
      final bloc = _createBloc(
        repository,
        _FakeConversationCache(),
        location: FakeLocationManager()..error = StateError('gps'),
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.draftStarted());
      bloc.add(
        const ConversationDetailEvent.messageSubmitted('Needs a location'),
      );
      await _settle();

      expect(repository.createdInputs, hasLength(1));
      expect(repository.createdInputs.single.currentLatitude, isNull);
      expect(repository.createdInputs.single.currentLongitude, isNull);
      expect(bloc.state.nonBlockingError, isNull);
    });

    test(
      'does not wait for a slow location lookup before submitting',
      () async {
        final repository = _FakeConversationRepository()
          ..detail = _detail(messages: [_message('assistant-message-1')]);
        final bloc = _createBloc(
          repository,
          _FakeConversationCache(),
          location: DelayedLocationManager(const Duration(seconds: 2)),
        );
        addTearDown(bloc.close);

        final stopwatch = Stopwatch()..start();
        bloc.add(const ConversationDetailEvent.draftStarted());
        bloc.add(
          const ConversationDetailEvent.messageSubmitted('Send promptly'),
        );
        await Future<void>.delayed(const Duration(milliseconds: 600));
        stopwatch.stop();

        expect(repository.createdInputs, hasLength(1));
        expect(repository.createdInputs.single.currentLatitude, isNull);
        expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
      },
    );

    test(
      'reuses the logical client id when unchanged text is retried',
      () async {
        final repository = _FakeConversationRepository()
          ..createError = const AppFailure(AppFailureReason.network);
        final ids = _FakeClientMessageIdGenerator(
          '550e8400-e29b-41d4-a716-446655440000',
        );
        final bloc = _createBloc(
          repository,
          _FakeConversationCache(),
          ids: ids,
        );
        addTearDown(bloc.close);

        bloc.add(const ConversationDetailEvent.draftStarted());
        bloc.add(const ConversationDetailEvent.messageSubmitted('Retry me'));
        await _settle();
        bloc.add(
          const ConversationDetailEvent.messageSubmitted('  Retry me  '),
        );
        await _settle();

        expect(ids.generateCount, 1);
        expect(repository.createdInputs, hasLength(2));
        expect(
          repository.createdInputs.map((input) => input.clientMessageId),
          everyElement(ids.generatedIds.single),
        );
      },
    );

    test(
      'generates a new client id when the normalized text changes',
      () async {
        final repository = _FakeConversationRepository()
          ..createError = const AppFailure(AppFailureReason.network);
        final ids = _FakeClientMessageIdGenerator.sequence([
          '550e8400-e29b-41d4-a716-446655440000',
          '550e8400-e29b-41d4-a716-446655440001',
        ]);
        final bloc = _createBloc(
          repository,
          _FakeConversationCache(),
          ids: ids,
        );
        addTearDown(bloc.close);

        bloc.add(const ConversationDetailEvent.draftStarted());
        bloc.add(
          const ConversationDetailEvent.messageSubmitted('First message'),
        );
        await _settle();
        bloc.add(
          const ConversationDetailEvent.messageSubmitted('Second message'),
        );
        await _settle();

        expect(ids.generateCount, 2);
        expect(repository.createdInputs.map((input) => input.clientMessageId), [
          '550e8400-e29b-41d4-a716-446655440000',
          '550e8400-e29b-41d4-a716-446655440001',
        ]);
      },
    );

    test('retains the typed failure after POST fails', () async {
      const error = AppFailure(AppFailureReason.network);
      final repository = _FakeConversationRepository()..createError = error;
      final bloc = _createBloc(repository, _FakeConversationCache());
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.draftStarted());
      bloc.add(
        const ConversationDetailEvent.messageSubmitted('Show the error'),
      );
      await _settle();

      expect(identical(bloc.state.nonBlockingError, error), isTrue);
      // The typed message stays on screen so the user can retry it.
      expect(bloc.state.pendingUserMessage?.content, 'Show the error');
      expect(bloc.state.conversationId, isNull);
    });

    group('asked from a transit', () {
      final transit = ConversationTransit(
        eventId: 'evt-mars-leo',
        title: 'A changing rhythm around marriage',
        planet: AstrologyPlanet.mars,
        occursAt: DateTime.utc(2026, 3, 12, 2, 41),
        description: 'Mars enters Leo.',
      );
      const quote = 'Năng lượng của Sao Hỏa';

      test('opens on the transit with the quote waiting to be asked', () async {
        final bloc = _createBloc(
          _FakeConversationRepository(),
          _FakeConversationCache(),
        );
        addTearDown(bloc.close);

        bloc.add(
          ConversationDetailEvent.draftStarted(transit: transit, quote: quote),
        );
        await _settle();

        expect(bloc.state.isDraft, isTrue);
        expect(bloc.state.transit, transit);
        expect(bloc.state.draftQuote, quote);
      });

      test(
        'asks with the transit and the quote, then keeps the transit',
        () async {
          final repository = _FakeConversationRepository()
            ..detail = _detail(messages: [_message('assistant-message-1')]);
          final bloc = _createBloc(repository, _FakeConversationCache());
          addTearDown(bloc.close);

          bloc.add(
            ConversationDetailEvent.draftStarted(
              transit: transit,
              quote: quote,
            ),
          );
          bloc.add(
            const ConversationDetailEvent.messageSubmitted(
              'Is this a good time to start?',
            ),
          );
          await _settle();

          final input = repository.createdInputs.single;
          expect(input.transit, transit);
          expect(input.quote, quote);
          expect(bloc.state.draftQuote, isNull);
          expect(
            bloc.state.transit,
            transit,
            reason: 'the card stays while the detail has no transit yet',
          );
        },
      );

      test('shows the quote on the question while it is sent', () async {
        final repository = _FakeConversationRepository()
          ..createError = const AppFailure(AppFailureReason.network);
        final bloc = _createBloc(repository, _FakeConversationCache());
        addTearDown(bloc.close);

        bloc.add(
          ConversationDetailEvent.draftStarted(transit: transit, quote: quote),
        );
        bloc.add(
          const ConversationDetailEvent.messageSubmitted(
            'Is this a good time to start?',
          ),
        );
        await _settle();

        expect(bloc.state.pendingUserMessage?.quote, quote);
      });

      test('asks without the quote once it is dismissed', () async {
        final repository = _FakeConversationRepository()
          ..detail = _detail(messages: [_message('assistant-message-1')]);
        final bloc = _createBloc(repository, _FakeConversationCache());
        addTearDown(bloc.close);

        bloc.add(
          ConversationDetailEvent.draftStarted(transit: transit, quote: quote),
        );
        bloc.add(const ConversationDetailEvent.quoteDismissed());
        await _settle();
        expect(bloc.state.draftQuote, isNull);

        bloc.add(
          const ConversationDetailEvent.messageSubmitted('About this transit'),
        );
        await _settle();

        final input = repository.createdInputs.single;
        expect(input.transit, transit);
        expect(input.quote, isNull);
      });

      test('retries a failed question with the same quote', () async {
        final repository = _FakeConversationRepository()
          ..detail = _detail(messages: [_message('assistant-message-1')])
          ..createError = const AppFailure(AppFailureReason.network);
        final bloc = _createBloc(repository, _FakeConversationCache());
        addTearDown(bloc.close);

        bloc.add(
          ConversationDetailEvent.draftStarted(transit: transit, quote: quote),
        );
        bloc.add(
          const ConversationDetailEvent.messageSubmitted(
            'Is this a good time to start?',
          ),
        );
        await _settle();
        repository.createError = null;
        bloc.add(const ConversationDetailEvent.retryRequested());
        await _settle();

        expect(repository.createdInputs, hasLength(2));
        final retried = repository.createdInputs.last;
        expect(retried.quote, quote);
        expect(retried.transit, transit);
        expect(
          retried.clientMessageId,
          repository.createdInputs.first.clientMessageId,
        );
      });
    });
  });

  group('location permission on route entry', () {
    test('asks once and stays quiet when access is granted', () async {
      final location = FakeLocationManager(testCoordinate());
      final bloc = _createBloc(
        _FakeConversationRepository(),
        _FakeConversationCache(),
        location: location,
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.locationPermissionRequested());
      await _settle();

      expect(location.ensurePermissionCalls, 1);
      expect(bloc.state.locationPermission?.requiresSettingsRedirect, isFalse);
    });

    test('prompts for settings when access is denied forever', () async {
      final location = FakeLocationManager(
        null,
        LocationPermissionState.deniedForever,
      );
      final bloc = _createBloc(
        _FakeConversationRepository(),
        _FakeConversationCache(),
        location: location,
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.locationPermissionRequested());
      await _settle();

      expect(bloc.state.locationPermission?.requiresSettingsRedirect, isTrue);
    });

    test('never re-asks within the same route session', () async {
      final location = FakeLocationManager(
        null,
        LocationPermissionState.denied,
      );
      final bloc = _createBloc(
        _FakeConversationRepository(),
        _FakeConversationCache(),
        location: location,
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.locationPermissionRequested());
      await _settle();
      bloc.add(const ConversationDetailEvent.locationPermissionRequested());
      await _settle();

      expect(location.ensurePermissionCalls, 1);
    });

    test('an ordinary refusal does not point at settings', () async {
      final location = FakeLocationManager(
        null,
        LocationPermissionState.denied,
      );
      final bloc = _createBloc(
        _FakeConversationRepository(),
        _FakeConversationCache(),
        location: location,
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.locationPermissionRequested());
      await _settle();

      // The OS will still prompt next time, so settings would be misleading.
      expect(bloc.state.locationPermission?.requiresSettingsRedirect, isFalse);
    });

    test('survives a permission channel failure', () async {
      final location = FakeLocationManager()
        ..permissionError = StateError('permission channel down');
      final bloc = _createBloc(
        _FakeConversationRepository(),
        _FakeConversationCache(),
        location: location,
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.locationPermissionRequested());
      await _settle();

      expect(bloc.state.locationPermission?.requiresSettingsRedirect, isFalse);
      expect(bloc.state.pageError, isNull);
    });

    test('rechecks location after returning from system settings', () async {
      final location = FakeLocationManager(
        null,
        LocationPermissionState.deniedForever,
      );
      final bloc = _createBloc(
        _FakeConversationRepository(),
        _FakeConversationCache(),
        location: location,
      );
      addTearDown(bloc.close);

      bloc.add(const ConversationDetailEvent.locationPermissionRequested());
      await _settle();
      expect(bloc.state.locationPermission?.requiresSettingsRedirect, isTrue);

      bloc.add(const ConversationDetailEvent.locationSettingsOpened());
      await _settle();
      location.permission = LocationPermissionState.whileInUse;
      bloc.add(
        const ConversationDetailEvent.appLifecycleChanged(
          AppLifecycleState.resumed,
        ),
      );
      await _settle();
      expect(location.openSettingsCalls, 1);
      expect(bloc.state.hasLocationPermission, isTrue);
    });
  });
}

ConversationDetailBloc _createBloc(
  _FakeConversationRepository repository,
  _FakeConversationCache cache, {
  ILocationManager? location,
  AppLanguageManager? language,
  IClientMessageIdGenerator? ids,
  AuthBloc? authBloc,
  EventTrackingManager? eventTracking,
}) => ConversationDetailBloc(
  repository,
  cache,
  location ?? FakeLocationManager(),
  language ?? testLanguageManager(),
  ids ?? _FakeClientMessageIdGenerator('550e8400-e29b-41d4-a716-446655440000'),
  eventTracking ?? EventTrackingManager(const NoopAnalyticsService()),
  'user-1',
  authBloc,
);

ConversationDetail _detail({
  List<ConversationMessage>? messages,
  bool hasOlderMessages = false,
  String? olderCursor,
  int latestSequence = 0,
}) {
  final resolvedMessages =
      messages ?? [_message('assistant-1', latestSequence: latestSequence)];
  return ConversationDetail(
    id: 'conversation-1',
    title: 'Morning guidance',
    settings: const ConversationSettings(
      mode: AstrologyMode.western,
      personaId: ConversationPersona.digitalSoulmate,
      language: ConversationLanguage.en,
    ),
    messages: ConversationMessagePage(
      messages: resolvedMessages,
      startCursor: null,
      endCursor: olderCursor,
      hasNextPage: hasOlderMessages,
      hasPreviousPage: false,
    ),
    lastMessageAt: DateTime.utc(2026, 9, 16, 1),
    createdAt: DateTime.utc(2026, 9, 16),
  );
}

ConversationMessage _message(
  String id, {
  ConversationMessageRole role = ConversationMessageRole.assistant,
  ConversationMessageStatus status = ConversationMessageStatus.completed,
  String content = 'answer',
  int createdAt = 1,
  int latestSequence = 0,
}) => ConversationMessage(
  id: id,
  role: role,
  content: content,
  status: status,
  isComplete: status == ConversationMessageStatus.completed,
  createdAt: DateTime.utc(2026, 9, 16, 0, createdAt),
  latestEventSequence: latestSequence,
);

Future<void> _settle() async {
  for (var index = 0; index < 8; index++) {
    await Future<void>.delayed(Duration.zero);
  }
}

final class _FakeConversationCache implements IConversationCache {
  ConversationCacheEntry? cached;
  final writes = <ConversationCacheEntry>[];
  final seedWrites = <ConversationAcceptedSeed>[];

  @override
  Future<void> clearOwner({required String ownerUserId}) async {}

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => cached;

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => cached == null ? const [] : [cached!];

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {
    writes.add(entry);
  }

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
  }) async {
    seedWrites.add(seed);
  }
}

final class _FakeConversationRepository
    with _ConversationRepositoryTestStubs
    implements IConversationRepository {
  ConversationDetail? detail;
  ConversationDetail? olderDetail;
  Object? detailError;
  final detailCursors = <String?>[];
  final streamAfter = <int>[];
  final streamControllers = <StreamController<ConversationStreamEvent>>[];
  final readConversationIds = <String>[];
  final sentInputs = <SendMessageInput>[];
  final createdInputs = <CreateConversationInput>[];
  AppFailure? createError;
  final sendErrors = <Object>[];
  final retriedUserMessageIds = <String>[];
  final retryErrors = <Object>[];
  SendMessageResult? sendResult;
  int streamCancelCount = 0;

  @override
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) async {
    retriedUserMessageIds.add(userMessageId);
    if (retryErrors.isNotEmpty) throw retryErrors.removeAt(0);
    return sendResult!;
  }

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = IConversationRepository.defaultPageSize,
  }) async {
    detailCursors.add(after);
    if (detailError case final error?) throw error;
    return after == null ? detail! : olderDetail!;
  }

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async {
    readConversationIds.add(conversationId);
  }

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) async {
    sentInputs.add(input);
    if (sendErrors.isNotEmpty) throw sendErrors.removeAt(0);
    return sendResult!;
  }

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    createdInputs.add(input);
    if (createError case final failure?) throw failure;
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) {
    streamAfter.add(after);
    final controller = StreamController<ConversationStreamEvent>(
      onCancel: () => streamCancelCount++,
    );
    streamControllers.add(controller);
    return controller.stream;
  }

  Future<void> closeStreams() async {
    for (final controller in streamControllers) {
      await controller.close();
    }
  }
}

mixin _ConversationRepositoryTestStubs implements IConversationRepository {
  @override
  Future<bool> hasUnreadReplies() async => false;

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = IConversationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) =>
      throw UnimplementedError();

  @override
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) => throw UnimplementedError();
}

final class _FakeClientMessageIdGenerator implements IClientMessageIdGenerator {
  _FakeClientMessageIdGenerator(String id) : _ids = [id];

  _FakeClientMessageIdGenerator.sequence(List<String> ids) : _ids = [...ids];

  final List<String> _ids;
  final generatedIds = <String>[];
  int generateCount = 0;

  @override
  String generate() {
    generateCount++;
    final id = _ids.length == 1 ? _ids.single : _ids.removeAt(0);
    generatedIds.add(id);
    return id;
  }
}
