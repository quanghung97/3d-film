import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/transit_why.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/domain/transit/entities/transit_narrative_window.dart';

part 'transit_event.freezed.dart';

/// What a transiting planet just did, as the panchanga feed classifies it.
///
/// A closed set on the wire, but one the partner engine owns rather than this
/// app, so an unrecognised value maps to [unknown] instead of failing the
/// whole feed — a new event kind must not blank out Home.
enum TransitEventType {
  /// The planet moved into a new zodiac sign.
  @JsonValue('Sign_Change')
  signChange,

  /// The planet moved into a new nakshatra.
  @JsonValue('Nakshatra_Change')
  nakshatraChange,

  /// The planet moved into a new lunar mansion in the Western projection.
  @JsonValue('Lunar_Mansion_Change')
  lunarMansionChange,

  /// The planet moved into a new pada of its nakshatra.
  @JsonValue('Pada_Change')
  padaChange,

  /// The planet moved into a new quarter in the Western projection.
  @JsonValue('Quarter_Change')
  quarterChange,

  /// The planet turned retrograde.
  @JsonValue('Retrograde')
  retrograde,

  /// The planet resumed direct motion.
  @JsonValue('Direct')
  direct,

  /// An event kind this build does not know how to describe.
  unknown,
}

/// One transiting planet's Gochara event, as Home reads it.
///
/// Mirrors the backend's `PanchangaEvent`
/// (`backend/src/modules/vedic/interfaces/vedic-rest.interface.ts`), reduced
/// to what Home shows. The feed carries positions and an occurrence time for
/// the row, plus an optional Markdown description for the detail sheet.
@freezed
abstract class TransitEvent with _$TransitEvent {
  const factory TransitEvent({
    /// Stable identifier for this event, used to address its row.
    required String id,

    /// The transiting planet. Typed so the row renders a localized name
    /// rather than the engine's English wire spelling.
    required AstrologyPlanet planet,

    /// What the planet did.
    required TransitEventType type,

    /// The sign the planet occupies after the event.
    required ZodiacSign sign,

    /// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
    required String nakshatra,

    /// When the event occurs, converted from the wire's UTC timestamp to the
    /// device-local time used for display.
    required DateTime occursAt,

    /// The reading's optional period; its start drives display/context dates.
    TransitNarrativeWindow? narrativeWindow,

    /// Upcoming-card timing relative to the partner's query anchor; older
    /// cards and the panchanga feed default to future.
    @Default(UpcomingTransitTiming.future) UpcomingTransitTiming timing,

    /// Previous/new position values from the partner, not timestamps.
    String? fromPosition,
    String? toPosition,

    /// Vedic nakshatra or Western lunar-mansion ruler, if supplied.
    AstrologyPlanet? ruler,

    /// Vedic pada or Western mansion quarter after the event, if supplied.
    int? division,

    /// Editorial headline for the event, when the feed supplies one. The
    /// partner sends none yet, so Home falls back to naming the planet and
    /// its new position.
    String? title,

    /// Optional Markdown description supplied by the transit feed.
    String? description,

    /// Technical prose for the detail (planet names, the numbered house, the
    /// period lord), when an upcoming-transit card supplies one. Given to The
    /// Priest as context when the user asks about the transit.
    String? astroNote,

    /// Shared heading for the card's ordered editorial topics, when supplied.
    String? masterTitle,

    /// Routed transit house, from 1 through 12, when supplied.
    int? house,

    /// Editorial angles for the detail; empty for older or unreworked cards.
    @Default(<TransitEventTopic>[]) List<TransitEventTopic> topics,

    /// Structured chart connections for the detail; absent on older cards.
    TransitWhy? why,

    /// Suggested questions in partner order; empty when none. The orbit's
    /// quick ask uses the first; the detail lets the user choose.
    @Default(<String>[]) List<String> chatQuestions,

    /// When the transit comes into range, in device-local time; null when
    /// the card has no entry milestone.
    DateTime? entryAt,

    /// When the transit is exact, in device-local time; null when the card
    /// has no exact milestone.
    DateTime? exactAt,

    /// When the transit leaves range, in device-local time; null when the
    /// card has no exit milestone.
    DateTime? exitAt,
  }) = _TransitEvent;
}
