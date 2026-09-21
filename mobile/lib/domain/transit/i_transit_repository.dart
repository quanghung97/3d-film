import 'package:lifelight/domain/transit/entities/transit_event.dart';

/// Reads the panchanga transit feed Home's overview renders.
///
/// Modelled on `backend/src/modules/home/controllers/home.controller.ts`.
abstract interface class ITransitRepository {
  /// How many rows Home shows. The feed covers a 14-day window, far more
  /// than the overview has room for, so the newest few are taken.
  static const homeOverviewLimit = 3;

  /// Loads the latest transit events (`GET /transit-news/latest`).
  ///
  /// An empty list is a valid answer, not a failure: the feed legitimately
  /// has nothing to report, and Home hides the section rather than erroring.
  Future<List<TransitEvent>> loadLatestEvents();
}
