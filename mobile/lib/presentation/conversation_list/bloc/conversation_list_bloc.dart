import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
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
    @factoryParam this._ownerUserId,
  ) : super(const ConversationListState()) {
    on<ConversationListStarted>(_onFirstPageRequested);
    on<ConversationListRefreshed>(_onFirstPageRequested);
    on<ConversationListLoadMoreRequested>(_onLoadMoreRequested);
  }

  final IConversationRepository _repository;
  final IConversationCache _cache;
  final String _ownerUserId;
  var _requestVersion = 0;

  Future<void> _onFirstPageRequested(
    ConversationListEvent event,
    Emitter<ConversationListState> emit,
  ) async {
    if (state.status.isLoading && state.conversations.isEmpty) return;

    final requestVersion = ++_requestVersion;
    if (event is ConversationListStarted &&
        state.conversations.isEmpty &&
        _ownerUserId.isNotEmpty) {
      final cachedEntries = await _cache.readRecent(ownerUserId: _ownerUserId);
      if (emit.isDone || requestVersion != _requestVersion) return;
      final cachedConversations = cachedEntries
          .map((entry) => entry.summary)
          .whereType<ConversationSummary>()
          .toList(growable: false);
      if (cachedConversations.isNotEmpty) {
        emit(
          state.copyWith(
            status: AppBlocStatus.success,
            conversations: cachedConversations,
            endCursor: null,
            hasNextPage: false,
            error: null,
          ),
        );
      }
    }
    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        error: null,
        isLoadingMore: false,
      ),
    );

    try {
      final page = await _repository.getConversations();
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          conversations: page.conversations,
          endCursor: page.endCursor,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
      if (_ownerUserId.isNotEmpty) {
        unawaited(
          _cache.upsertSummaries(
            ownerUserId: _ownerUserId,
            summaries: page.conversations,
          ),
        );
      }
    } on ApiException catch (error) {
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

  Future<void> _onLoadMoreRequested(
    ConversationListLoadMoreRequested event,
    Emitter<ConversationListState> emit,
  ) async {
    final endCursor = state.endCursor;
    if (state.status.isLoading ||
        state.isLoadingMore ||
        !state.hasNextPage ||
        endCursor == null) {
      return;
    }

    final requestVersion = ++_requestVersion;
    emit(state.copyWith(isLoadingMore: true, error: null));

    try {
      final page = await _repository.getConversations(after: endCursor);
      if (emit.isDone || requestVersion != _requestVersion) return;

      final existingIds = state.conversations
          .map((conversation) => conversation.id)
          .toSet();
      final conversations = [
        ...state.conversations,
        ...page.conversations.where(
          (conversation) => existingIds.add(conversation.id),
        ),
      ];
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
      if (_ownerUserId.isNotEmpty) {
        unawaited(
          _cache.upsertSummaries(
            ownerUserId: _ownerUserId,
            summaries: page.conversations,
          ),
        );
      }
    } on ApiException catch (error) {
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
