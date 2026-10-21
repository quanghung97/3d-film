import 'dart:async';

import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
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
  FakeLocationManager([
    this.coordinate,
    this.permission = LocationPermissionState.whileInUse,
  ]);

  /// Coordinate returned to the caller, `null` when no fix exists.
  final LocationCoordinate? coordinate;

  /// State returned by [ensureLocationPermission].
  LocationPermissionState permission;

  /// Existing OS permission, separate from the result of requesting it.
  LocationPermissionState checkedPermission = LocationPermissionState.denied;

  /// Failure raised instead of answering, mimicking a GPS/permission error.
  Object? error;

  /// Failure raised by [ensureLocationPermission], kept separate so a lookup
  /// failure and a permission-channel failure can be asserted independently.
  Object? permissionError;

  /// Owners the bloc scoped its lookup to.
  final ownerUserIds = <String?>[];

  /// Holds the native permission result until a test answers it.
  Completer<LocationPermissionState>? pendingPermission;

  /// How many times the route asked for permission.
  int ensurePermissionCalls = 0;

  /// How many times the route sent the user to system settings.
  int openSettingsCalls = 0;

  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async {
    ownerUserIds.add(ownerUserId);
    if (error case final failure?) throw failure;
    return coordinate;
  }

  @override
  Future<LocationPermissionState> checkLocationPermission() async =>
      checkedPermission;

  @override
  Future<LocationPermissionState> ensureLocationPermission() async {
    ensurePermissionCalls++;
    if (permissionError case final failure?) throw failure;
    return pendingPermission?.future ?? permission;
  }

  @override
  Future<void> openLocationSettings() async => openSettingsCalls++;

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
  Future<LocationPermissionState> checkLocationPermission() async =>
      LocationPermissionState.whileInUse;

  @override
  Future<LocationPermissionState> ensureLocationPermission() async =>
      LocationPermissionState.whileInUse;

  @override
  Future<void> openLocationSettings() async {}

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}
