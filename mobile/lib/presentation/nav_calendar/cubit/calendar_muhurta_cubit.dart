import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/calendar/i_calendar_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';

/// Why a purpose's windows could not be shown.
enum CalendarMuhurtaFailure {
  /// Neither the device nor the reader's birthplace gave a position, or the
  /// reader has no known timezone.
  noLocation,

  /// The read itself failed.
  loadFailed,
}

@immutable
class CalendarMuhurtaState {
  const CalendarMuhurtaState({
    required this.purpose,
    this.day,
    this.languageCode,
    this.windows = const {},
    this.failures = const {},
  });

  /// The selected chip.
  final MuhurtaPurpose purpose;

  /// The shown day at local midnight; null before the first [show].
  final DateTime? day;

  /// The app language of every cached purpose; null before the first [show].
  final String? languageCode;

  /// Every purpose already read for [day], so switching chips back shows
  /// them at once instead of reading again.
  final Map<MuhurtaPurpose, List<CalendarTimeWindow>> windows;

  /// Purposes whose read for [day] failed, and why.
  final Map<MuhurtaPurpose, CalendarMuhurtaFailure> failures;

  /// The selected purpose's windows, or null while they load or after a failure.
  List<CalendarTimeWindow>? get selectedWindows => windows[purpose];

  /// Why the selected purpose failed, or null.
  CalendarMuhurtaFailure? get selectedFailure => failures[purpose];

  CalendarMuhurtaState copyWith({
    MuhurtaPurpose? purpose,
    DateTime? day,
    Map<MuhurtaPurpose, List<CalendarTimeWindow>>? windows,
    Map<MuhurtaPurpose, CalendarMuhurtaFailure>? failures,
  }) => CalendarMuhurtaState(
    purpose: purpose ?? this.purpose,
    day: day ?? this.day,
    languageCode: languageCode,
    windows: windows ?? this.windows,
    failures: failures ?? this.failures,
  );

  @override
  bool operator ==(Object other) =>
      other is CalendarMuhurtaState &&
      other.purpose == purpose &&
      other.day == day &&
      other.languageCode == languageCode &&
      mapEquals(other.windows, windows) &&
      mapEquals(other.failures, failures);

  @override
  int get hashCode =>
      Object.hash(purpose, day, languageCode, windows, failures);
}

/// Owns the Personalized Calendar's good and bad hours: the selected purpose
/// chip, and every purpose read for the shown day.
///
/// Reads are lazy and kept per purpose for the day, so flipping between chips
/// never reads twice; a new day, astrology mode, language or refresh starts over.
///
/// `@injectable` (factory), resolved at the Home route composition boundary
/// (`HomeDependencies.createCalendarMuhurta`) and provided by the shell, so
/// the cache outlives tab switches.
@injectable
class CalendarMuhurtaCubit extends Cubit<CalendarMuhurtaState> {
  CalendarMuhurtaCubit(this._repository, this._location)
    : super(const CalendarMuhurtaState(purpose: MuhurtaPurpose.fallback));

  final ICalendarRepository _repository;
  final ILocationManager _location;

  UserEntity? _user;

  /// Bumped whenever the cache is dropped, so an answer for the old day,
  /// mode or language can neither show nor be stored.
  int _generation = 0;
  final _inFlight = <MuhurtaPurpose, Future<void>>{};
  ({double latitude, double longitude})? _place;

  /// Shows [day] for [user] in [languageCode]; keeps what is cached unless
  /// the day, astrology mode or language changed.
  void show({
    required DateTime day,
    required UserEntity user,
    required String languageCode,
  }) {
    final picked = DateTime(day.year, day.month, day.day);
    final previousMode = _user?.astrologyMode;
    _user = user;
    if (picked != state.day ||
        previousMode != user.astrologyMode ||
        languageCode != state.languageCode) {
      _generation++;
      _inFlight.clear();
      _place = null;
      emit(
        CalendarMuhurtaState(
          purpose: state.purpose,
          day: picked,
          languageCode: languageCode,
        ),
      );
    }
    _ensureLoaded(state.purpose);
  }

