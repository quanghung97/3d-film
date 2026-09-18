import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';

/// Builds a deterministic coordinate for message-creation assertions.
LocationCoordinate testCoordinate({
  double latitude = 10,
  double longitude = 20,
}) => LocationCoordinate(
  latitude: latitude,
  longitude: longitude,
  timestamp: DateTime.utc(2026, 9, 16),
);

/// Returns a language manager pinned to [languageCode].
AppLanguageManager testLanguageManager([String languageCode = 'vi']) =>
    AppLanguageManager()..updateLanguage(languageCode);

/// Resolves immediately with [coordinate], or throws [error] when set.
final class FakeLocationManager implements ILocationManager {
  /// Creates a lookup that answers with [coordinate].
  FakeLocationManager([this.coordinate]);

  /// Coordinate returned to the caller, `null` when no fix exists.
  final LocationCoordinate? coordinate;

  /// Failure raised instead of answering, mimicking a GPS/permission error.
  Object? error;

  /// Owners the bloc scoped its lookup to.
  final ownerUserIds = <String?>[];

  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async {
    ownerUserIds.add(ownerUserId);
    if (error case final failure?) throw failure;
    return coordinate;
  }

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

/// Answers only after [delay], so callers must apply their own timeout.
final class DelayedLocationManager implements ILocationManager {
  /// Creates a lookup that stalls for [delay].
  DelayedLocationManager(this.delay);

  /// How long the lookup withholds its answer.
  final Duration delay;

  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async {
    await Future<void>.delayed(delay);
    return testCoordinate();
  }

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}
