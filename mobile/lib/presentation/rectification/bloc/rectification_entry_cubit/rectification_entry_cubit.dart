import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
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
/// `@injectable` (factory), resolved at the Home route composition boundary
/// (`HomeDependencies.createRectificationEntry`) and handed to the CTA as a
/// factory, so the card still owns one per card rather than per route.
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
  /// Every tap re-reads the server verdict. That lets a temporary access-policy
  /// change take effect immediately instead of replaying a prior refusal.
  Future<void> entryRequested() async {
    if (_isResolving) return;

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
    } on AppFailure catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: _asFailure(error),
        ),
      );
    } finally {
      _isResolving = false;
    }
  }

  /// Marks the resolved destination as acted on, so the next tap emits a
  /// fresh `success` the listener can react to rather than replaying this one.
  void destinationHandled() {
    emit(const RectificationEntryState());
  }

  /// Forgets any resolved verdict, so the next tap asks the server again.
  ///
  /// Called when the user comes back to Home: whatever they did while away —
  /// subscribing, or simply the month turning over — happened outside this
  /// cubit's sight, and only a re-read can see it.
  void cacheInvalidated() {
    if (state.recommendation == null) return;
    emit(const RectificationEntryState());
  }

  /// The typed failure for something raised inside a handler.
  ///
  /// A repository or stream call has already been classified at the data
  /// boundary, so that verdict is kept; a fault raised locally has no
  /// business reason to report.
  static AppFailure _asFailure(Object error) => error is AppFailure
      ? error
      : const AppFailure(AppFailureReason.unknown);

}
