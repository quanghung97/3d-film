import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';

part 'conversation_transit.freezed.dart';

/// The Home transit a conversation was started from, as the user saw it.
///
/// A snapshot rather than a reference: the transit feed has no lookup by id
/// and is not stored, so the conversation keeps what it needs to show the
/// transit's card and to give The Priest its context.
@freezed
abstract class ConversationTransit with _$ConversationTransit {
  const factory ConversationTransit({
    /// The transit feed's event id the user asked from.
    required String eventId,

    /// The headline the user saw: the feed's title, or the localized
    /// "planet in position" fallback.
    required String title,

    /// The transiting body.
    required AstrologyPlanet planet,

    /// When the transit happens.
    required DateTime occursAt,

    /// The reading the user saw, as Markdown, when the feed supplied one.
    String? description,

    /// The transit card's technical note (planet names, the numbered house,
    /// the period lord), when it had one; context for The Priest.
    String? astroNote,

    /// When the transit comes into range, when known.
    DateTime? entryAt,

    /// When the transit leaves range, when known.
    DateTime? exitAt,
  }) = _ConversationTransit;
}
