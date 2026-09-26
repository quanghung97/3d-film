import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_feed.dart';

/// Reads the panchanga transit feed Home's overview renders.
///
/// Modelled on `backend/src/modules/home/controllers/home.controller.ts`.
abstract interface class ITransitRepository {
  /// How many rows Home shows *per kind*. The feed covers a 14-day window, far
  /// more than the overview has room for, so the newest few of each are taken.
  static const homeOverviewLimit = 3;

  /// Loads the latest transit feed (`GET /transit-news/latest`).
  ///
  /// Events and aspects come back in one payload and are returned together:
  /// splitting this into two reads would fetch the same fortnight twice.
  ///
  /// An empty feed is a valid answer, not a failure: it legitimately has
  /// nothing to report, and Home offers a retry without treating it as an error.
  Future<TransitFeed> loadLatest(AstrologyMode mode);
}
