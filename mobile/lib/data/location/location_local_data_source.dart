import 'dart:convert';

import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';

/// Encrypted device-local persistence for the latest accepted coordinate.
final class LocationLocalDataSource {
  LocationLocalDataSource(this._secureStore);

  /// Secure-store key used for the device-local coordinate payload.
  static const cacheKey = 'app.location_coordinate_cache';

  /// Version of the persisted payload shape.
  static const schemaVersion = 1;

  /// Marker preventing a different cache payload shape from being accepted.
  static const deviceScope = 'device-local';

  final SecureStore _secureStore;

  /// Reads a valid coordinate for [ownerUserId], or returns `null` on a miss.
  ///
  /// The owner and device scope are checked before accepting a payload so a
  /// value left by another signed-in owner cannot become a message fallback.
  /// Corrupt payloads are invalidated, while secure-store failures are treated
  /// as cache misses.
  Future<LocationCoordinate?> read({String? ownerUserId}) async {
    String? encodedPayload;
    try {
      encodedPayload = await _secureStore.read(cacheKey);
    } catch (_) {
      return null;
    }
    if (encodedPayload == null) {
      return null;
    }

    try {
      final decodedPayload = jsonDecode(encodedPayload);
      if (decodedPayload is! Map) throw const FormatException();
      final payload = decodedPayload;
      final rawOwnerUserId = payload['ownerUserId'];
      final rawLatitude = payload['latitude'];
      final rawLongitude = payload['longitude'];
      final rawTimestamp = payload['timestamp'];
      if (payload['version'] != schemaVersion ||
          payload['deviceScope'] != deviceScope ||
          !payload.containsKey('ownerUserId') ||
          (rawOwnerUserId != null && rawOwnerUserId is! String) ||
          rawOwnerUserId != ownerUserId ||
          rawLatitude is! num ||
          rawLongitude is! num ||
          rawTimestamp is! String) {
        await _invalidate();
        return null;
      }

      final timestamp = DateTime.tryParse(rawTimestamp);
      if (timestamp == null) throw const FormatException();
      final latitude = rawLatitude.toDouble();
      final longitude = rawLongitude.toDouble();
      if (!latitude.isFinite ||
          !longitude.isFinite ||
          latitude < -90 ||
          latitude > 90 ||
          longitude < -180 ||
          longitude > 180) {
        throw const FormatException();
      }
      final coordinate = LocationCoordinate(
        latitude: latitude,
        longitude: longitude,
        timestamp: timestamp,
      );
      return coordinate;
    } on FormatException {
      await _invalidate();
      return null;
    }
  }

  /// Persists [coordinate] for [ownerUserId] without rewriting unchanged data.
  ///
  /// Secure-store failures are deliberately swallowed because this cache is a
  /// fallback optimization and must not block a message send.
  Future<void> write(
    LocationCoordinate coordinate, {
    String? ownerUserId,
  }) async {
    final previous = await read(ownerUserId: ownerUserId);
    if (previous == coordinate) return;

    final payload = <String, dynamic>{
      'version': schemaVersion,
      'deviceScope': deviceScope,
      'ownerUserId': ownerUserId,
      'latitude': coordinate.latitude,
      'longitude': coordinate.longitude,
      'timestamp': coordinate.timestamp.toIso8601String(),
    };
    try {
      await _secureStore.write(cacheKey, jsonEncode(payload));
    } catch (_) {
      // Location persistence is best effort; memory remains authoritative.
    }
  }

  /// Removes the persisted coordinate, ignoring secure-store failures.
  Future<void> clear() async {
    try {
      await _secureStore.delete(cacheKey);
    } catch (_) {
      // A failed clear still behaves as a cache miss for this process.
    }
  }

  Future<void> _invalidate() async {
    try {
      await _secureStore.delete(cacheKey);
    } catch (_) {
      // A failed invalidation still represents a cache miss to the caller.
    }
  }
}
