import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/i_transit_repository.dart';

import 'upcoming_transit_fixtures.dart';

/// Controlled Upcoming Events responses for Home's loading and refresh tests.
class FakeTransitRepository implements ITransitRepository {
  FakeTransitRepository({List<TransitEvent>? upcoming})
    : upcoming = upcoming ?? UpcomingTransitFixtures.transits;

  /// What the next [loadUpcoming] returns. Set to `[]` for a quiet window.
  List<TransitEvent> upcoming;

  /// Thrown instead of returning [upcoming] when set, for the failure path.
  AppFailure? upcomingFailure;

  /// Completes before [loadUpcoming] resolves when set, so a test can assert
  /// what the orbit renders while the request is still in flight.
  Future<void>? pendingUpcoming;

  int upcomingCallCount = 0;
  final upcomingLanguages = <String>[];

  @override
  Future<List<TransitEvent>> loadUpcoming({
    required String languageCode,
  }) async {
    upcomingCallCount++;
    upcomingLanguages.add(languageCode);
    if (pendingUpcoming != null) await pendingUpcoming;
    final failure = upcomingFailure;
    if (failure != null) throw failure;
    return upcoming;
  }
}
