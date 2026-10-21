import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/location/location_adapter.dart';
import 'package:lifelight/data/location/location_local_data_source.dart';
import 'package:lifelight/data/location/location_manager.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.utc(2026, 9, 16, 1, 2, 3);

  for (final permission in LocationPermissionState.values) {
    test(
      'checks $permission without requesting permission or a position',
      () async {
        final adapter = _FakeLocationAdapter(permission: permission);
        final manager = LocationManager.forTesting(
          adapter,
          _MemorySecureStore(),
          () => now,
        );
        addTearDown(manager.dispose);

        expect(await manager.checkLocationPermission(), permission);
        expect(adapter.requestPermissionCalls, 0);
        expect(adapter.currentPositionCalls, 0);
        expect(adapter.lastKnownPositionCalls, 0);
      },
    );
  }

  test('uses a fresh current position and persists it', () async {
    final current = _coordinate(now, latitude: 10, longitude: 20);
    final adapter = _FakeLocationAdapter(currentPosition: current);
    final store = _MemorySecureStore();
    final manager = LocationManager.forTesting(adapter, store, () => now);
    addTearDown(manager.dispose);

    final result = await manager.getLocationForMessage(ownerUserId: 'user-1');

    expect(result, current);
    expect(adapter.currentPositionCalls, 1);
    expect(adapter.lastKnownPositionCalls, 0);
    expect(adapter.currentSettings?.accuracy, LocationAccuracyMode.medium);
    expect(adapter.currentSettings?.distanceFilterMeters, 100);
    final payload =
        jsonDecode(store.values['app.location_coordinate_cache']!)
            as Map<String, dynamic>;
    expect(payload['ownerUserId'], 'user-1');
  });

  test(
    'ignores a stale persisted coordinate after a current-position failure',
    () async {
      final cached = _coordinate(
        now.subtract(const Duration(hours: 1)),
        latitude: 30,
        longitude: 40,
      );
      final store = _MemorySecureStore({
        'app.location_coordinate_cache': jsonEncode({
          'version': 1,
          'deviceScope': LocationLocalDataSource.deviceScope,
          'ownerUserId': 'user-1',
          'latitude': cached.latitude,
          'longitude': cached.longitude,
          'timestamp': cached.timestamp.toIso8601String(),
        }),
      });
      final adapter = _FakeLocationAdapter(throwCurrentPosition: true);
      final manager = LocationManager.forTesting(adapter, store, () => now);
      addTearDown(manager.dispose);

      final result = await manager.getLocationForMessage(ownerUserId: 'user-1');

      expect(result, isNull);
      expect(adapter.currentPositionCalls, 1);
      expect(adapter.lastKnownPositionCalls, 1);
    },
  );

  test(
    'ignores stale persisted data when foreground permission is denied forever',
    () async {
      final cached = _coordinate(
        now.subtract(const Duration(hours: 1)),
        latitude: 30,
        longitude: 40,
      );
      final store = _MemorySecureStore({
        'app.location_coordinate_cache': jsonEncode({
          'version': 1,
          'deviceScope': LocationLocalDataSource.deviceScope,
          'ownerUserId': 'user-1',
          'latitude': cached.latitude,
          'longitude': cached.longitude,
          'timestamp': cached.timestamp.toIso8601String(),
        }),
      });
      final adapter = _FakeLocationAdapter(
        permission: LocationPermissionState.deniedForever,
      );
      final manager = LocationManager.forTesting(adapter, store, () => now);
      addTearDown(manager.dispose);

      expect(
        await manager.getLocationForMessage(ownerUserId: 'user-1'),
        isNull,
      );
      expect(adapter.currentPositionCalls, 0);
    },
  );

  test(
    'starts foreground tracking when it uses a fresh cached coordinate',
    () async {
      final cached = _coordinate(now, latitude: 10, longitude: 20);
      final store = _MemorySecureStore({
        'app.location_coordinate_cache': jsonEncode({
          'version': 1,
          'deviceScope': LocationLocalDataSource.deviceScope,
          'ownerUserId': 'user-1',
          'latitude': cached.latitude,
          'longitude': cached.longitude,
          'timestamp': cached.timestamp.toIso8601String(),
        }),
      });
      final adapter = _FakeLocationAdapter();
      final manager = LocationManager.forTesting(adapter, store, () => now);
      addTearDown(manager.dispose);

      manager.didChangeAppLifecycleState(AppLifecycleState.resumed);
      final result = await manager.getLocationForMessage(ownerUserId: 'user-1');
      await _settle();

      expect(result, cached);
      expect(adapter.currentPositionCalls, 0);
      expect(adapter.positionStreamSubscriptions, 1);
    },
  );

  test(
    'returns null when current, last-known, and persisted positions miss',
    () async {
      final adapter = _FakeLocationAdapter(throwCurrentPosition: true);
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);

      expect(
        await manager.getLocationForMessage(ownerUserId: 'user-1'),
        isNull,
      );
      expect(adapter.currentPositionCalls, 1);
      expect(adapter.lastKnownPositionCalls, 1);
    },
  );

  test('ignores stale OS last-known and persisted positions', () async {
    final cached = _coordinate(
      now.subtract(const Duration(hours: 1)),
      latitude: 30,
      longitude: 40,
    );
    final lastKnown = _coordinate(
      now.subtract(const Duration(days: 2)),
      latitude: 50,
      longitude: 60,
    );
    final store = _MemorySecureStore({
      'app.location_coordinate_cache': jsonEncode({
        'version': 1,
        'deviceScope': LocationLocalDataSource.deviceScope,
        'ownerUserId': 'user-1',
        'latitude': cached.latitude,
        'longitude': cached.longitude,
        'timestamp': cached.timestamp.toIso8601String(),
      }),
    });
    final adapter = _FakeLocationAdapter(
      throwCurrentPosition: true,
      lastKnownPosition: lastKnown,
    );
    final manager = LocationManager.forTesting(adapter, store, () => now);
    addTearDown(manager.dispose);

    expect(await manager.getLocationForMessage(ownerUserId: 'user-1'), isNull);
  });

  test(
    'accepts a coordinate at the exact five-minute freshness boundary',
    () async {
      final boundary = _coordinate(
        now.subtract(const Duration(minutes: 5)),
        latitude: 50,
        longitude: 60,
      );
      final adapter = _FakeLocationAdapter(
        throwCurrentPosition: true,
        lastKnownPosition: boundary,
      );
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);

      expect(
        await manager.getLocationForMessage(ownerUserId: 'user-1'),
        boundary,
      );
    },
  );

  test('invalidates corrupt or foreign-owner persisted JSON safely', () async {
    final store = _MemorySecureStore({
      'app.location_coordinate_cache': '{not-json',
    });
    final dataSource = LocationLocalDataSource(store);

    expect(await dataSource.read(ownerUserId: 'user-1'), isNull);
    expect(store.values, isEmpty);
    expect(store.deleted, contains('app.location_coordinate_cache'));

    store.values['app.location_coordinate_cache'] = jsonEncode({
      'version': 1,
      'deviceScope': LocationLocalDataSource.deviceScope,
      'ownerUserId': 'user-2',
      'latitude': 10,
      'longitude': 20,
      'timestamp': now.toIso8601String(),
    });
    expect(await dataSource.read(ownerUserId: 'user-1'), isNull);
    expect(store.values, isEmpty);
  });

  test('does not rewrite an unchanged accepted position', () async {
    final store = _MemorySecureStore();
    final dataSource = LocationLocalDataSource(store);
    final coordinate = _coordinate(now, latitude: 10, longitude: 20);

    await dataSource.write(coordinate, ownerUserId: 'user-1');
    await dataSource.write(coordinate, ownerUserId: 'user-1');

    expect(store.writeCount, 1);
  });

  test(
    'pauses and resumes foreground tracking only after permission',
    () async {
      final adapter = _FakeLocationAdapter(
        currentPosition: _coordinate(now, latitude: 10, longitude: 20),
      );
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);

      manager.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await manager.getLocationForMessage(ownerUserId: 'user-1');
      await _settle();
      expect(adapter.positionStreamSubscriptions, 1);
      expect(adapter.positionSettings?.accuracy, LocationAccuracyMode.medium);
      expect(adapter.positionSettings?.distanceFilterMeters, 100);

      manager.didChangeAppLifecycleState(AppLifecycleState.paused);
      await _settle();
      expect(adapter.cancelledPositionStreams, 1);

      manager.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _settle();
      expect(adapter.positionStreamSubscriptions, 2);
    },
  );

  group('ensureLocationPermission', () {
    test('rechecks permission after the user revokes it in Settings', () async {
      final adapter = _FakeLocationAdapter();
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);
      expect((await manager.ensureLocationPermission()).isGranted, isTrue);
      adapter.permission = LocationPermissionState.deniedForever;
      expect(
        await manager.ensureLocationPermission(),
        LocationPermissionState.deniedForever,
      );
    });
    test('reports deniedForever without prompting again', () async {
      final adapter = _FakeLocationAdapter(
        permission: LocationPermissionState.deniedForever,
      );
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);

      final result = await manager.ensureLocationPermission();

      expect(result, LocationPermissionState.deniedForever);
      expect(result.requiresSettingsRedirect, isTrue);
      // The OS suppresses its prompt in this state, so requesting is pointless.
      expect(adapter.requestPermissionCalls, 0);
    });

    test('prompts when denied and reports the granted outcome', () async {
      final adapter = _FakeLocationAdapter(
        permission: LocationPermissionState.denied,
        permissionAfterRequest: LocationPermissionState.whileInUse,
      );
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);

      final result = await manager.ensureLocationPermission();

      expect(result, LocationPermissionState.whileInUse);
      expect(result.isGranted, isTrue);
      expect(adapter.requestPermissionCalls, 1);
    });

    test('does not read a position while asking for permission', () async {
      final adapter = _FakeLocationAdapter(
        currentPosition: _coordinate(now, latitude: 10, longitude: 20),
      );
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);

      await manager.ensureLocationPermission();

      // Permission is a standalone concern; reads stay with the send path.
      expect(adapter.currentPositionCalls, 0);
      expect(adapter.lastKnownPositionCalls, 0);
    });

    test('reports unableToDetermine when the platform throws', () async {
      final adapter = _ThrowingPermissionAdapter();
      final manager = LocationManager.forTesting(
        adapter,
        _MemorySecureStore(),
        () => now,
      );
      addTearDown(manager.dispose);

      final result = await manager.ensureLocationPermission();

      expect(result, LocationPermissionState.unableToDetermine);
      expect(result.requiresSettingsRedirect, isFalse);
    });
  });

  test('openLocationSettings delegates to the platform adapter', () async {
    final adapter = _FakeLocationAdapter();
    final manager = LocationManager.forTesting(
      adapter,
      _MemorySecureStore(),
      () => now,
    );
    addTearDown(manager.dispose);

    await manager.openLocationSettings();

    expect(adapter.openAppSettingsCalls, 1);
  });
}

