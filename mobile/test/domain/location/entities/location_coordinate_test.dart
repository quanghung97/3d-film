import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';

void main() {
  final capturedAt = DateTime.utc(2026, 9, 16, 1, 2, 3);

  test('accepts zero coordinates and normalizes timestamp to UTC', () {
    final coordinate = LocationCoordinate(
      latitude: 0,
      longitude: 0,
      timestamp: capturedAt.toLocal(),
    );

    expect(coordinate.latitude, 0);
    expect(coordinate.longitude, 0);
    expect(coordinate.timestamp, capturedAt);
    expect(coordinate.capturedAt, capturedAt);
  });

  test('identifies coordinates within and beyond the freshness window', () {
    final coordinate = LocationCoordinate(
      latitude: 10,
      longitude: 20,
      timestamp: capturedAt,
    );

    expect(
      coordinate.isFresh(now: capturedAt.add(const Duration(minutes: 5))),
      isTrue,
    );
    expect(
      coordinate.isFresh(
        now: capturedAt.add(const Duration(minutes: 5, seconds: 1)),
      ),
      isFalse,
    );
  });

  test('rejects invalid geographic values', () {
    expect(
      () => LocationCoordinate(
        latitude: 91,
        longitude: 20,
        timestamp: capturedAt,
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect(
      () => LocationCoordinate(
        latitude: 10,
        longitude: double.nan,
        timestamp: capturedAt,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });
}
