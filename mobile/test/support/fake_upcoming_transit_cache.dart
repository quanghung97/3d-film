import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_upcoming_transit_cache.dart';

/// In-memory stand-in for the upcoming-transit cache, recording what Home
/// stores and clears.
final class FakeUpcomingTransitCache implements IUpcomingTransitCache {
  FakeUpcomingTransitCache([
    Map<(String, AstrologyMode), List<TransitEvent>>? entries,
  ]) : entries = entries ?? {};

  /// What is stored, by owner and mode.
  final Map<(String, AstrologyMode), List<TransitEvent>> entries;

  int writeCount = 0;
  final clearedOwners = <String>[];

  @override
  Future<List<TransitEvent>?> read({
    required String ownerUserId,
    required AstrologyMode mode,
  }) async => entries[(ownerUserId, mode)];

  @override
  Future<void> write({
    required String ownerUserId,
    required AstrologyMode mode,
    required List<TransitEvent> transits,
  }) async {
    writeCount++;
    entries[(ownerUserId, mode)] = transits;
  }

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    clearedOwners.add(ownerUserId);
    entries.removeWhere((key, _) => key.$1 == ownerUserId);
  }
}
