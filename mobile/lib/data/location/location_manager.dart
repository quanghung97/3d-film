import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/location/location_adapter.dart';
import 'package:lifelight/data/location/location_local_data_source.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';

/// App-scoped foreground location manager.
@LazySingleton(as: ILocationManager)
final class LocationManager
    with WidgetsBindingObserver
    implements ILocationManager {
  static const _defaultCurrentPositionTimeout = Duration(seconds: 10);

  @factoryMethod
  LocationManager(this._adapter, SecureStore secureStore)
    : _cache = LocationLocalDataSource(secureStore),
      _clock = DateTime.now,
      _currentPositionTimeout = _defaultCurrentPositionTimeout,
      _isForeground =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed {
    WidgetsBinding.instance.addObserver(this);
  }

  /// Constructor seam for deterministic clock and timeout tests.
  LocationManager.forTesting(
    this._adapter,
    SecureStore secureStore,
    this._clock, [
    this._currentPositionTimeout = _defaultCurrentPositionTimeout,
  ]) : _cache = LocationLocalDataSource(secureStore),
       _isForeground =
           WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed {
    WidgetsBinding.instance.addObserver(this);
  }

  /// Encrypted cache and platform seam used by this manager.
  final LocationPlatformAdapter _adapter;
  final LocationLocalDataSource _cache;
  final DateTime Function() _clock;
  final Duration _currentPositionTimeout;
  final StreamController<LocationCoordinate> _updates =
      StreamController<LocationCoordinate>.broadcast();
  StreamSubscription<LocationCoordinate>? _positionSubscription;
  Future<void>? _pauseFuture;
  Future<void>? _startFuture;
  LocationCoordinate? _latestCoordinate;
  LocationPermissionState? _permission;
  String? _ownerUserId;
  bool _hasOwner = false;
  bool _isForeground;
  bool _isDisposed = false;

  @override
  Stream<LocationCoordinate> get positionUpdates => _updates.stream;

  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async {
    if (_isDisposed) return null;
    await _switchOwnerIfNeeded(ownerUserId);

    final persisted = await _cache.read(ownerUserId: ownerUserId);
    final cached = _newerCoordinate(
      _freshestCoordinate(_latestCoordinate),
      _freshestCoordinate(persisted),
    );
    _latestCoordinate = cached;
    final permissionGranted = (await _ensurePermission()).isGranted;
    if (permissionGranted) await _ensureTracking();
    if (cached?.isFresh(now: _clock()) ?? false) return cached;

    if (permissionGranted) {
      try {
        final current = await _adapter
            .getCurrentPosition(
              settings: LocationRequestSettings(
                timeLimit: _currentPositionTimeout,
              ),
            )
            .timeout(_currentPositionTimeout);
        if (current != null && _isFresh(current)) {
          await _acceptCoordinate(current, ownerUserId: ownerUserId);
          return current;
        }
      } catch (_) {
        // Last-known and persisted values are deliberate fallback sources.
      }
    }

    try {
      final lastKnown = await _adapter.getLastKnownPosition().timeout(
        _currentPositionTimeout,
      );
      if (lastKnown != null && _isFresh(lastKnown)) {
        await _acceptCoordinate(lastKnown, ownerUserId: ownerUserId);
        return lastKnown;
      }
    } catch (_) {
      // The persisted coordinate remains the final fallback.
    }

    return null;
  }

  @override
  Future<LocationPermissionState> checkLocationPermission() async {
    if (_isDisposed) return LocationPermissionState.unableToDetermine;
    try {
      return await _adapter.checkPermission();
    } catch (_) {
      return LocationPermissionState.unableToDetermine;
    }
  }

  @override
  Future<LocationPermissionState> ensureLocationPermission() async {
    if (_isDisposed) return LocationPermissionState.unableToDetermine;
    final permission = await _ensurePermission();
    // Granting on entry is the earliest point tracking can legally start.
    if (permission.isGranted) await _ensureTracking();
    return permission;
  }

  @override
  Future<void> openLocationSettings() async {
    try {
      await _adapter.openAppSettings();
    } catch (_) {
      // Opening settings is a convenience; a platform refusal must not throw
      // into the caller's UI.
    }
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _isForeground = false;
    WidgetsBinding.instance.removeObserver(this);
    await _cancelPositionStream();
    await _updates.close();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) {
      unawaited(_ensureTracking());
    } else {
      _pauseFuture = _cancelPositionStream();
    }
  }

  Future<LocationPermissionState> _ensurePermission() async {
    LocationPermissionState permission;
    try {
      permission = await _adapter.checkPermission();
    } catch (_) {
      return LocationPermissionState.unableToDetermine;
    }
    _permission = permission;
    if (permission.isGranted) return permission;
    // deniedForever is terminal: the OS no longer surfaces its prompt, so
    // requesting again would return the same answer without any UI.
    if (permission != LocationPermissionState.denied &&
        permission != LocationPermissionState.unableToDetermine) {
      return permission;
    }

    try {
      permission = await _adapter.requestPermission();
    } catch (_) {
      return LocationPermissionState.unableToDetermine;
    }
    _permission = permission;
    return permission;
  }

  Future<void> _ensureTracking() async {
    final pendingStart = _startFuture;
    if (pendingStart != null) {
      await pendingStart;
      return;
    }

    final start = _startTracking();
    _startFuture = start;
    try {
      await start;
    } finally {
      if (identical(_startFuture, start)) _startFuture = null;
    }
  }

  Future<void> _startTracking() async {
    final pendingPause = _pauseFuture;
    if (pendingPause != null) {
      try {
        await pendingPause;
      } catch (_) {
        // A failed cancellation must not prevent a later foreground retry.
      }
    }
    if (_isDisposed ||
        !_isForeground ||
        _permission?.isGranted != true ||
        _positionSubscription != null) {
      return;
    }

    final ownerUserId = _ownerUserId;
    try {
      final subscription = _adapter
          .getPositionStream(settings: const LocationRequestSettings())
          .listen((coordinate) {
            unawaited(_acceptCoordinate(coordinate, ownerUserId: ownerUserId));
          }, onError: (Object _, StackTrace _) {});
      if (_isDisposed || !_isForeground || _permission?.isGranted != true) {
        await subscription.cancel();
        return;
      }
      _positionSubscription = subscription;
    } catch (_) {
      // A stream is an optimization; one-shot reads remain available.
    }
  }

  Future<void> _cancelPositionStream() async {
    final subscription = _positionSubscription;
    _positionSubscription = null;
    if (subscription == null) return;
    try {
      await subscription.cancel();
    } catch (_) {
      // Lifecycle cleanup is best effort.
    }
  }

  Future<void> _switchOwnerIfNeeded(String? ownerUserId) async {
    if (_hasOwner && _ownerUserId == ownerUserId) return;
    _ownerUserId = ownerUserId;
    _hasOwner = true;
    _latestCoordinate = null;
    _pauseFuture = _cancelPositionStream();
    try {
      await _pauseFuture;
    } catch (_) {
      // A new owner still starts with an empty in-memory cache.
    }
  }

  Future<void> _acceptCoordinate(
    LocationCoordinate coordinate, {
    required String? ownerUserId,
  }) async {
    if (_isDisposed || _ownerUserId != ownerUserId || !_isFresh(coordinate)) {
      return;
    }
    _latestCoordinate = coordinate;
    if (!_updates.isClosed) _updates.add(coordinate);
    try {
      await _cache.write(coordinate, ownerUserId: ownerUserId);
    } catch (_) {
      // Secure persistence is an optimization; memory remains authoritative.
    }
  }

  LocationCoordinate? _newerCoordinate(
    LocationCoordinate? first,
    LocationCoordinate? second,
  ) {
    if (first == null) return second;
    if (second == null) return first;
    return second.timestamp.isAfter(first.timestamp) ? second : first;
  }

  LocationCoordinate? _freshestCoordinate(LocationCoordinate? coordinate) =>
      coordinate != null && _isFresh(coordinate) ? coordinate : null;

  bool _isFresh(LocationCoordinate coordinate) =>
      coordinate.isFresh(now: _clock());
}
