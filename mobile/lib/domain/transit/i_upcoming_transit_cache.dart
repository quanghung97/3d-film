import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_snapshot.dart';

/// Keeps the last upcoming transits Home showed, per signed-in user and
/// astrology mode and app language, including their freshness metadata.
///
/// Best effort throughout: an unreadable entry is a miss, and a failed write
/// leaves the orbit as it is.
abstract interface class IUpcomingTransitCache {
  /// The snapshot last stored for [ownerUserId] in [mode] and [languageCode],
  /// or null when absent. Empty transits are a stored answer: a quiet window.
  Future<UpcomingTransitSnapshot?> read({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  });

  /// Replaces what is stored for [ownerUserId] in [mode] and [languageCode]
  /// with [transits] fetched at [fetchedAt] for [contextKey].
  Future<void> write({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
    required List<TransitEvent> transits,
    required DateTime fetchedAt,
    required String contextKey,
  });

  /// Removes everything stored for [ownerUserId], in every mode and language.
  Future<void> clearOwner({required String ownerUserId});
}
