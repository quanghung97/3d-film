import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

/// Scripted stand-in for the transit feed, so Home's loading, empty, and
/// populated states are all reachable without a backend.
///
/// Test-only support double (`test/support/`), not part of the app's DI
/// graph: [TransitRepositoryImpl] is the sole production binding.
class FakeTransitRepository implements ITransitRepository {
  FakeTransitRepository({List<TransitEvent>? events})
    : events = events ?? defaultEvents;

  /// What the next [loadLatestEvents] returns. Set to `[]` for the empty feed.
  List<TransitEvent> events;

  /// Thrown instead of returning [events] when set, for the failure path.
  ApiException? failure;

  /// Completes before the load resolves when set, so a test can assert what
  /// Home renders while the request is still in flight.
  Future<void>? pendingLoad;

  int loadCallCount = 0;

  static final defaultEvents = <TransitEvent>[
    TransitEvent(
      id: 'evt-moon',
      planet: 'Moon',
      type: TransitEventType.nakshatraChange,
      sign: 'Taurus',
      nakshatra: 'Rohini',
      from: DateTime(2026, 9, 21, 9),
      to: DateTime(2026, 9, 21, 23),
    ),
    TransitEvent(
      id: 'evt-sun',
      planet: 'Sun',
      type: TransitEventType.signChange,
      sign: 'Virgo',
      nakshatra: 'Hasta',
      from: DateTime(2026, 9, 21, 6),
      to: DateTime(2026, 9, 22, 6),
    ),
  ];

  @override
  Future<List<TransitEvent>> loadLatestEvents() async {
    loadCallCount++;
    if (pendingLoad != null) await pendingLoad;
    final failure = this.failure;
    if (failure != null) throw failure;
    return events;
  }
}
