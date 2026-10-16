import 'package:lifelight/domain/transit/entities/transit_event.dart';

/// One upcoming-transit response together with the context that produced it.
final class UpcomingTransitSnapshot {
  const UpcomingTransitSnapshot({
    required this.transits,
    required this.fetchedAt,
    required this.contextKey,
  });

  final List<TransitEvent> transits;
  final DateTime fetchedAt;
  final String contextKey;
}