Future<void> _settle() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

LocationCoordinate _coordinate(
  DateTime timestamp, {
  required double latitude,
  required double longitude,
}) => LocationCoordinate(
  latitude: latitude,
  longitude: longitude,
  timestamp: timestamp,
);

class _FakeLocationAdapter implements LocationPlatformAdapter {
  _FakeLocationAdapter({
    this.permission = LocationPermissionState.whileInUse,
    LocationPermissionState? permissionAfterRequest,
    this.currentPosition,
    this.lastKnownPosition,
    this.throwCurrentPosition = false,
  }) : permissionAfterRequest = permissionAfterRequest ?? permission;

  /// State reported by [checkPermission], before any prompt is shown.
  LocationPermissionState permission;

  /// State reported by [requestPermission], letting a test model the
  /// "denied, then granted at the prompt" transition the single field cannot.
  LocationPermissionState permissionAfterRequest;
  final LocationCoordinate? currentPosition;
  final LocationCoordinate? lastKnownPosition;
  final bool throwCurrentPosition;
  late final _positionController =
      StreamController<LocationCoordinate>.broadcast(
        onCancel: () => cancelledPositionStreams++,
      );
  int currentPositionCalls = 0;
  int lastKnownPositionCalls = 0;
  int positionStreamSubscriptions = 0;
  int cancelledPositionStreams = 0;
  int checkPermissionCalls = 0;
  int requestPermissionCalls = 0;
  int openAppSettingsCalls = 0;
  LocationRequestSettings? currentSettings;
  LocationRequestSettings? positionSettings;

