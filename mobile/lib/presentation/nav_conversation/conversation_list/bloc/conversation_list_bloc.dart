import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';

part 'conversation_list_bloc.freezed.dart';
part 'conversation_list_event.dart';
part 'conversation_list_state.dart';

@injectable
class ConversationListBloc
    extends Bloc<ConversationListEvent, ConversationListState> {
  ConversationListBloc(
    this._repository,
    this._cache,
    @factoryParam this._ownerUserId, [
    @factoryParam this._authBloc,
  ]) : super(const ConversationListState()) {
    _cacheSessionRevision = _authBloc?.cacheSessionRevision;
    on<ConversationListStarted>(_onFirstPageRequested);
    on<ConversationListRefreshed>((event, emit) async {
      try {
        await _onFirstPageRequested(event, emit);
      } finally {
        if (event.completion case final completion?
            when !completion.isCompleted) {
          completion.complete();
        }
      }
    });
    on<ConversationListLoadMoreRequested>(_onLoadMoreRequested);
    on<ConversationListSummaryUpdated>(_onSummaryUpdated);
  }

  final IConversationRepository _repository;
  final IConversationCache _cache;
  final String _ownerUserId;
  final AuthBloc? _authBloc;
  int? _cacheSessionRevision;
  bool get _ownsSession =>
      _authBloc == null ||
      (!_authBloc.isEndingSession &&
          _authBloc.state.user?.id == _ownerUserId &&
          _cacheSessionRevision == _authBloc.cacheSessionRevision);
  var _requestVersion = 0;

  /// Latest locally accepted summary per conversation, kept until a response
  /// at least as recent arrives (one entry per touched conversation).
  final _localOverrides = <String, ConversationSummary>{};
  final _localRevisions = <String, int>{};
  var _localRevision = 0;

  Future<void> _onFirstPageRequested(
    ConversationListEvent event,
    Emitter<ConversationListState> emit,
  ) async {
    if (state.status.isLoading && state.conversations.isEmpty) return;

    final requestVersion = ++_requestVersion;
    final localRevision = _localRevision;
    if (_ownerUserId.isNotEmpty) {
      final cachedEntries = await _cache.readRecent(ownerUserId: _ownerUserId);
      if (emit.isDone || requestVersion != _requestVersion) return;
      final cachedConversations = _cachedConversations(cachedEntries);
      if (cachedConversations.isNotEmpty) {
        emit(
          state.copyWith(
            status: AppBlocStatus.success,
            conversations: _mergeConversations(
              state.conversations,
              cachedConversations,
            ),
            error: null,
          ),
        );
      }
    }
    emit(
      state.copyWith(
        status:
            event is ConversationListRefreshed &&
                (state.status.isSuccess || state.status.isFailure)
            ? AppBlocStatus.refreshing
            : AppBlocStatus.loading,
        error: null,
        isLoadingMore: false,
      ),
    );

    try {
      final page = await _repository.getConversations();
      if (emit.isDone || requestVersion != _requestVersion) return;
      final existing = _afterTerminalPage(page.conversations, localRevision);
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          conversations: _mergeConversations(page.conversations, existing),
          endCursor: page.endCursor,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
      if (_ownsSession && _ownerUserId.isNotEmpty) {
        unawaited(
          _cache.upsertSummaries(
            ownerUserId: _ownerUserId,
            summaries: page.conversations,
          ),
        );
      }
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  List<ConversationSummary> _cachedConversations(
    List<ConversationCacheEntry> entries,
  ) => entries
      .map(_summaryFromCacheEntry)
      .whereType<ConversationSummary>()
      .toList(growable: false);

  ConversationSummary? _summaryFromCacheEntry(ConversationCacheEntry entry) {
    final summary = entry.summary;
    final seed = entry.acceptedSeed;
    if (seed == null) return summary;

    if (summary == null) return _provisionalSummary(seed, entry.updatedAt);
    return summary.copyWith(
      latestMessagePreview: seed.userMessage,
      latestGenerationStatus: seed.generationStatus,
      lastMessageAt: entry.updatedAt,
    );
  }

  ConversationSummary _provisionalSummary(
    ConversationAcceptedSeed seed,
    DateTime updatedAt,
  ) => ConversationSummary(
    id: seed.conversationId,
    title: seed.userMessage,
    latestMessagePreview: seed.userMessage,
    latestGenerationStatus: seed.generationStatus,
    hasUnreadReply: false,
    lastMessageAt: updatedAt,
    createdAt: updatedAt,
  );

  /// Merges sources without rolling a locally completed turn back to queued.
  List<ConversationSummary> _mergeConversations(
    List<ConversationSummary> preferred,
    List<ConversationSummary> fallback,
  ) {
    final byId = <String, ConversationSummary>{};
    for (final conversation in [...fallback, ...preferred]) {
      final current = byId[conversation.id];
      if (current == null ||
          !conversation.lastMessageAt.isBefore(current.lastMessageAt) ||
          identical(current, _localOverrides[conversation.id])) {
        byId[conversation.id] = conversation;
      }
    }
    for (final override in _localOverrides.values.toList()) {
      final current = byId[override.id];
      final localTerminal =
          override.latestGenerationStatus ==
              ConversationGenerationStatus.completed ||
          override.latestGenerationStatus ==
              ConversationGenerationStatus.failed;
      final incomingActive =
          current?.latestGenerationStatus ==
              ConversationGenerationStatus.queued ||
          current?.latestGenerationStatus ==
              ConversationGenerationStatus.generating;
      if (current == null ||
          identical(current, override) ||
          current.lastMessageAt.isBefore(override.lastMessageAt) ||
          (localTerminal &&
              incomingActive &&
              !current.lastMessageAt.isAfter(override.lastMessageAt))) {
        byId[override.id] = override;
      } else {
        _localOverrides.remove(override.id);
      }
    }
    return byId.values.toList()..sort(
      (left, right) => right.lastMessageAt.compareTo(left.lastMessageAt),
    );
  }

  List<ConversationSummary> _afterTerminalPage(
    List<ConversationSummary> rows,
    int startedRevision,
  ) {
    final terminalIds = <String>{};
    for (final row in rows) {
      if ((_localRevisions[row.id] ?? 0) > startedRevision) continue;
      if (row.latestGenerationStatus ==
              ConversationGenerationStatus.completed ||
          row.latestGenerationStatus == ConversationGenerationStatus.failed) {
        terminalIds.add(row.id);
        _localOverrides.remove(row.id);
      }
    }
    return state.conversations
        .where((row) => !terminalIds.contains(row.id))
        .toList();
  }

  void _onSummaryUpdated(
    ConversationListSummaryUpdated event,
    Emitter<ConversationListState> emit,
  ) {
    final summary = event.summary;
    _localRevisions[summary.id] = ++_localRevision;
    _localOverrides[summary.id] = summary;
    emit(
      state.copyWith(
        conversations: [
          for (final item in state.conversations)
            if (item.id != summary.id) item,
          summary,
        ]..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt)),
      ),
    );
  }

  Future<void> _onLoadMoreRequested(
    ConversationListLoadMoreRequested event,
    Emitter<ConversationListState> emit,
  ) async {
    final endCursor = state.endCursor;
    if (state.status.isLoading ||
        state.status.isRefreshing ||
        state.isLoadingMore ||
        !state.hasNextPage ||
        endCursor == null) {
      return;
    }

    final requestVersion = ++_requestVersion;
    final localRevision = _localRevision;
    emit(state.copyWith(isLoadingMore: true, error: null));

    try {
      final page = await _repository.getConversations(after: endCursor);
      if (emit.isDone || requestVersion != _requestVersion) return;
      final existing = _afterTerminalPage(page.conversations, localRevision);

      final conversations = _mergeConversations(existing, page.conversations);
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          conversations: conversations,
          endCursor: page.endCursor,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
      if (_ownsSession && _ownerUserId.isNotEmpty) {
        unawaited(
          _cache.upsertSummaries(
            ownerUserId: _ownerUserId,
            summaries: page.conversations,
          ),
        );
      }
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }
}
