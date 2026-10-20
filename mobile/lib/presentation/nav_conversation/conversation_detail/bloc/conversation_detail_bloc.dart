import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/analytics/event_tracking_manager.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/conversation_stream_event.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/pending_conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';

part 'conversation_detail_bloc.freezed.dart';
part 'conversation_detail_event.dart';
part 'conversation_detail_state.dart';

/// Owns one visible Conversation detail route, including replay and cache.
@injectable
class ConversationDetailBloc
    extends Bloc<ConversationDetailEvent, ConversationDetailState> {
  /// Creates a detail route for one authenticated owner.
  ConversationDetailBloc(
    this._repository,
    this._cache,
    this._locationManager,
    this._languageManager,
    this._clientMessageIdGenerator,
    this._eventTracking,
    @factoryParam this._ownerUserId, [
    @factoryParam this._authBloc,
  ]) : super(const ConversationDetailState()) {
    _cacheSessionRevision = _authBloc?.cacheSessionRevision;
    on<ConversationDetailStarted>(_onStarted);
    on<ConversationDetailDraftStarted>(_onDraftStarted);
    on<ConversationDetailQuoteDismissed>(_onQuoteDismissed);
    on<ConversationDetailReconcileRequested>(_onReconcileRequested);
    on<ConversationDetailOlderMessagesRequested>(_onOlderMessagesRequested);
    on<ConversationDetailMessageSubmitted>(_onMessageSubmitted);
    on<ConversationDetailStreamEventReceived>(_onStreamEventReceived);
    on<ConversationDetailStreamFailed>(_onStreamFailed);
    on<ConversationDetailStreamEnded>(_onStreamEnded);
    on<ConversationDetailReconnectRequested>(_onReconnectRequested);
    on<ConversationDetailRetryRequested>(_onRetryRequested);
    on<ConversationDetailGenerationRetryRequested>(_onGenerationRetryRequested);
    on<ConversationDetailAppLifecycleChanged>(_onLifecycleChanged);
    on<ConversationDetailLocationPermissionRequested>(
      _onLocationPermissionRequested,
    );
    on<ConversationDetailLocationSettingsOpened>(_onLocationSettingsOpened);
  }

  static const _cacheWriteDelay = Duration(milliseconds: 500);
  static const _maxReconnectDelay = Duration(seconds: 15);
  static const _locationLookupTimeout = Duration(milliseconds: 500);

  final IConversationRepository _repository;
  final IConversationCache _cache;
  final ILocationManager _locationManager;
  final AppLanguageManager _languageManager;
  final IClientMessageIdGenerator _clientMessageIdGenerator;
  final String _ownerUserId;
  final AuthBloc? _authBloc;
  int? _cacheSessionRevision;
  bool get _ownsSession =>
      _authBloc == null ||
      (!_authBloc.isEndingSession &&
          _authBloc.state.user?.id == _ownerUserId &&
          _cacheSessionRevision == _authBloc.cacheSessionRevision);
  final EventTrackingManager _eventTracking;
  bool _reportedAskQuotaExhausted = false;

  StreamSubscription<ConversationStreamEvent>? _streamSubscription;
  Timer? _reconnectTimer;
  Timer? _cacheWriteTimer;
  String? _conversationId;
  AstrologyMode? _draftMode;
  String? _retryableMessage;
  String? _retryableClientMessageId;

  /// The quote the retryable message was first sent with, so a retry
  /// resends the same question under the same client id.
  String? _retryableQuote;

  /// When a send returns 409, the command may already have been accepted.
  /// Keep the optimistic row visible until an authoritative snapshot succeeds.
  String? _clearPendingAfterSnapshotClientMessageId;
  var _requestVersion = 0;
  var _streamVersion = 0;
  var _reconnectAttempt = 0;

  /// Rebuilds reuse the permission result; explicit retry or Settings return
  /// may request a fresh decision.
  var _locationPermissionAsked = false;
  Future<LocationPermissionState>? _permissionRequest;
  var _checkingSendPermission = false;
  var _returningFromLocationSettings = false;
  var _isBackground = false;
  final _terminalStreamAssistantId = <String>{};

  /// SSE event kinds already logged for the current stream, so each kind is
  /// reported once instead of once per event.
  final _loggedStreamKinds = <Type>{};

  @override
  Future<void> close() async {
    _reconnectTimer?.cancel();
    _cacheWriteTimer?.cancel();
    await _streamSubscription?.cancel();
    await _writeCache();
    return super.close();
  }

  void _onDraftStarted(
    ConversationDetailDraftStarted event,
    Emitter<ConversationDetailState> emit,
  ) {
    // No Conversation exists yet: the first submit creates it in place.
    _draftMode = event.mode;
    emit(
      state.copyWith(
        isDraft: true,
        status: AppBlocStatus.success,
        transit: event.transit,
        draftQuote: event.quote,
      ),
    );
  }

  void _onQuoteDismissed(
    ConversationDetailQuoteDismissed event,
    Emitter<ConversationDetailState> emit,
  ) {
    emit(state.copyWith(draftQuote: null));
  }

  Future<void> _onStarted(
    ConversationDetailStarted event,
    Emitter<ConversationDetailState> emit,
  ) async {
    final conversationId = event.conversationId.trim();
    if (conversationId.isEmpty) return;
    // A fresh route lifecycle: no realtime history carries over.
    _reconnectAttempt = 0;
    _retryableMessage = null;
    _retryableClientMessageId = null;
    _retryableQuote = null;
    _clearPendingAfterSnapshotClientMessageId = null;
    await _loadRoute(
      emit,
      conversationId: conversationId,
      acceptedSeed: event.acceptedSeed,
    );
  }

  Future<void> _onReconcileRequested(
    ConversationDetailReconcileRequested event,
    Emitter<ConversationDetailState> emit,
  ) async {
    final conversationId = _conversationId;
    if (conversationId == null) return;
    // Same logical session: keep the accumulated reconnect history so a resume,
    // an accepted follow-up, or a 409 recovery cannot reset an ongoing outage
    // back to its first step.
    await _loadRoute(
      emit,
      conversationId: conversationId,
      acceptedSeed: event.acceptedSeed,
    );
  }

  Future<void> _loadRoute(
    Emitter<ConversationDetailState> emit, {
    required String conversationId,
    ConversationAcceptedSeed? acceptedSeed,
  }) async {
    final requestVersion = ++_requestVersion;
    _conversationId = conversationId;
    _isBackground = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _cancelStream();
    if (emit.isDone || requestVersion != _requestVersion) return;

    final routeSeed = acceptedSeed?.conversationId == conversationId
        ? acceptedSeed
        : null;
    final currentDetail = state.conversation?.id == conversationId
        ? state.conversation
        : null;
    final cachedEntry = currentDetail == null
        ? await _readCache(conversationId)
        : null;
    if (emit.isDone || requestVersion != _requestVersion) return;

    final cachedDetail = cachedEntry == null
        ? null
        : _detailFromCache(cachedEntry);
    final cachedSeed =
        routeSeed ??
        state.acceptedSeed ??
        (cachedDetail == null ? cachedEntry?.acceptedSeed : null);
    if (currentDetail != null) {
      emit(
        state.copyWith(
          isRefreshing: true,
          pageError: null,
          nonBlockingError: null,
          acceptedSeed: cachedSeed,
        ),
      );
    } else if (cachedDetail != null) {
      final cachedState = _stateFromSnapshot(
        cachedDetail,
        source: ConversationSnapshotSource.cache,
      );
      emit(
        cachedState.copyWith(
          status: AppBlocStatus.success,
          isRefreshing: true,
          isLoadingOlder: false,
          isSubmitting: false,
          pageError: null,
          nonBlockingError: null,
          olderPageError: null,
          acceptedSeed: cachedSeed,
        ),
      );
    } else {
      emit(
        state.copyWith(
          conversationId: conversationId,
          conversation: null,
          status: AppBlocStatus.loading,
          isRefreshing: true,
          isLoadingOlder: false,
          hasOlderMessages: false,
          olderCursor: null,
          activeAssistantMessageId: null,
          lastAppliedSequences: const {},
          isSubmitting: false,
          connectionState: ConversationConnectionState.idle,
          snapshotSource: ConversationSnapshotSource.none,
          pageError: null,
          nonBlockingError: null,
          olderPageError: null,
          acceptedSeed: cachedSeed,
        ),
      );
    }
    if (cachedSeed != null) {
      unawaited(_persistSeed(cachedSeed));
    }

    final outcome = await _loadNetworkSnapshot(
      emit,
      requestVersion: requestVersion,
      retainCacheOnFailure: currentDetail != null || cachedDetail != null,
    );
    if (outcome == _SnapshotOutcome.offlineWithActiveGeneration) {
      _scheduleReconnect();
    }
  }

  /// Fetches and reconciles the authoritative snapshot.
  ///
  /// It reports what happened and never schedules a retry itself: reconnect
  /// policy belongs to the event handler that orchestrates the cycle.
  Future<_SnapshotOutcome> _loadNetworkSnapshot(
    Emitter<ConversationDetailState> emit, {
    required int requestVersion,
    required bool retainCacheOnFailure,
  }) async {
    final conversationId = _conversationId;
    if (conversationId == null) return _SnapshotOutcome.aborted;

    try {
      final detail = await _repository.getConversation(conversationId);
      if (emit.isDone || requestVersion != _requestVersion) {
        return _SnapshotOutcome.aborted;
      }

      final shouldClearPending =
          _clearPendingAfterSnapshotClientMessageId != null &&
          _clearPendingAfterSnapshotClientMessageId ==
              state.pendingClientMessageId;

      final nextState =
          _stateFromSnapshot(
            _mergeSnapshot(detail),
            source: ConversationSnapshotSource.network,
          ).copyWith(
            status: AppBlocStatus.success,
            isRefreshing: false,
            isLoadingOlder: false,
            olderPageError: null,
            pageError: null,
            nonBlockingError: null,
            acceptedSeed: null,
            pendingUserMessage: shouldClearPending
                ? null
                : state.pendingUserMessage,
          );

      emit(nextState);

      if (shouldClearPending) {
        _clearPendingAfterSnapshotClientMessageId = null;
      }
      unawaited(_writeCache());
      await _subscribeToActive(emit);
      return _SnapshotOutcome.success;
    } on Object catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) {
        return _SnapshotOutcome.aborted;
      }
      final failure = _asFailure(error);
      if (retainCacheOnFailure && state.conversation != null) {
        final hasActiveGeneration = state.hasActiveGeneration;
        emit(
          state.copyWith(
            status: AppBlocStatus.success,
            isRefreshing: false,
            connectionState: hasActiveGeneration
                ? ConversationConnectionState.offline
                : ConversationConnectionState.idle,
            pageError: null,
            nonBlockingError: failure,
          ),
        );
        return hasActiveGeneration
            ? _SnapshotOutcome.offlineWithActiveGeneration
            : _SnapshotOutcome.failed;
      }
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isRefreshing: false,
          connectionState: ConversationConnectionState.offline,
          pageError: failure,
          nonBlockingError: null,
        ),
      );
      return _SnapshotOutcome.failed;
    }
  }

  Future<void> _onOlderMessagesRequested(
    ConversationDetailOlderMessagesRequested event,
    Emitter<ConversationDetailState> emit,
  ) async {
    final conversationId = _conversationId;
    final cursor = state.olderCursor;
    if (conversationId == null ||
        cursor == null ||
        !state.hasOlderMessages ||
        state.isRefreshing ||
        state.isLoadingOlder) {
      return;
    }

    final requestVersion = _requestVersion;
    emit(state.copyWith(isLoadingOlder: true, olderPageError: null));
    try {
      final detail = await _repository.getConversation(
        conversationId,
        after: cursor,
      );
      if (emit.isDone || requestVersion != _requestVersion) return;

      final merged = _mergeOlderPage(detail);
      emit(
        _stateFromSnapshot(merged, source: state.snapshotSource).copyWith(
          status: state.status,
          isRefreshing: state.isRefreshing,
          isLoadingOlder: false,
          connectionState: state.connectionState,
          pageError: state.pageError,
          nonBlockingError: state.nonBlockingError,
          olderPageError: null,
          acceptedSeed: state.acceptedSeed,
        ),
      );
      unawaited(_writeCache());
    } on Object catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          isLoadingOlder: false,
          olderPageError: _asFailure(error),
        ),
      );
    }
  }

  Future<void> _onMessageSubmitted(
    ConversationDetailMessageSubmitted event,
    Emitter<ConversationDetailState> emit,
  ) async {
    final conversationId = _conversationId;
    final message = event.message.trim();

    if (message.isEmpty ||
        !state.canSubmit ||
        state.isRefreshing ||
        _checkingSendPermission ||
        !_ownsSession) {
      return;
    }
    // A draft route has no Conversation yet: the first submit creates one.
    if (conversationId == null && !state.isDraft) return;

    _checkingSendPermission = true;
    final requestVersion = _requestVersion;
    LocationPermissionState permission;
    try {
      permission = await _resolveLocationPermission(emit);
    } finally {
      _checkingSendPermission = false;
    }
    if (emit.isDone ||
        !permission.isGranted ||
        !_ownsSession ||
        _isBackground ||
        requestVersion != _requestVersion ||
        conversationId != _conversationId ||
        !state.canSubmit ||
        state.isRefreshing) {
      return;
    }

    // Only the question that creates the conversation quotes a passage.
    final quote = conversationId == null ? state.draftQuote : null;

    final canReuse =
        _retryableMessage == message &&
        _retryableQuote == quote &&
        _retryableClientMessageId != null;

    final clientMessageId = canReuse
        ? _retryableClientMessageId!
        : _clientMessageIdGenerator.generate();

    if (!canReuse) {
      _clearPendingAfterSnapshotClientMessageId = null;
    }

    _retryableMessage = message;
    _retryableClientMessageId = clientMessageId;
    _retryableQuote = quote;

    final pendingUserMessage = PendingConversationMessage(
      clientMessageId: clientMessageId,
      content: message,
      createdAt: DateTime.now(),
      quote: quote,
    );

    // Optimistic UI:
    // render the user's message before waiting for the network.
    emit(
      state.copyWith(
        isSubmitting: true,
        nonBlockingError: null,
        pendingUserMessage: pendingUserMessage,
      ),
    );

    final coordinate = conversationId == null
        ? await _bestEffortCoordinate()
        : null;
    if (emit.isDone) return;

    try {
      final user = _authBloc?.state.user;
      final result = conversationId == null
          ? await _repository.createConversation(
              CreateConversationInput(
                clientMessageId: clientMessageId,
                message: message,
                language: _languageManager.languageCode,
                mode:
                    _draftMode ?? user?.astrologyMode ?? AstrologyMode.western,
                readingVoice:
                    user?.readingVoice ?? ReadingVoiceEnum.beginnerFriendly,
                readingLength: user?.readingLength ?? ReadingDepthEnum.brief,
                currentLatitude: coordinate?.latitude,
                currentLongitude: coordinate?.longitude,
                transit: state.transit,
                quote: quote,
              ),
            )
          : await _repository.sendMessage(
              conversationId,
              SendMessageInput(
                clientMessageId: clientMessageId,
                message: message,
              ),
            );

      unawaited(_eventTracking.reportQuestionSubmitted(length: message.length));

      if (emit.isDone || conversationId != _conversationId) return;

      _retryableMessage = null;
      _retryableClientMessageId = null;
      _retryableQuote = null;
      _clearPendingAfterSnapshotClientMessageId = null;

      final seed = ConversationAcceptedSeed.fromResult(
        result: result,
        clientMessageId: clientMessageId,
        userMessage: message,
        userQuote: quote,
      );

      // The accepted draft continues on this same route: adopt the server id
      // so reconciliation and SSE open here instead of on a second screen.
      _conversationId = seed.conversationId;

      // Move from:
      //
      // pendingUserMessage
      //        ↓
      // acceptedSeed
      //
      // in one emit, so there is no visual gap.
      emit(
        state.copyWith(
          conversationId: seed.conversationId,
          isDraft: false,
          isSubmitting: false,
          nonBlockingError: null,
          pendingUserMessage: null,
          acceptedSeed: seed,
          draftQuote: null,
        ),
      );

      unawaited(_persistSeed(seed));

      add(ConversationDetailEvent.reconcileRequested(acceptedSeed: seed));
    } on Object catch (error) {
      if (emit.isDone || conversationId != _conversationId) return;

      final failure = _asFailure(error);
      _reportQuestionRejected(failure);

      // Keep pendingUserMessage on screen.
      emit(state.copyWith(isSubmitting: false, nonBlockingError: failure));

      if (failure.isConflict) {
        // A 409 can mean this clientMessageId was already accepted.
        // Do not remove the optimistic row until GET reconciliation succeeds.
        _clearPendingAfterSnapshotClientMessageId = clientMessageId;

        add(const ConversationDetailEvent.reconcileRequested());
      }
    }
  }

  Future<void> _onRetryRequested(
    ConversationDetailRetryRequested event,
    Emitter<ConversationDetailState> emit,
  ) async {
    final message = _retryableMessage;
    if (message == null) return;
    add(ConversationDetailEvent.messageSubmitted(message));
  }

  /// Re-runs a failed generation on its existing assistant row.
  ///
  /// The result is reconciled through the same path as a follow-up, so SSE
  /// resubscription stays owned by the snapshot load rather than being opened
  /// directly from here.
  Future<void> _onGenerationRetryRequested(
    ConversationDetailGenerationRetryRequested event,
    Emitter<ConversationDetailState> emit,
  ) async {
    final conversationId = _conversationId;
    if (conversationId == null || state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, nonBlockingError: null));

    try {
      final result = await _repository.retryGeneration(
        conversationId,
        event.userMessageId,
      );
      if (emit.isDone || conversationId != _conversationId) return;
      final question = state.conversation?.messages.messages
          .where((message) => message.id == event.userMessageId)
          .firstOrNull;
      final seed = ConversationAcceptedSeed.fromResult(
        result: result,
        clientMessageId: question?.clientMessageId ?? event.userMessageId,
        userMessage: question?.content ?? '',
        userQuote: question?.quote,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          nonBlockingError: null,
          acceptedSeed: seed,
        ),
      );
      add(ConversationDetailEvent.reconcileRequested(acceptedSeed: seed));
    } on Object catch (error) {
      if (emit.isDone || conversationId != _conversationId) return;
      final failure = _asFailure(error);
      emit(state.copyWith(isSubmitting: false, nonBlockingError: failure));
      // A conflict means the server no longer considers this turn failed, so
      // the authoritative snapshot already has the answer this retry wanted.
      if (failure.isConflict) {
        add(const ConversationDetailEvent.reconcileRequested());
      }
    }
  }

  Future<void> _onStreamEventReceived(
    ConversationDetailStreamEventReceived event,
    Emitter<ConversationDetailState> emit,
  ) async {
    final streamEvent = event.event;
    final assistantId = streamEvent.assistantMessageId;
    final lastSequence = state.lastAppliedSequences[assistantId] ?? -1;
    if (streamEvent.sequence <= lastSequence) return;

    final detail = state.conversation;
    if (detail == null) return;
    final messages = detail.messages.messages;
    final index = messages.indexWhere((message) => message.id == assistantId);
    if (index < 0) {
      add(
        const ConversationDetailEvent.streamFailed(
          ConversationStreamException('Unknown assistant message'),
        ),
      );
      return;
    }

    // The realtime channel is proven healthy only once an open connection
    // delivers an event this BLoC actually applies. A successful REST detail
    // fetch says nothing about SSE, so the backoff is never reset there.
    _reconnectAttempt = 0;

    final current = messages[index];
    final updated = switch (streamEvent) {
      ConversationStatusStreamEvent(:final status) => current.copyWith(
        status: status,
        isComplete: false,
        latestEventSequence: streamEvent.sequence,
      ),
      ConversationTextDeltaStreamEvent(:final content) => current.copyWith(
        content: current.content + content,
        latestEventSequence: streamEvent.sequence,
      ),
      ConversationDoneStreamEvent() => current.copyWith(
        status: ConversationMessageStatus.completed,
        isComplete: true,
        failureCode: null,
        latestEventSequence: streamEvent.sequence,
      ),
      ConversationErrorStreamEvent(:final code) => current.copyWith(
        status: ConversationMessageStatus.failed,
        isComplete: false,
        failureCode: code,
        latestEventSequence: streamEvent.sequence,
      ),
    };
    final updatedMessages = [...messages]..[index] = updated;
    final updatedDetail = detail.copyWith(
      messages: detail.messages.copyWith(messages: updatedMessages),
    );
    final sequences = {
      ...state.lastAppliedSequences,
      assistantId: streamEvent.sequence,
    };
    final terminal =
        streamEvent is ConversationDoneStreamEvent ||
        streamEvent is ConversationErrorStreamEvent;
    if (terminal) _terminalStreamAssistantId.add(assistantId);
    _logStreamPhase(streamEvent);
    emit(
      state.copyWith(
        conversation: updatedDetail,
        lastAppliedSequences: sequences,
        activeAssistantMessageId: terminal
            ? _activeAssistantId(updatedMessages)
            : assistantId,
        connectionState: terminal
            ? ConversationConnectionState.idle
            : ConversationConnectionState.live,
        nonBlockingError: null,
      ),
    );
    if (terminal) {
      await _cancelStream();
      unawaited(_writeCache());
    } else {
      _scheduleCacheWrite();
    }
  }

  /// Logs each SSE event kind the first time this stream delivers it.
  ///
  /// Only the kind is recorded — never delta text, sequences, or any other
  /// message content — and repeats are dropped so a long answer does not
  /// emit one line per delta.
  void _logStreamPhase(ConversationStreamEvent event) {
    final kind = event.runtimeType;
    if (_loggedStreamKinds.add(kind)) appTalker.debug('[SSE] $kind');
  }

  void _reportQuestionRejected(AppFailure failure) {
    if (failure.category == AppFailureCategory.validation) {
      unawaited(_eventTracking.reportQuestionRejected(failure));
      return;
    }
    if (!failure.isQuotaExceeded) return;

    final paymentState = _authBloc?.state.paymentState;
    if (paymentState == null) return;
    if (_reportedAskQuotaExhausted) return;
    _reportedAskQuotaExhausted = true;
    unawaited(_eventTracking.reportAskQuotaExhausted(paymentState));
  }

  Future<void> _onStreamFailed(
    ConversationDetailStreamFailed event,
    Emitter<ConversationDetailState> emit,
  ) async {
    appTalker.debug('[SSE] stream failed, reconnecting');
    await _cancelStream();
    if (emit.isDone || _isBackground || _conversationId == null) return;
    emit(
      state.copyWith(
        connectionState: ConversationConnectionState.reconnecting,
        nonBlockingError: _asFailure(event.error),
      ),
    );
    _scheduleReconnect();
  }

  Future<void> _onStreamEnded(
    ConversationDetailStreamEnded event,
    Emitter<ConversationDetailState> emit,
  ) async {
    // A generation that already reached a terminal event keeps its outcome no
    // matter when the socket closes, so EOF cannot downgrade it to a failure.
    if (_terminalStreamAssistantId.contains(event.assistantMessageId)) return;
    add(
      const ConversationDetailEvent.streamFailed(
        ConversationStreamException('Stream ended before terminal event'),
      ),
    );
  }

  Future<void> _onReconnectRequested(
    ConversationDetailReconnectRequested event,
    Emitter<ConversationDetailState> emit,
  ) async {
    if (_isBackground || _conversationId == null) return;
    final requestVersion = ++_requestVersion;
    emit(
      state.copyWith(
        isRefreshing: true,
        connectionState: ConversationConnectionState.reconnecting,
      ),
    );
    final outcome = await _loadNetworkSnapshot(
      emit,
      requestVersion: requestVersion,
      retainCacheOnFailure: state.conversation != null,
    );
    if (outcome == _SnapshotOutcome.offlineWithActiveGeneration &&
        !emit.isDone) {
      emit(
        state.copyWith(
          connectionState: ConversationConnectionState.reconnecting,
        ),
      );
      _scheduleReconnect();
    }
  }

  Future<void> _onLifecycleChanged(
    ConversationDetailAppLifecycleChanged event,
    Emitter<ConversationDetailState> emit,
  ) async {
    switch (event.lifecycleState) {
      case AppLifecycleState.inactive:
        return;
      case AppLifecycleState.resumed:
        _isBackground = false;
        if (_returningFromLocationSettings ||
            state.locationPermission?.isGranted == true) {
          _returningFromLocationSettings = false;
          add(
            const ConversationDetailEvent.locationPermissionRequested(
              retry: true,
            ),
          );
        }
        if (_conversationId != null) {
          add(const ConversationDetailEvent.reconcileRequested());
        }
        return;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _isBackground = true;
        _reconnectTimer?.cancel();
        _reconnectTimer = null;
        await _cancelStream();
        if (!emit.isDone) {
          emit(
            state.copyWith(connectionState: ConversationConnectionState.idle),
          );
        }
    }
  }

  Future<void> _subscribeToActive(Emitter<ConversationDetailState> emit) async {
    final assistantId = state.activeAssistantMessageId;
    if (_isBackground || assistantId == null) {
      if (assistantId == null &&
          state.connectionState != ConversationConnectionState.offline) {
        emit(state.copyWith(connectionState: ConversationConnectionState.idle));
      }
      return;
    }
    await _cancelStream();
    final streamVersion = ++_streamVersion;
    _terminalStreamAssistantId.remove(assistantId);
    final after = state.lastAppliedSequences[assistantId] ?? 0;
    emit(
      state.copyWith(connectionState: ConversationConnectionState.connecting),
    );
    _loggedStreamKinds.clear();
    appTalker.debug('[SSE] connecting');
    final stream = _repository.streamMessage(assistantId, after: after);
    _streamSubscription = stream.listen(
      (event) {
        if (streamVersion == _streamVersion && !isClosed) {
          add(ConversationDetailEvent.streamEventReceived(event));
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (streamVersion == _streamVersion && !isClosed) {
          add(ConversationDetailEvent.streamFailed(error));
        }
      },
      onDone: () {
        if (streamVersion == _streamVersion && !isClosed) {
          add(ConversationDetailEvent.streamEnded(assistantId));
        }
      },
      cancelOnError: false,
    );
  }

  /// Arms the next reconnect attempt for the current outage.
  ///
  /// Handlers for different events run concurrently under the default bloc
  /// transformer, so a stream failure can reach this while a reconcile is still
  /// in flight. An armed timer already represents this outage's next attempt,
  /// so a second caller is a no-op rather than a second increment.
  void _scheduleReconnect() {
    if (_isBackground || _conversationId == null) return;
    if (_reconnectTimer != null) return;
    final seconds = 1 << _reconnectAttempt.clamp(0, 4);
    final delay = Duration(
      milliseconds: Duration(seconds: seconds).inMilliseconds,
    );
    _reconnectAttempt++;
    _reconnectTimer = Timer(
      delay > _maxReconnectDelay ? _maxReconnectDelay : delay,
      () {
        _reconnectTimer = null;
        if (!isClosed) add(const ConversationDetailEvent.reconnectRequested());
      },
    );
  }

  void _scheduleCacheWrite() {
    if (_cacheWriteTimer != null) return;
    _cacheWriteTimer = Timer(_cacheWriteDelay, () {
      _cacheWriteTimer = null;
      unawaited(_writeCache());
    });
  }

  Future<void> _writeCache() async {
    final conversationId = _conversationId;
    if (!_ownsSession || _ownerUserId.isEmpty || conversationId == null) return;
    final detail = state.conversation;
    final seed = state.acceptedSeed;
    if (detail == null && seed == null) return;
    final summary = detail == null ? null : _summaryFromDetail(detail);
    // A live SSE error can mark a message failed in memory. Persisting it would
    // outlive the session and reappear as history the server never returns.
    final cachedMessages =
        detail?.messages.messages
            .where((message) => !_isFailedAssistant(message))
            .toList(growable: false) ??
        const <ConversationMessage>[];
    try {
      await _cache.upsert(
        ownerUserId: _ownerUserId,
        entry: ConversationCacheEntry(
          conversationId: conversationId,
          updatedAt: DateTime.now().toUtc(),
          summary: summary,
          detail: detail,
          messages: cachedMessages,
          olderCursor: state.olderCursor,
          hasOlderMessages: state.hasOlderMessages,
          acceptedSeed: seed,
        ),
      );
    } on Object {
      // Cache is a fallback optimization and never blocks the Conversation.
    }
  }

  /// Asks for foreground location once, so a message sent from this route can
  /// carry a coordinate instead of silently omitting one.
  Future<void> _onLocationPermissionRequested(
    ConversationDetailLocationPermissionRequested event,
    Emitter<ConversationDetailState> emit,
  ) async {
    if (event.retry && _permissionRequest == null) {
      _locationPermissionAsked = false;
    }
    await _resolveLocationPermission(emit);
  }

  Future<LocationPermissionState> _resolveLocationPermission(
    Emitter<ConversationDetailState> emit,
  ) async {
    if (_permissionRequest == null && _locationPermissionAsked) {
      return state.locationPermission ??
          LocationPermissionState.unableToDetermine;
    }
    var request = _permissionRequest;
    if (request == null) {
      _locationPermissionAsked = true;
      emit(state.copyWith(isRequestingLocation: true));
      request = () async {
        try {
          return await _locationManager.ensureLocationPermission();
        } on Object {
          return LocationPermissionState.unableToDetermine;
        }
      }();
      _permissionRequest = request;
    }
    final permission = await request;
    if (identical(_permissionRequest, request)) _permissionRequest = null;
    if (!emit.isDone && _ownsSession) {
      emit(
        state.copyWith(
          locationPermission: permission,
          isRequestingLocation: false,
        ),
      );
    }
    return permission;
  }

  Future<void> _onLocationSettingsOpened(
    ConversationDetailLocationSettingsOpened event,
    Emitter<ConversationDetailState> emit,
  ) async {
    // Leaving for settings must re-arm the check, so returning with access
    // granted is picked up instead of staying stale for the whole session.
    _locationPermissionAsked = false;
    _returningFromLocationSettings = true;
    await _locationManager.openLocationSettings();
  }

  /// Resolves a coordinate for a new Conversation without blocking the send.
  Future<LocationCoordinate?> _bestEffortCoordinate() async {
    try {
      return await _locationManager
          .getLocationForMessage(ownerUserId: _ownerUserId)
          .timeout(_locationLookupTimeout, onTimeout: () => null);
    } on Object {
      // GPS/permission failures are best effort; the command can omit them.
      return null;
    }
  }

  Future<void> _persistSeed(ConversationAcceptedSeed seed) async {
    if (!_ownsSession || _ownerUserId.isEmpty) return;
    try {
      await _cache.upsertAcceptedSeed(
        ownerUserId: _ownerUserId,
        seed: seed,
        updatedAt: DateTime.now().toUtc(),
      );
    } on Object {
      // Cache failure is intentionally non-blocking.
    }
  }

  Future<ConversationCacheEntry?> _readCache(String conversationId) async {
    if (_ownerUserId.isEmpty) return null;
    try {
      return await _cache.readConversation(
        ownerUserId: _ownerUserId,
        conversationId: conversationId,
      );
    } on Object {
      return null;
    }
  }

  final _readAssistantIds = <String>{};
  final _readingAssistantIds = <String>{};

  /// Called only after this result rendered in the foreground current route.
  Future<bool> acknowledgeRendered(
    String conversationId,
    String assistantId,
  ) async {
    if (!_ownsSession || isClosed || state.conversationId != conversationId) {
      return false;
    }
    final message = state.conversation?.messages.messages
        .where((item) => item.id == assistantId)
        .firstOrNull;
    if (message == null ||
        message.role != ConversationMessageRole.assistant ||
        message.status != ConversationMessageStatus.completed ||
        !message.isComplete) {
      return false;
    }
    if (_readAssistantIds.contains(assistantId)) return true;
    if (!_readingAssistantIds.add(assistantId)) return false;
    try {
      await _repository.markConversationRead(conversationId, assistantId);
      if (!_ownsSession || isClosed || state.conversationId != conversationId) {
        return false;
      }
      _readAssistantIds.add(assistantId);
      await _writeCache();
      return true;
    } on Object {
      return false;
    } finally {
      _readingAssistantIds.remove(assistantId);
    }
  }

  Future<void> _cancelStream() async {
    _streamVersion++;
    final subscription = _streamSubscription;
    _streamSubscription = null;
    await subscription?.cancel();
  }

  ConversationDetail? _detailFromCache(ConversationCacheEntry entry) {
    final detail = entry.detail;
    if (detail == null) return null;
    final messages = entry.messages.isEmpty
        ? detail.messages.messages
        : entry.messages;
    return detail.copyWith(
      messages: detail.messages.copyWith(
        messages: messages,
        endCursor: entry.olderCursor ?? detail.messages.endCursor,
        hasNextPage: entry.hasOlderMessages,
      ),
    );
  }

  ConversationDetail _mergeSnapshot(ConversationDetail incoming) {
    final current = state.conversation;
    if (current == null || current.id != incoming.id) return incoming;
    final incomingIds = incoming.messages.messages
        .map((message) => message.id)
        .toSet();
    // A failed assistant absent from the snapshot is withheld deliberately, so
    // retaining it would resurrect a ghost bubble from a stale cache forever.
    final retained = current.messages.messages.where(
      (message) =>
          !incomingIds.contains(message.id) && !_isFailedAssistant(message),
    );
    final messages = [...retained, ...incoming.messages.messages]
      ..sort(_compareMessages);
    return incoming.copyWith(
      messages: incoming.messages.copyWith(messages: messages),
    );
  }

  ConversationDetail _mergeOlderPage(ConversationDetail incoming) {
    final current = state.conversation;
    if (current == null || current.id != incoming.id) return incoming;
    final byId = <String, ConversationMessage>{
      for (final message in current.messages.messages) message.id: message,
    };
    for (final message in incoming.messages.messages) {
      byId[message.id] = message;
    }
    final messages = byId.values.toList()..sort(_compareMessages);
    return current.copyWith(
      messages: incoming.messages.copyWith(messages: messages),
    );
  }

  ConversationDetailState _stateFromSnapshot(
    ConversationDetail detail, {
    required ConversationSnapshotSource source,
  }) {
    final messages = detail.messages.messages;
    return state.copyWith(
      conversationId: detail.id,
      conversation: detail,
      activeAssistantMessageId: _activeAssistantId(messages),
      lastAppliedSequences: {
        for (final message in messages)
          if (message.role == ConversationMessageRole.assistant)
            message.id: message.latestEventSequence,
      },
      hasOlderMessages: detail.messages.hasNextPage,
      olderCursor: detail.messages.endCursor,
      connectionState: ConversationConnectionState.idle,
      snapshotSource: source,
    );
  }

  String? _activeAssistantId(List<ConversationMessage> messages) {
    for (final message in messages.reversed) {
      if (message.role == ConversationMessageRole.assistant &&
          message.status.isActive) {
        return message.id;
      }
    }
    return null;
  }

  ConversationSummary _summaryFromDetail(ConversationDetail detail) {
    final latest = detail.messages.messages.isEmpty
        ? null
        : detail.messages.messages.last;
    return ConversationSummary(
      id: detail.id,
      title: detail.title,
      latestMessagePreview: latest?.content ?? detail.title,
      latestGenerationStatus: latest == null
          ? ConversationGenerationStatus.completed
          : _generationStatus(latest.status),
      hasUnreadReply:
          latest?.role == ConversationMessageRole.assistant &&
          latest?.status == ConversationMessageStatus.completed &&
          !_readAssistantIds.contains(latest?.id),
      lastMessageAt: detail.lastMessageAt,
      createdAt: detail.createdAt,
    );
  }

  ConversationGenerationStatus _generationStatus(
    ConversationMessageStatus status,
  ) => switch (status) {
    ConversationMessageStatus.queued => ConversationGenerationStatus.queued,
    ConversationMessageStatus.generating =>
      ConversationGenerationStatus.generating,
    ConversationMessageStatus.completed =>
      ConversationGenerationStatus.completed,
    ConversationMessageStatus.failed => ConversationGenerationStatus.failed,
  };

  /// Whether this is an assistant reply the server withholds from history.
  bool _isFailedAssistant(ConversationMessage message) =>
      message.role == ConversationMessageRole.assistant &&
      message.status == ConversationMessageStatus.failed;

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

  /// The typed failure for something raised inside a handler.
  ///
  /// A repository call has already been classified at the data boundary, so
  /// that verdict is kept. Anything else raised locally has no business
  /// reason to report.
  static AppFailure _asFailure(Object error) =>
      error is AppFailure ? error : const AppFailure(AppFailureReason.unknown);
}

/// Result of one snapshot fetch, used by handlers to decide on a retry.
///
/// This describes presentation orchestration only, so it stays private to the
/// BLoC rather than becoming a domain concept.
enum _SnapshotOutcome {
  /// The snapshot was applied.
  success,

  /// The fetch failed while a generation is still running, so the route is
  /// showing cached content and the realtime channel needs another attempt.
  offlineWithActiveGeneration,

  /// The fetch failed with no generation left to reconnect to.
  failed,

  /// Superseded by a newer request, or the emitter closed. The caller that
  /// replaced it owns any follow-up.
  aborted,
}
