import 'package:lifelight/domain/location/entities/location_coordinate.dart';

/// Provides the current device coordinate for a user-authored message.
///
/// Implementations own permission, lifecycle, platform, and persistence
/// concerns. Consumers only receive the validated domain coordinate.
abstract interface class ILocationManager {
  /// Returns a recent coordinate or obtains one bounded fresh reading.
  Future<LocationCoordinate?> getLocationForMessage({String? ownerUserId});

  /// Emits accepted foreground position updates.
  Stream<LocationCoordinate> get positionUpdates;

  /// Releases the lifecycle observer, stream subscription, and output stream.
  Future<void> dispose();
}
