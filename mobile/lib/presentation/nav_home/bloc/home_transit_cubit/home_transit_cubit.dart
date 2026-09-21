import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

part 'home_transit_state.dart';
part 'home_transit_cubit.freezed.dart';

/// Owns Home's transit overview: the one read of the panchanga feed and the
/// loading/empty/failure states the section renders around it.
///
/// `@injectable` (factory), resolved at the call site via
/// `sl<HomeTransitCubit>()`, mirroring the other Home-scoped cubits.
@injectable
class HomeTransitCubit extends Cubit<HomeTransitState> {
  HomeTransitCubit(this._repository) : super(const HomeTransitState());

  final ITransitRepository _repository;

  /// Synchronous in-flight guard. Home rebuilds on unrelated state (auth,
  /// the notification badge), and a guard read from `state` would race a
  /// second call against the first one's pending emit; a plain field set
  /// before the first `await` cannot.
  bool _isLoading = false;

  /// Reads the feed once. Repeat calls while one is in flight are dropped
  /// rather than queued — they would fetch the same fortnight twice.
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    emit(state.copyWith(status: AppBlocStatus.loading));

    try {
      final feed = await _repository.loadLatest();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          // The backend window spans a fortnight; the overview shows only
          // its first few rows. Each kind is capped on its own, so a busy
          // aspect window cannot push every event off the section.
          events: feed.events
              .take(ITransitRepository.homeOverviewLimit)
              .toList(growable: false),
          aspects: feed.aspects
              .take(ITransitRepository.homeOverviewLimit)
              .toList(growable: false),
        ),
      );
    } on ApiException {
      if (isClosed) return;
      // No rows alongside a failure: Home hides the section rather than
      // rendering a partially-filled list under a heading.
      emit(const HomeTransitState(status: AppBlocStatus.failure));
    } finally {
      _isLoading = false;
    }
  }
}
