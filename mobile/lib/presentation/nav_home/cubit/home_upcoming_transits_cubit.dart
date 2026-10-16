import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/domain/transit/i_upcoming_transit_cache.dart';

part 'home_upcoming_transits_cubit.freezed.dart';
part 'home_upcoming_transits_state.dart';

/// Owns the Home orbit's upcoming transits: the last list cached for the
/// user, mode and language, shown at once, and the fresh read that replaces it.
///
/// Stale-while-revalidate: a cached list shows without a loading state while
/// the refresh runs; only a first load with nothing cached shows the
/// skeleton, and only a failure with nothing cached shows the retry.
///
/// `@injectable` (factory), resolved at the Home route composition boundary
/// (`HomeDependencies.createUpcomingTransits`) and provided by the shell,
/// which reloads it when the user's astrology mode changes: the server
/// answers in the user's stored mode.
@injectable
class HomeUpcomingTransitsCubit extends Cubit<HomeUpcomingTransitsState> {
  HomeUpcomingTransitsCubit(this._repository, this._cache)
    : super(const HomeUpcomingTransitsState.initial());

  final ITransitRepository _repository;
  final IUpcomingTransitCache _cache;

  /// Supplied by the account-owned Home composition to reject departing work.
  bool Function()? isSessionCurrent;
  bool get _canWriteCache => isSessionCurrent?.call() ?? true;

  /// Identifies the latest load, so an answer to a superseded one — a retry
  /// or a mode-change reload overtook it — can neither show nor be stored.
  int _load = 0;
  (String, AstrologyMode, String)? _identity;

  /// Shows what is cached for [ownerUserId] in [mode], if anything, then
  /// refreshes it. Also the retry, and the reload on a mode change.
  Future<void> load({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  }) async {
    final load = ++_load;
    final identity = (ownerUserId, mode, languageCode);
    if (_identity != null && _identity != identity) {
      emit(const HomeUpcomingTransitsState.loading());
    }
    _identity = identity;
    final cached = await _cache.read(
      ownerUserId: ownerUserId,
      mode: mode,
      languageCode: languageCode,
    );
    if (isClosed || load != _load) return;
    emit(
      cached == null
          ? const HomeUpcomingTransitsState.loading()
          : _stateOf(cached),
    );

    try {
      final transits = await _repository.loadUpcoming(
        languageCode: languageCode,
      );
      if (isClosed || load != _load || !_canWriteCache) return;
      if (cached != null && listEquals(cached, transits)) return;
      emit(_stateOf(transits));
      await _cache.write(
        ownerUserId: ownerUserId,
        mode: mode,
        languageCode: languageCode,
        transits: transits,
      );
    } on AppFailure catch (e) {
      if (isClosed || load != _load || !_canWriteCache) return;
      if (!e.isCancelled) {
        // The cause is kept here; the orbit shows the cached list, or a
        // localized retry when there is none.
        appTalker.error(e.toString());
      }
      if (cached == null) emit(const HomeUpcomingTransitsState.failure());
    }
  }

  static HomeUpcomingTransitsState _stateOf(List<TransitEvent> transits) =>
      transits.isEmpty
      ? const HomeUpcomingTransitsState.empty()
      : HomeUpcomingTransitsState.success(transits);
}
