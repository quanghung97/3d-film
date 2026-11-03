import 'package:astara/domain/transit/entities/transit_event.dart';

/// Reads the personalized upcoming transits rendered by Home's orbit.
abstract interface class ITransitRepository {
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
