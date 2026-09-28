import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

part 'home_transit_bloc.freezed.dart';
part 'home_transit_event.dart';
part 'home_transit_state.dart';

/// Owns Home's transit overview: the one read of the panchanga feed and the
/// loading/empty/failure states the section renders around it.
///
/// `@injectable` (factory), resolved at the Home route composition boundary
/// (`HomeDependencies.createHomeTransit`) and provided to the shell, mirroring
/// the other Home-scoped blocs.
@injectable
class HomeTransitBloc extends Bloc<HomeTransitEvent, HomeTransitState> {
  HomeTransitBloc(
    this._repository, {
    // A test seam, not a dependency: DI must pass the default rather than try
    // to resolve an unregistered HomeTransitState.
    @ignoreParam HomeTransitState initialState = const HomeTransitState(),
  }) : super(initialState) {
    on<HomeTransitStarted>(_onStarted);
    on<HomeTransitRefreshed>(_onRefreshed);
  }

  final ITransitRepository _repository;

  /// Handles the initial load. Repeated starts after data is available are
  /// ignored because Home only needs one feed read for the current flow.
  Future<void> _onStarted(
    HomeTransitStarted event,
    Emitter<HomeTransitState> emit,
  ) async {
    if (state.hasData ||
        state.status == AppBlocStatus.loading ||
        state.status == AppBlocStatus.refreshing) {
      return;
    }
    await _load(emit, mode: event.mode);
  }

  /// Handles explicit refresh and retry. Unlike [HomeTransitStarted], this
  /// event intentionally reloads an already populated or settled feed.
  Future<void> _onRefreshed(
    HomeTransitRefreshed event,
    Emitter<HomeTransitState> emit,
  ) async {
    await _load(emit, mode: event.mode, isRefresh: true);
  }

  Future<void> _load(
    Emitter<HomeTransitState> emit, {
    required AstrologyMode mode,
    bool isRefresh = false,
  }) async {
    final hasCachedData = state.hasData;
    // A refresh with cached rows keeps them rendered until the new feed wins.
    emit(
      state.copyWith(
        status: isRefresh && hasCachedData
            ? AppBlocStatus.refreshing
            : AppBlocStatus.loading,
      ),
    );

    try {
      final feed = await _repository.loadLatest(mode);
      if (emit.isDone) return;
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
    } on AppFailure catch (e) {
      if (emit.isDone) return;
      if (!e.isCancelled) {
        // The UI renders a localized retry state. Logging the typed failure
        // must not depend on a mounted router.
        appTalker.error(e.toString());
      }
      emit(state.copyWith(status: AppBlocStatus.failure));
    }
  }
}
