import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';

/// Keeps the last upcoming transits Home showed, per signed-in user and
/// astrology mode and app language, so the orbit can open on them while a
/// fresh read runs.
///
/// Best effort throughout: an unreadable entry is a miss, and a failed write
/// leaves the orbit as it is.
abstract interface class IUpcomingTransitCache {
  /// The transits last stored for [ownerUserId] in [mode] and [languageCode],
  /// or null when there are none. An empty list is a stored answer: a quiet window.
  Future<List<TransitEvent>?> read({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  });

  /// Replaces what is stored for [ownerUserId] in [mode] and [languageCode]
  /// with [transits].
  Future<void> write({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
    required List<TransitEvent> transits,
  });

  /// Removes everything stored for [ownerUserId], in every mode and language.
  Future<void> clearOwner({required String ownerUserId});
}
