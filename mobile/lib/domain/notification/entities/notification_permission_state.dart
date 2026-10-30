/// Platform-neutral notification permission states used by the app UI.
enum NotificationPermissionState {
  authorized,
  provisional,
  notDetermined,
  denied,
  deniedPermanently,
  unableToDetermine,
}

extension NotificationPermissionStateX on NotificationPermissionState {
  /// Whether notifications can currently be delivered to the user.
  bool get isGranted =>
      this == NotificationPermissionState.authorized ||
      this == NotificationPermissionState.provisional;

  /// Whether the native permission prompt is no longer expected to appear.
  bool get requiresSettingsRedirect =>
      this == NotificationPermissionState.deniedPermanently;
}
