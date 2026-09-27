import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/domain/journal/journal_unlock_failure.dart';

part 'journal_compose_event.dart';
part 'journal_compose_state.dart';

/// Drives G-14..G-17 write/edit: a single draft (title + body) that either
/// creates or updates a [JournalEntry], plus the delete action reachable
/// from edit mode (G-20 delete-confirm modal).
///
/// Brainstorm §3 (D-3): any journal call can re-lock mid-compose with
/// `VAL-001 journal_pin_required` or `AUTH-013`. Neither clears
/// [JournalComposeState.title]/[JournalComposeState.body] — the draft is
/// simply whatever the last `titleChanged`/`bodyChanged` event set, so it
/// survives untouched while [JournalComposeState.unlockRequired] tells the
/// screen to push `Routes.journalPin` and restore the same draft once
/// unlocked.
@injectable
class JournalComposeBloc
    extends Bloc<JournalComposeEvent, JournalComposeState> {
  JournalComposeBloc(this._repository, this._analytics)
    : super(const JournalComposeState()) {
    on<JournalComposeStarted>(_onStarted);
    on<JournalComposeTitleChanged>(_onTitleChanged);
    on<JournalComposeBodyChanged>(_onBodyChanged);
    on<JournalComposeSaveRequested>(_onSaveRequested);
    on<JournalComposeDeleteRequested>(_onDeleteRequested);
    on<JournalComposeUnlockAcknowledged>(_onUnlockAcknowledged);
  }

  final IJournalRepository _repository;
  final IAnalyticsService _analytics;

  void _onStarted(
    JournalComposeStarted event,
    Emitter<JournalComposeState> emit,
  ) {
    final entry = event.entry;
    emit(
      JournalComposeState(
        entryId: entry?.id,
        title: entry?.title ?? '',
        body: entry?.body ?? '',
      ),
    );
  }

  void _onTitleChanged(
    JournalComposeTitleChanged event,
    Emitter<JournalComposeState> emit,
  ) {
    emit(state.copyWith(title: event.title));
  }

  void _onBodyChanged(
    JournalComposeBodyChanged event,
    Emitter<JournalComposeState> emit,
  ) {
    emit(state.copyWith(body: event.body));
  }

  Future<void> _onSaveRequested(
    JournalComposeSaveRequested event,
    Emitter<JournalComposeState> emit,
  ) async {
    if (state.saveStatus.isLoading) return;
    // `body` is the one required field (backend `CreateJournalEntryDto`; title
    // is optional/nullable). The guard belongs here, not only in the screen's
    // pre-save validation: the bloc owns the invariant, so any caller —
    // including a future one that does not route through that screen — cannot
    // POST an empty entry.
    if (state.body.trim().isEmpty) return;

    emit(
      state.copyWith(
        saveStatus: AppBlocStatus.loading,
        unlockRequired: false,
        clearError: true,
      ),
    );

    try {
      final title = state.title.trim().isEmpty ? null : state.title.trim();
      final isCreate = state.entryId == null;
      final saved = isCreate
          ? await _repository.createEntry(body: state.body.trim(), title: title)
          : await _repository.updateEntry(
              state.entryId!,
              body: state.body.trim(),
              title: title,
            );
      if (emit.isDone) return;
      // Distinguishes a new entry from an edit by which call was made, not by
      // the response — the id is present either way.
      unawaited(
        _analytics.logEvent(
          isCreate
              ? AnalyticsEvent.journalEntryCreate
              : AnalyticsEvent.journalEntryUpdate,
          parameters: {AnalyticsParam.entryId: AnalyticsValue.text(saved.id)},
        ),
      );
      emit(
        state.copyWith(saveStatus: AppBlocStatus.success, savedEntry: saved),
      );
    } on ApiException catch (e) {
      if (emit.isDone) return;
      if (_requiresUnlock(e)) {
        emit(
          state.copyWith(
            saveStatus: AppBlocStatus.initial,
            unlockRequired: true,
            error: e,
          ),
        );
        return;
      }
      emit(state.copyWith(saveStatus: AppBlocStatus.failure, error: e));
    }
  }

  Future<void> _onDeleteRequested(
    JournalComposeDeleteRequested event,
    Emitter<JournalComposeState> emit,
  ) async {
    final id = state.entryId;
    if (id == null || state.deleteStatus.isLoading) return;

    emit(
      state.copyWith(
        deleteStatus: AppBlocStatus.loading,
        unlockRequired: false,
        clearError: true,
      ),
    );
    try {
      await _repository.deleteEntry(id);
      if (emit.isDone) return;
      unawaited(
        _analytics.logEvent(
          AnalyticsEvent.journalEntryDelete,
          parameters: {AnalyticsParam.entryId: AnalyticsValue.text(id)},
        ),
      );
      emit(state.copyWith(deleteStatus: AppBlocStatus.success));
    } on ApiException catch (e) {
      if (emit.isDone) return;
      if (_requiresUnlock(e)) {
        emit(
          state.copyWith(
            deleteStatus: AppBlocStatus.initial,
            unlockRequired: true,
            error: e,
          ),
        );
        return;
      }
      emit(state.copyWith(deleteStatus: AppBlocStatus.failure, error: e));
    }
  }

  void _onUnlockAcknowledged(
    JournalComposeUnlockAcknowledged event,
    Emitter<JournalComposeState> emit,
  ) {
    emit(state.copyWith(unlockRequired: false));
  }

  bool _requiresUnlock(ApiException e) => e.requiresJournalUnlock;
}