  @override
  Future<LocationPermissionState> checkPermission() async {
    checkPermissionCalls++;
    return permission;
  }

  @override
  Future<LocationPermissionState> requestPermission() async {
    requestPermissionCalls++;
    return permissionAfterRequest;
  }

  @override
  Future<void> openAppSettings() async => openAppSettingsCalls++;

  @override
  Future<LocationCoordinate?> getCurrentPosition({
    required LocationRequestSettings settings,
  }) async {
    currentPositionCalls++;
    currentSettings = settings;
    if (throwCurrentPosition) throw StateError('current unavailable');
    return currentPosition;
  }

  @override
  Future<LocationCoordinate?> getLastKnownPosition() async {
    lastKnownPositionCalls++;
    return lastKnownPosition;
  }

  @override
  Stream<LocationCoordinate> getPositionStream({
    required LocationRequestSettings settings,
  }) {
    positionStreamSubscriptions++;
    positionSettings = settings;
    return _positionController.stream.transform(
      StreamTransformer<LocationCoordinate, LocationCoordinate>.fromHandlers(
        handleError:
            (
              Object error,
              StackTrace stackTrace,
              EventSink<LocationCoordinate> sink,
            ) {
              sink.addError(error, stackTrace);
            },
      ),
    );
  }

  Future<void> close() async => _positionController.close();
}

/// Models a platform channel that fails outright when asked for permission.
final class _ThrowingPermissionAdapter extends _FakeLocationAdapter {
  @override
  Future<LocationPermissionState> checkPermission() async =>
      throw StateError('permission channel unavailable');
}

final class _MemorySecureStore implements SecureStore {
  _MemorySecureStore([Map<String, String>? initialValues])
    : values = {...?initialValues};

  final Map<String, String> values;
  final List<String> deleted = [];
  int writeCount = 0;

  @override
  Future<void> delete(String key) async {
    deleted.add(key);
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    writeCount++;
    values[key] = value;
  }
}