  void purposeSelected(MuhurtaPurpose purpose) {
    if (purpose == state.purpose) return;
    emit(state.copyWith(purpose: purpose));
    _ensureLoaded(purpose);
  }

  /// Reads the selected purpose again after a failure.
  void retry() {
    final purpose = state.purpose;
    if (!state.failures.containsKey(purpose)) return;
    emit(state.copyWith(failures: Map.of(state.failures)..remove(purpose)));
    _ensureLoaded(purpose);
  }

  /// Drops the day's cached hours and reads the selected purpose again.
  Future<void> refresh() {
    if (isClosed || state.day == null || _user == null) return Future.value();
    if (_inFlight[state.purpose] case final pending?) return pending;
    _generation++;
    _inFlight.clear();
    _place = null;
    emit(
      CalendarMuhurtaState(
        purpose: state.purpose,
        day: state.day,
        languageCode: state.languageCode,
      ),
    );
    return _ensureLoaded(state.purpose);
  }

  Future<void> _ensureLoaded(MuhurtaPurpose purpose) {
    final day = state.day;
    final user = _user;
    final languageCode = state.languageCode;
    if (day == null || user == null || languageCode == null) {
      return Future.value();
    }
    if (_inFlight[purpose] case final pending?) return pending;
    if (state.windows.containsKey(purpose) ||
        state.failures.containsKey(purpose)) {
      return Future.value();
    }
    return _inFlight[purpose] = _load(
      purpose,
      day,
      user,
      languageCode,
      _generation,
    );
  }

  Future<void> _load(
    MuhurtaPurpose purpose,
    DateTime day,
    UserEntity user,
    String languageCode,
    int generation,
  ) async {
    CalendarMuhurtaFailure? failure;
    List<CalendarTimeWindow>? windows;
    final place = await _placeFor(user);
    final timezone = _timezoneFor(user);
    if (place == null || timezone == null) {
      failure = CalendarMuhurtaFailure.noLocation;
    } else {
      try {
        windows = await _repository.loadMuhurta(
          day: day,
          purpose: purpose,
          mode: user.astrologyMode,
          latitude: place.latitude,
          longitude: place.longitude,
          timezone: timezone,
          languageCode: languageCode,
        );
      } on AppFailure catch (e) {
        if (!e.isCancelled) appTalker.error(e.toString());
        failure = CalendarMuhurtaFailure.loadFailed;
      }
    }
    if (isClosed || generation != _generation) return;
    _inFlight.remove(purpose);
    // Lucky before bad luck, then by time of day.
    final orderedWindows = windows == null
        ? null
        : ([...windows]..sort((a, b) {
            final byLuck = a.polarity.index.compareTo(b.polarity.index);
            return byLuck != 0 ? byLuck : a.start.compareTo(b.start);
          }));
    emit(
      orderedWindows != null
          ? state.copyWith(windows: {...state.windows, purpose: orderedWindows})
          : state.copyWith(failures: {...state.failures, purpose: failure!}),
    );
  }

  /// The zone the reader lives in now, synced from the device into the
  /// account, else their birthplace's.
  String? _timezoneFor(UserEntity user) {
    for (final zone in [user.timezone, user.birthTimezone]) {
      if (zone != null && zone.trim().isNotEmpty) return zone;
    }
    return null;
  }

  /// Where the reader is now, else their birthplace; read once per day.
  Future<({double latitude, double longitude})?> _placeFor(
    UserEntity user,
  ) async {
    if (_place case final place?) return place;
    try {
      final current = await _location.getLocationForMessage(
        ownerUserId: user.id,
      );
      if (current != null) {
        return _place = (
          latitude: current.latitude,
          longitude: current.longitude,
        );
      }
    } on Object catch (e) {
      appTalker.warning('Calendar location lookup failed: ${e.runtimeType}');
    }
    final latitude = user.birthLatitude;
    final longitude = user.birthLongitude;
    if (latitude == null || longitude == null) return null;
    return _place = (latitude: latitude, longitude: longitude);
  }
}
