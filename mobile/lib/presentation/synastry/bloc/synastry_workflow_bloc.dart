import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/notifications/push_message.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/presentation/synastry/bloc/synastry_turn_push.dart';

part 'synastry_workflow_bloc.freezed.dart';
part 'synastry_workflow_event.dart';
part 'synastry_workflow_state.dart';

/// Owns the Synastry tab's profiles, wallet, selection and submission.
@injectable
class SynastryWorkflowBloc
    extends Bloc<SynastryWorkflowEvent, SynastryWorkflowState> {
  SynastryWorkflowBloc(
    this._repository, {
    PushNotificationService? pushNotificationService,
    EventTrackingManager? eventTracking,
  })
    // ignore: prefer_initializing_formals
    : _pushNotificationService = pushNotificationService,
       // ignore: prefer_initializing_formals
       _eventTracking = eventTracking,
       super(const SynastryWorkflowState()) {
    on<SynastryWorkflowStarted>(_onLoad);
    on<SynastryWorkflowRefreshed>(_onLoad);
    on<SynastryWorkflowProfileSelected>(_onProfileSelected);
    on<SynastryWorkflowProfileOpened>(_onProfileOpened);
    on<SynastryWorkflowIntentSelected>(_onIntentSelected);
    on<SynastryWorkflowWindowSelected>(_onWindowSelected);
    on<SynastryWorkflowModeSelected>(_onModeSelected);
    on<SynastryWorkflowSubmissionRequested>(_onSubmit);
    on<SynastryWorkflowProfileCreated>(_onProfileCreated);
    on<SynastryWorkflowPartnerSaved>(_onPartnerSaved);
    on<SynastryWorkflowSubmissionHandled>(_onSubmissionHandled);
    on<SynastryWorkflowPendingTurnPolled>(_onPendingTurnPolled);
    // Optional: absent in most tests, which then rely on the poll alone.
    // Production always has one — see the DI-generated factory.
    _pushSubscription = _pushNotificationService?.foregroundMessages.listen(
      _onForegroundPush,
    );
  }

  /// Goal sent for a reading the tab starts itself.
  ///
  /// The tab dropped its goal chips, and the partner record has no goal of
  /// its own yet, so every tab-initiated reading asks the same question.
  static const _defaultIntent = SynastryRelationshipIntent.love;

  /// Upper bound on the reading pages scanned to pair partners with their
  /// newest reading. The profile cap is small, so this covers far more
  /// readings than a partner list can need.
  static const _maxPairingPages = 5;

  /// Poll the first two generation phases; finalization is push-driven.
  static const _pendingPollInterval = Duration(seconds: 10);

  /// Upper bound on polling, after which the view stops asking rather than
  /// waking the device forever behind a job that may have stalled.
  ///
  /// Thirty ten-second polls bound the pre-finalization wait to five minutes.
  static const _maxPendingPolls = 30;

  final ISynastryRepository _repository;
  final PushNotificationService? _pushNotificationService;
  final EventTrackingManager? _eventTracking;
  var _loadVersion = 0;
  Timer? _pendingPollTimer;
  var _pendingPollCount = 0;
  bool _pendingReadInFlight = false;

  /// Foreground pushes, listened to for the bloc's whole lifetime rather than
  /// only around a pending turn: [_onForegroundPush] is a cheap no-op with no
  /// pending turn to match, so there is no separate start/stop to keep in
  /// sync with [_startPendingPoll]/[_stopPendingPoll].
  StreamSubscription<PushMessage>? _pushSubscription;

  Future<void> _onLoad(
    SynastryWorkflowEvent event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (event is SynastryWorkflowStarted && state.status.isSuccess) return;
    final requestVersion = ++_loadVersion;
    // Keep cached profiles visible while a refresh is resolving.
    emit(
      state.copyWith(
        status: event is SynastryWorkflowRefreshed
            ? AppBlocStatus.refreshing
            : AppBlocStatus.loading,
        error: null,
      ),
    );
    try {
      final profilesAndWallet = await Future.wait<Object>([
        _repository.getProfiles(),
        _repository.getWallet(),
      ]);
      if (emit.isDone || requestVersion != _loadVersion) return;
      final profiles = profilesAndWallet[0] as List<SynastryProfile>;
      final wallet = profilesAndWallet[1] as SynastryWallet;
      final selectedId = state.selectedProfileId;
      final latestTurns = await _loadLatestTurns();
      if (emit.isDone || requestVersion != _loadVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          profiles: profiles,
          wallet: wallet,
          latestTurns: latestTurns,
          selectedProfileId:
              profiles.any(
                (p) =>
                    p.id == selectedId &&
                    p.status == SynastryProfileStatus.active,
              )
              ? selectedId
              : null,
          error: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _loadVersion) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (_) {
      if (emit.isDone || requestVersion != _loadVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: const AppFailure(AppFailureReason.unknown),
        ),
      );
    }
  }

  /// Newest reading per partner, paired across the paginated reading list.
  ///
  /// A partner's only reading can sit well past the first page once other
  /// partners accumulate newer ones, so this follows `hasNextPage` instead of
  /// pairing from page one alone. The scan is bounded by
  /// [_maxPairingPages]; beyond that a partner simply has no paired reading
  /// rather than the tab issuing unbounded requests.
  ///
  /// The pairing is a supporting detail of the partner list, so a failure
  /// here leaves the partners and wallet usable rather than failing the tab.
  Future<Map<String, SynastryTurn>> _loadLatestTurns() async {
    final latest = <String, SynastryTurn>{};
    try {
      for (var page = 1; page <= _maxPairingPages; page++) {
        final result = await _repository.getTurns(page: page);
        for (final turn in result.turns) {
          final current = latest[turn.profileId];
          if (current == null || turn.createdAt.isAfter(current.createdAt)) {
            latest[turn.profileId] = turn;
          }
        }
        if (!result.hasNextPage) break;
      }
      return latest;
    } on Object {
      // Keep whatever pages already resolved; a later page failing should not
      // discard the partners this scan already paired.
      return latest;
    }
  }

  void _onProfileSelected(
    SynastryWorkflowProfileSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) {
    if (!state.profiles.any(
      (p) =>
          p.id == event.profileId && p.status == SynastryProfileStatus.active,
    )) {
      return;
    }
    emit(state.copyWith(selectedProfileId: event.profileId, error: null));
  }

  /// Selects the tapped partner and sends their reading in one step.
  ///
  /// The tab no longer asks for a goal, so the request carries
  /// [_defaultIntent]. `POST /synastry` returns the partner's existing turn
  /// for an unchanged request shape, so re-opening a partner costs no turn.
  Future<void> _onProfileOpened(
    SynastryWorkflowProfileOpened event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (state.isSubmitting || state.isCreatingProfile) return;
    if (!state.profiles.any(
      (p) =>
          p.id == event.profileId && p.status == SynastryProfileStatus.active,
    )) {
      return;
    }
    emit(state.copyWith(selectedProfileId: event.profileId, error: null));
    await _submitTurn(
      emit,
      profileId: event.profileId,
      intent: _defaultIntent,
      mode: state.astrologyMode,
      window:
          state.latestTurnFor(event.profileId)?.dashaWindowPreset ??
          state.windowPreset,
    );
  }

  void _onIntentSelected(
    SynastryWorkflowIntentSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) => emit(state.copyWith(relationshipIntent: event.intent));

  void _onWindowSelected(
    SynastryWorkflowWindowSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) => emit(state.copyWith(windowPreset: event.windowPreset));

  /// Creates the partner and immediately sends their reading.
  ///
  /// Both steps run in one handler so they are awaited in order: the reading
  /// needs the id the creation returns, and two separate events could overlap
  /// under the default transformer. A failed creation returns before any turn
  /// is spent.
  Future<void> _onPartnerSaved(
    SynastryWorkflowPartnerSaved event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (state.isCreatingProfile || state.isSubmitting) return;

    final profile = await _createProfile(
      event.input,
      emit,
      relation: event.intent,
    );
    if (profile == null || emit.isDone || isClosed) return;

    await _submitTurn(
      emit,
      profileId: profile.id,
      intent: event.intent,
      mode: state.astrologyMode,
      window: event.windowPreset,
    );
  }

  void _onModeSelected(
    SynastryWorkflowModeSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) => emit(state.copyWith(astrologyMode: event.astrologyMode));

  Future<void> _onSubmit(
    SynastryWorkflowSubmissionRequested event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (state.isSubmitting || !state.canSubmit) return;
    await _submitTurn(
      emit,
      profileId: state.selectedProfileId!,
      intent: state.relationshipIntent!,
      mode: state.astrologyMode,
      window: state.windowPreset,
    );
  }

  /// Spends a pooled turn and starts polling the accepted reading.
  ///
  /// Shared by the tab's CTA and the create-partner sheet, so both report the
  /// same submit status and reach the pending view the same way.
  Future<void> _submitTurn(
    Emitter<SynastryWorkflowState> emit, {
    required String profileId,
    required SynastryRelationshipIntent intent,
    required AstrologyMode mode,
    required SynastryWindowPreset window,
  }) async {
    emit(state.copyWith(submitStatus: AppBlocStatus.loading, error: null));
    try {
      final pending = await _repository.submitTurn(
        profileId: profileId,
        relationshipIntent: intent,
        astrologyMode: mode,
        windowPreset: window,
      );
      if (emit.isDone) return;
      final knownTurn = state.latestTurnFor(profileId);
      if (knownTurn?.id != pending.id && state.pendingTurn?.id != pending.id) {
        unawaited(_eventTracking?.reportSynastryRequested());
      }
      emit(
        state.copyWith(
          submitStatus: AppBlocStatus.success,
          pendingTurn: pending,
          latestTurns: {...state.latestTurns, profileId: pending},
          relationshipIntent: intent,
          windowPreset: window,
        ),
      );
      _startPendingPoll();
    } on AppFailure catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: AppBlocStatus.failure, error: error));
    } catch (_) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submitStatus: AppBlocStatus.failure,
          error: const AppFailure(AppFailureReason.unknown),
        ),
      );
    }
  }

  Future<void> _onProfileCreated(
    SynastryWorkflowProfileCreated event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (state.isCreatingProfile) return;
    await _createProfile(event.input, emit);
  }

  /// Saves one partner, selecting it on success. Returns null when the save
  /// failed, so a caller that also wanted to send a reading can stop.
  Future<SynastryProfile?> _createProfile(
    CreateSynastryProfile input,
    Emitter<SynastryWorkflowState> emit, {
    SynastryRelationshipIntent? relation,
  }) async {
    emit(
      state.copyWith(
        createProfileStatus: AppBlocStatus.loading,
        profileCreatedId: null,
        error: null,
      ),
    );
    try {
      final profile = await _repository.createProfile(input);
      if (emit.isDone) return null;
      final wallet = await _repository.getWallet();
      if (emit.isDone) return null;
      unawaited(_eventTracking?.reportProfileAdded(wallet, relation: relation));
      emit(
        state.copyWith(
          createProfileStatus: AppBlocStatus.success,
          profiles: [profile, ...state.profiles],
          selectedProfileId: profile.id,
          profileCreatedId: profile.id,
          wallet: wallet,
          error: null,
        ),
      );
      return emit.isDone ? null : profile;
    } on AppFailure catch (error) {
      if (emit.isDone) return null;
      emit(
        state.copyWith(
          createProfileStatus: AppBlocStatus.failure,
          error: error,
        ),
      );
      return null;
    } catch (_) {
      if (emit.isDone) return null;
      emit(
        state.copyWith(
          createProfileStatus: AppBlocStatus.failure,
          error: const AppFailure(AppFailureReason.unknown),
        ),
      );
      return null;
    }
  }

  void _onSubmissionHandled(
    SynastryWorkflowSubmissionHandled event,
    Emitter<SynastryWorkflowState> emit,
  ) {
    _stopPendingPoll();
    emit(state.copyWith(pendingTurn: null));
  }

  /// Re-reads the accepted turn until it leaves `pending`.
  ///
  /// A failure is swallowed on purpose: a dropped poll is not a reason to tear
  /// the pending view down, and the next tick simply asks again. The turn is
  /// already accepted and its wallet turn already spent, so nothing here can
  /// be retried into a second spend.
  Future<void> _onPendingTurnPolled(
    SynastryWorkflowPendingTurnPolled event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    final pending = state.pendingTurn;
    if (pending == null || pending.status != SynastryTurnStatus.pending) {
      _stopPendingPoll();
      return;
    }
    if (_pendingReadInFlight) return;
    _pendingReadInFlight = true;
    try {
      final turn = await _repository.getTurn(pending.id);
      if (emit.isDone || isClosed) return;
      // The user may have dismissed the pending view between the request and
      // its response; do not resurrect a turn the state already cleared.
      if (state.pendingTurn?.id != pending.id) return;
      if (turn.status != SynastryTurnStatus.pending ||
          turn.progressPercent >= 90) {
        _stopPendingPoll();
      }
      emit(
        state.copyWith(
          pendingTurn: turn,
          latestTurns: {...state.latestTurns, turn.profileId: turn},
        ),
      );
    } on Object {
      // Keep polling; the next tick retries.
    } finally {
      _pendingReadInFlight = false;
    }
  }

  /// Short-circuits the pending poll the moment a matching foreground push
  /// arrives.
  ///
  /// The push never carries reading content — see [SynastryTurnPush] — so
  /// this only decides whether to ask now; [_onPendingTurnPolled] stays the
  /// single place that reads the turn and updates state, whether it runs on
  /// this fast path or on the next timer tick.
  void _onForegroundPush(PushMessage message) {
    final data = message.data;
    final pendingId = state.pendingTurn?.id;
    if (kDebugMode) {
      appTalker.debug(
        '[SynastryPush] received data=$data, current pendingTurn.id=$pendingId',
      );
    }
    if (pendingId == null) {
      if (kDebugMode) {
        appTalker.debug(
          '[SynastryPush] ignored: no pending turn to match against '
          '(not on the pending flow, or it already resolved)',
        );
      }
      return;
    }
    final resolves = SynastryTurnPush.resolves(data, turnId: pendingId);
    if (kDebugMode) {
      appTalker.debug(
        '[SynastryPush] SynastryTurnPush.resolves(turnId: $pendingId) = $resolves',
      );
    }
    if (!resolves) return;
    if (kDebugMode) {
      appTalker.debug('[SynastryPush] re-checking turn $pendingId now');
    }
    add(const SynastryWorkflowEvent.pendingTurnPolled());
  }

  void _startPendingPoll() {
    _stopPendingPoll();
    _pendingPollCount = 0;
    final turn = state.pendingTurn;
    if (turn == null ||
        turn.status != SynastryTurnStatus.pending ||
        turn.progressPercent >= 90) {
      return;
    }
    _pendingPollTimer = Timer.periodic(_pendingPollInterval, (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (++_pendingPollCount > _maxPendingPolls) {
        _stopPendingPoll();
        return;
      }
      add(const SynastryWorkflowEvent.pendingTurnPolled());
    });
  }

  void _stopPendingPoll() {
    _pendingPollTimer?.cancel();
    _pendingPollTimer = null;
  }

  @override
  Future<void> close() {
    _stopPendingPoll();
    unawaited(_pushSubscription?.cancel());
    return super.close();
  }
}
