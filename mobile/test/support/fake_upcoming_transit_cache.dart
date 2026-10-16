import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_snapshot.dart';
import 'package:lifelight/domain/transit/i_upcoming_transit_cache.dart';

/// In-memory stand-in for the upcoming-transit cache, recording what Home
/// stores and clears.
final class FakeUpcomingTransitCache implements IUpcomingTransitCache {
  FakeUpcomingTransitCache([
    Map<(String, AstrologyMode, String), List<TransitEvent>>? entries,
  ]) : entries = entries ?? {};

  /// What is stored, by owner, mode and app language.
  final Map<(String, AstrologyMode, String), List<TransitEvent>> entries;
  final fetchedAt = <(String, AstrologyMode, String), DateTime>{};
  final contextKeys = <(String, AstrologyMode, String), String>{};

  int writeCount = 0;
  final clearedOwners = <String>[];

  @override
  Future<UpcomingTransitSnapshot?> read({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  }) async {
    final key = (ownerUserId, mode, languageCode);
    final transits = entries[key];
    if (transits == null) return null;
    return UpcomingTransitSnapshot(
      transits: transits,
      fetchedAt:
          fetchedAt[key] ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      contextKey: contextKeys[key] ?? '',
    );
  }

  @override
  Future<void> write({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
    required List<TransitEvent> transits,
    required DateTime fetchedAt,
    required String contextKey,
  }) async {
    writeCount++;
    final key = (ownerUserId, mode, languageCode);
    entries[key] = transits;
    this.fetchedAt[key] = fetchedAt;
    contextKeys[key] = contextKey;
  }

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    clearedOwners.add(ownerUserId);
    entries.removeWhere((key, _) => key.$1 == ownerUserId);
    fetchedAt.removeWhere((key, _) => key.$1 == ownerUserId);
    contextKeys.removeWhere((key, _) => key.$1 == ownerUserId);
  }
}
