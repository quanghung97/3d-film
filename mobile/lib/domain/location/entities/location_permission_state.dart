/// Permission states needed by location consumers without exposing the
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

extension LocationPermissionStateX on LocationPermissionState {
  /// Whether this state authorizes foreground location reads.
  bool get isGranted =>
      this == LocationPermissionState.whileInUse ||
      this == LocationPermissionState.always;

  /// Whether the OS will no longer surface its native permission prompt, so
  /// the only remaining path is the app's system settings page.
  bool get requiresSettingsRedirect =>
      this == LocationPermissionState.deniedForever;
}
