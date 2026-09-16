import 'package:lifelight/domain/location/entities/location_coordinate.dart';

/// Permission states needed by the location manager without exposing the
/// geolocator enum above the data layer.
enum LocationPermissionState {
  /// The user has not granted foreground location access.
  denied,

  /// The user has denied location access permanently in system settings.
  deniedForever,

  /// The user granted location access while the app is in use.
  whileInUse,

  /// The platform reports background-capable access; tracking still remains
  /// foreground-only in this app.
  always,

  /// The platform could not determine the current permission state.
  unableToDetermine,
}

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
}

extension LocationPermissionStateX on LocationPermissionState {
  /// Whether this state authorizes foreground location reads.
  bool get isGranted =>
      this == LocationPermissionState.whileInUse ||
      this == LocationPermissionState.always;
}
