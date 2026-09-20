import 'package:meta/meta.dart';

/// A validated geographic coordinate captured at a point in time.
///
/// Coordinates are expressed in decimal degrees. A zero latitude or
/// longitude is valid; the entity intentionally does not use `0,0` as a
/// missing-value sentinel.
@immutable
final class LocationCoordinate {
  LocationCoordinate({
    required double latitude,
    required double longitude,
    required DateTime timestamp,
  }) : latitude = _validateLatitude(latitude),
       longitude = _validateLongitude(longitude),
       timestamp = timestamp.toUtc();

  /// Latitude in decimal degrees, inclusive from -90 to 90.
  final double latitude;

  /// Longitude in decimal degrees, inclusive from -180 to 180.
  final double longitude;

  /// Instant at which the platform captured the coordinate, normalized to UTC.
  final DateTime timestamp;

  /// Alias used by callers that describe the capture instant as `capturedAt`.
  DateTime get capturedAt => timestamp;

  /// Returns whether this coordinate is no older than [maxAge] at [now].
  bool isFresh({
    required DateTime now,
    Duration maxAge = const Duration(minutes: 5),
  }) {
    final age = now.toUtc().difference(timestamp);
    return !age.isNegative && age <= maxAge;
  }

  @override
  bool operator ==(Object other) =>
      other is LocationCoordinate &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.timestamp == timestamp;

  @override
  int get hashCode => Object.hash(latitude, longitude, timestamp);

  static double _validateLatitude(double value) {
    if (!value.isFinite || value < -90 || value > 90) {
      throw ArgumentError.value(
        value,
        'latitude',
        'must be finite and between -90 and 90 degrees',
      );
    }
    return value;
  }

  static double _validateLongitude(double value) {
    if (!value.isFinite || value < -180 || value > 180) {
      throw ArgumentError.value(
        value,
        'longitude',
        'must be finite and between -180 and 180 degrees',
      );
    }
    return value;
  }
}
