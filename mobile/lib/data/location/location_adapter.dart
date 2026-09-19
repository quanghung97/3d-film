import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';

export 'package:lifelight/domain/location/entities/location_permission_state.dart';

/// Accuracy modes understood by the platform adapter.
enum LocationAccuracyMode {
  /// Balanced/medium accuracy appropriate for message context.
  medium,
}

/// Platform-neutral settings for one current-position read or stream.
final class LocationRequestSettings {
  const LocationRequestSettings({
    this.accuracy = LocationAccuracyMode.medium,
    this.distanceFilterMeters = 100,
    this.timeLimit,
  });

  /// Requested accuracy; [LocationAccuracyMode.medium] maps to balanced power
  /// accuracy on supported platforms.
  final LocationAccuracyMode accuracy;

  /// Minimum movement in meters before a stream update is delivered.
  final int distanceFilterMeters;

  /// Upper bound for a one-shot current-position request, when supplied.
  final Duration? timeLimit;
}

/// Small seam around geolocator/platform APIs for deterministic tests.
abstract interface class LocationPlatformAdapter {
  /// Reads the permission state without showing a system prompt.
  Future<LocationPermissionState> checkPermission();

  /// Requests foreground location permission just in time for a send.
  Future<LocationPermissionState> requestPermission();

  /// Obtains one current position using [settings].
  Future<LocationCoordinate?> getCurrentPosition({
    required LocationRequestSettings settings,
  });

  /// Returns the operating system's cached position, when available.
  Future<LocationCoordinate?> getLastKnownPosition();

  /// Starts a platform position stream with [settings].
  Stream<LocationCoordinate> getPositionStream({
    required LocationRequestSettings settings,
  });

  /// Opens the app's system settings page so the user can restore a
  /// permanently denied permission.
  Future<void> openAppSettings();
}
