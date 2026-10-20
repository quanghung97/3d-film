import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_snapshot.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/domain/transit/i_upcoming_transit_cache.dart';

part 'home_upcoming_transits_cubit.freezed.dart';
part 'home_upcoming_transits_state.dart';

/// Keeps Home's server response until its next event transition or 24 hours.
/// Same-context refreshes retain the cards; a changed context clears them.
@injectable
class HomeUpcomingTransitsCubit extends Cubit<HomeUpcomingTransitsState> {
  HomeUpcomingTransitsCubit(
    ITransitRepository repository,
    IUpcomingTransitCache cache,
  ) : this.withClock(repository, cache, DateTime.now);

  HomeUpcomingTransitsCubit.withClock(
    this._repository,
    this._cache,
    this._now, {
    Duration Function()? refreshJitter,
  }) : _refreshJitter = refreshJitter ?? _randomJitter,
       super(const HomeUpcomingTransitsState.initial());

  final ITransitRepository _repository;
  final IUpcomingTransitCache _cache;
  final DateTime Function() _now;
  final Duration Function() _refreshJitter;

  bool Function()? isSessionCurrent;
  bool get _isCurrent => !isClosed && (isSessionCurrent?.call() ?? true);

  int _load = 0;
  (String, AstrologyMode, String, String)? _identity;
  UpcomingTransitSnapshot? _snapshot;
  Future<void>? _inFlight;
  Timer? _timer;
  bool _foreground = true;
  bool _forceRefreshPending = false;
  int _failures = 0;
  DateTime? _retryAt;

  /// Coalesces repeated triggers; [forceRefresh] bypasses snapshot freshness.
  Future<void> load({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
    String contextKey = '',
    bool forceRefresh = false,
  }) {
    if (!_isCurrent) return Future.value();
    final identity = (ownerUserId, mode, languageCode, contextKey);
    if (_identity != identity) {
      ++_load;
      _timer?.cancel();
      _snapshot = null;
      _inFlight = null;
      _retryAt = null;
      _failures = 0;
      _forceRefreshPending = false;
      if (_identity != null) emit(const HomeUpcomingTransitsState.loading());
      _identity = identity;
      return _start(readCache: true, forceRefresh: forceRefresh);
    }
    if (_inFlight case final pending?) return pending;
    if (forceRefresh) {
      _failures = 0;
      _retryAt = null;
      return _start(forceRefresh: true);
    }
    if (_failures >= 2) return Future.value();
    if (_retryAt?.isAfter(_now()) ?? false) {
      _schedule();
      return Future.value();
    }
    if (_snapshot != null && !_isDue) {
      _schedule();
      return Future.value();
    }
    return _start();
  }

  /// Starts a new attempt with one automatic retry in the current context.
  Future<void> refresh() {
    if (!_isCurrent || _identity == null) return Future.value();
    if (_inFlight case final pending?) return pending;
    _failures = 0;
    _retryAt = null;
    return _start();
  }

  /// Backgrounding cancels the timer; resume honors due or forced refreshes.
  void setForeground(bool foreground) {
    if (!_isCurrent || _foreground == foreground) return;
    _foreground = foreground;
    _timer?.cancel();
    if (foreground) _schedule();
  }

  Future<void> _start({bool readCache = false, bool forceRefresh = false}) {
    final identity = _identity!;
    final load = _load;
    _timer?.cancel();
    _forceRefreshPending |= forceRefresh;
    final pending =
        _readOrFetch(
          load,
          identity,
          readCache: readCache,
          forceRefresh: _forceRefreshPending,
        ).whenComplete(() {
          if (!_isCurrent || load != _load) return;
          _inFlight = null;
          _schedule();
        });
    _inFlight = pending;
    return pending;
  }

  Future<void> _readOrFetch(
    int load,
    (String, AstrologyMode, String, String) identity, {
    required bool readCache,
    required bool forceRefresh,
  }) async {
    final (owner, mode, language, contextKey) = identity;
    bool current() => _isCurrent && load == _load;
    if (readCache) {
      final cached = await _cache.read(
        ownerUserId: owner,
        mode: mode,
        languageCode: language,
      );
      if (!current()) return;
      if (cached != null && cached.contextKey == contextKey) {
        _snapshot = cached;
        emit(_stateOf(cached.transits));
      }
    }
    if (!current()) return;
    if (_snapshot == null) emit(const HomeUpcomingTransitsState.loading());
    if (!_foreground ||
        (!forceRefresh && _snapshot != null && !_isDue && readCache)) {
      return;
    }
    _forceRefreshPending = false;

    // Start time is conservative: a transition crossed during the request
    // remains due instead of being hidden by its eventual completion time.
    final fetchedAt = _now().toUtc();
    try {
      final transits = await _repository.loadUpcoming(languageCode: language);
      if (!current()) return;
      _snapshot = UpcomingTransitSnapshot(
        transits: transits,
        fetchedAt: fetchedAt,
        contextKey: contextKey,
      );
      _failures = 0;
      _retryAt = null;
      emit(_stateOf(transits));
      // Equal cards still renew freshness metadata.
      await _cache.write(
        ownerUserId: owner,
        mode: mode,
        languageCode: language,
        transits: transits,
        fetchedAt: fetchedAt,
        contextKey: contextKey,
      );
    } on AppFailure catch (error) {
      if (!current()) return;
      if (!error.isCancelled) appTalker.error(error.toString());
      if (_snapshot == null) emit(const HomeUpcomingTransitsState.failure());
      _failures++;
      _retryAt = _failures == 1
          ? _now().add(const Duration(seconds: 30))
          : null;
    }
  }

  bool get _isDue =>
      _snapshot == null ||
      _snapshot!.fetchedAt.isAfter(_now()) ||
      !_nextRefreshAt(_snapshot!).isAfter(_now());

  DateTime _nextRefreshAt(UpcomingTransitSnapshot snapshot) {
    var next = snapshot.fetchedAt.add(const Duration(hours: 24));
    void consider(DateTime? boundary) {
      if (boundary != null &&
          boundary.isAfter(snapshot.fetchedAt) &&
          boundary.isBefore(next)) {
        next = boundary;
      }
    }

    for (final transit in snapshot.transits) {
      final window = transit.narrativeWindow;
      final start = window?.startAtUtc ?? transit.occursAt;
      final end = window?.endAtUtc;
      // Point events remain future at exact equality in Core. Cross that
      // instant before refetching, rather than repeatedly asking at equality.
      consider(end == null ? start.add(const Duration(seconds: 1)) : start);
      consider(end);
    }
    return next;
  }

  void _schedule() {
    _timer?.cancel();
    if (!_isCurrent ||
        !_foreground ||
        _identity == null ||
        _inFlight != null ||
        _failures >= 2) {
      return;
    }
    final now = _now();
    final due =
        _retryAt ??
        (_forceRefreshPending ||
                _snapshot == null ||
                _snapshot!.fetchedAt.isAfter(now)
            ? now
            : _nextRefreshAt(_snapshot!));
    final delay = due.isAfter(now) ? due.difference(now) : Duration.zero;
    _timer = Timer(delay + _refreshJitter(), () {
      if (_isCurrent && _foreground) unawaited(_start());
    });
  }

  static Duration _randomJitter() =>
      Duration(milliseconds: Random().nextInt(1001));

  @override
  Future<void> close() {
    ++_load;
    _timer?.cancel();
    return super.close();
  }

  static HomeUpcomingTransitsState _stateOf(List<TransitEvent> transits) =>
      transits.isEmpty
      ? const HomeUpcomingTransitsState.empty()
      : HomeUpcomingTransitsState.success(transits);
}
