import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

part 'home_upcoming_transits_cubit.freezed.dart';
part 'home_upcoming_transits_state.dart';

/// Owns the Home orbit's read of the user's upcoming transits and the
/// loading/empty/failure states the orbit renders around it.
///
/// `@injectable` (factory), resolved at the Home route composition boundary
/// (`HomeDependencies.createUpcomingTransits`) and provided by the shell,
/// which reloads it when the user's astrology mode changes: the server
/// answers in the user's stored mode.
@injectable
class HomeUpcomingTransitsCubit extends Cubit<HomeUpcomingTransitsState> {
  HomeUpcomingTransitsCubit(this._repository)
    : super(const HomeUpcomingTransitsState.loading());

  final ITransitRepository _repository;

  /// Identifies the latest load, so an answer to a superseded one — a retry
  /// or a mode-change reload overtook it — cannot overwrite the newer state.
  int _load = 0;

  /// Loads the upcoming transits, or reloads them for a retry or a mode
  /// change. Always passes through [HomeUpcomingTransitsState.loading].
  Future<void> load() async {
    final load = ++_load;
    emit(const HomeUpcomingTransitsState.loading());
    try {
      final transits = await _repository.loadUpcoming();
      if (isClosed || load != _load) return;
      emit(
        transits.isEmpty
            ? const HomeUpcomingTransitsState.empty()
            : HomeUpcomingTransitsState.success(transits),
      );
    } on AppFailure catch (e) {
      if (isClosed || load != _load) return;
      if (!e.isCancelled) {
        // The orbit renders a localized retry state; the cause is kept here.
        appTalker.error(e.toString());
      }
      emit(const HomeUpcomingTransitsState.failure());
    }
  }
}
