import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';

/// Provides the current device coordinate for a user-authored message.
///
/// Implementations own permission, lifecycle, platform, and persistence
/// concerns. Consumers only receive the validated domain coordinate.
abstract interface class ILocationManager {
  /// Returns a recent coordinate or obtains one bounded fresh reading.
  Future<LocationCoordinate?> getLocationForMessage({String? ownerUserId});

  /// Reads current foreground permission without prompting or starting tracking.
  Future<LocationPermissionState> checkLocationPermission();

  /// Resolves foreground permission, prompting when the OS still allows it.
  ///
  /// Returns the resulting state so callers can tell an ordinary refusal from
  /// [LocationPermissionState.deniedForever], where the OS suppresses its
  /// prompt and only the app's settings page can restore access.
  Future<LocationPermissionState> ensureLocationPermission();

  /// Opens the app's system settings page.
  Future<void> openLocationSettings();

  /// Emits accepted foreground position updates.
  Stream<LocationCoordinate> get positionUpdates;

  /// Releases the lifecycle observer, stream subscription, and output stream.
  Future<void> dispose();
}
