import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/data/location/location_adapter.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';

/// Production adapter translating geolocator values into domain coordinates.
@LazySingleton(as: LocationPlatformAdapter)
final class GeolocatorLocationAdapter implements LocationPlatformAdapter {
  @override
  Future<LocationPermissionState> checkPermission() async =>
      _mapPermission(await Geolocator.checkPermission());

  @override
  Future<LocationPermissionState> requestPermission() async =>
      _mapPermission(await Geolocator.requestPermission());

  @override
  Future<LocationCoordinate?> getCurrentPosition({
    required LocationRequestSettings settings,
  }) async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: _toGeolocatorSettings(settings),
    );
    return _toCoordinate(position);
  }

  @override
  Future<LocationCoordinate?> getLastKnownPosition() async {
    final position = await Geolocator.getLastKnownPosition();
    return position == null ? null : _toCoordinate(position);
  }

  @override
  Stream<LocationCoordinate> getPositionStream({
    required LocationRequestSettings settings,
  }) => Geolocator.getPositionStream(
    locationSettings: _toGeolocatorSettings(settings),
  ).map(_toCoordinate).where((coordinate) => coordinate != null).cast();

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  LocationSettings _toGeolocatorSettings(LocationRequestSettings settings) =>
      LocationSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: settings.distanceFilterMeters,
        timeLimit: settings.timeLimit,
      );

  LocationPermissionState _mapPermission(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.denied => LocationPermissionState.denied,
        LocationPermission.deniedForever =>
          LocationPermissionState.deniedForever,
        LocationPermission.whileInUse => LocationPermissionState.whileInUse,
        LocationPermission.always => LocationPermissionState.always,
        LocationPermission.unableToDetermine =>
          LocationPermissionState.unableToDetermine,
      };

  LocationCoordinate? _toCoordinate(Position position) {
    if (!position.latitude.isFinite ||
        !position.longitude.isFinite ||
        position.latitude < -90 ||
        position.latitude > 90 ||
        position.longitude < -180 ||
        position.longitude > 180) {
      return null;
    }
    return LocationCoordinate(
      latitude: position.latitude,
      longitude: position.longitude,
      timestamp: position.timestamp,
    );
  }
}
