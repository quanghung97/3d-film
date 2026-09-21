import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';

part 'rectification_entry_state.dart';
part 'rectification_entry_cubit.freezed.dart';

/// Resolves where a rectification entry point (Home's CTA) should lead,
/// before the user leaves the screen they are on.
///
/// Without this, a caller with no allowance left walks the whole
/// intro → screening → Q&A flow only to be refused mid-stream, as far from
/// the cause as the flow allows. One call up front turns that into an
/// immediate, accurate answer.
///
/// `@injectable` (factory), resolved at the call site via
/// `sl<RectificationEntryCubit>()`, mirroring the other rectification blocs.
@injectable
class RectificationEntryCubit extends Cubit<RectificationEntryState> {
  RectificationEntryCubit(this._repository)
    : super(const RectificationEntryState());

  final IRectificationRepository _repository;

  /// Synchronous rapid-double-tap guard. A guard read from `state` would
  /// race the second tap against the first one's in-flight emit; a plain
  /// field set before the first `await` cannot.
  bool _isResolving = false;

  /// Resolves the destination for one tap.
  ///
  /// A cached verdict is only trusted when it refuses — paywall or a spent
  /// allowance — because a refusal leads nowhere, and the one thing that can
  /// lift it while the user sits on Home is a plan change, which
  /// [currentPlan] catches. Anything that would navigate re-reads first: the
  /// swap window closes and the allowance is spent server-side between taps,
  /// so pushing on a stale `intro` or `swap` lands the user on a screen the
  /// backend then refuses.
  Future<void> entryRequested({PaymentPlan? currentPlan}) async {
    if (_isResolving) return;

    final cached = state.recommendation;
    if (cached != null &&
        (currentPlan == null || cached.plan == currentPlan) &&
        _isRefusal(cached.entryTarget)) {
      emit(state.copyWith(status: AppBlocStatus.success, error: null));
      return;
    }

    _isResolving = true;
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final recommendation = await _repository.loadRecommendation();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          recommendation: recommendation,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    } finally {
      _isResolving = false;
    }
  }

  /// Marks the resolved destination as acted on, so the next tap emits a
  /// fresh `success` the listener can react to rather than replaying this
  /// one. The recommendation itself is kept for the refusal fast path above.
  void destinationHandled() {
    emit(
      RectificationEntryState(
        recommendation: _isRefusal(state.target) ? state.recommendation : null,
      ),
    );
  }

  /// Forgets the cached verdict, so the next tap asks the server again.
  ///
  /// Called when the user comes back to Home: whatever they did while away —
  /// subscribing, or simply the month turning over — happened outside this
  /// cubit's sight, and only a re-read can see it.
  void cacheInvalidated() {
    if (state.recommendation == null) return;
    emit(const RectificationEntryState());
  }

  /// Whether [target] keeps the user on Home. A refusal is safe to replay;
  /// a destination is not.
  static bool _isRefusal(RectificationEntryTarget? target) =>
      target == RectificationEntryTarget.paywall ||
      target == RectificationEntryTarget.quotaBlocked;
}
