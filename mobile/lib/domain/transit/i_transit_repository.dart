import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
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

  /// Loads the user's upcoming transits for the Home orbit
  /// (`GET /home/upcoming-transits`): today to three months out, at most 20,
  /// soonest first, each drawn as its first planet.
  ///
  /// The server answers in the user's stored astrology mode, so a mode change
  /// needs a fresh read. An empty list is a valid answer — no partner chart
  /// yet, or a quiet window — not a failure. [languageCode] selects the app's
  /// reading language explicitly for this request.
  Future<List<TransitEvent>> loadUpcoming({required String languageCode});
}
