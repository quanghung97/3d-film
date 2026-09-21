import 'package:freezed_annotation/freezed_annotation.dart';

part 'transit_event.freezed.dart';

/// What a transiting planet just did, as the panchanga feed classifies it.
///
/// A closed set on the wire, but one the partner engine owns rather than this
/// app, so an unrecognised value maps to [unknown] instead of failing the
/// whole feed — a new event kind must not blank out Home.
enum TransitEventType {
  /// The planet moved into a new zodiac sign.
  signChange,

  /// The planet moved into a new nakshatra.
  nakshatraChange,

  /// The planet moved into a new pada of its nakshatra.
  padaChange,

  /// The planet turned retrograde.
  retrograde,

  /// The planet resumed direct motion.
  direct,

  /// An event kind this build does not know how to describe.
  unknown,
}

/// One transiting planet's Gochara event, as Home reads it.
///
/// Mirrors the backend's `PanchangaEvent`
/// (`backend/src/modules/vedic/interfaces/vedic-rest.interface.ts`), reduced
/// to what a Home row shows. The feed carries positions and timings only —
/// no prose — so the reading line beside each row is composed from these
/// facts at the presentation layer rather than read off the wire.
@freezed
abstract class TransitEvent with _$TransitEvent {
  const factory TransitEvent({
    /// Stable identifier for this event, used to address its row.
    required String id,

    /// The transiting planet, e.g. `"Moon"`.
    required String planet,

    /// What the planet did.
    required TransitEventType type,

    /// The sign the planet occupies after the event, e.g. `"Scorpio"`.
    required String sign,

    /// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
    required String nakshatra,

    /// When the event's window opens, device-local.
    required DateTime from,

    /// When the event's window closes, device-local. The row reports the
    /// time left as the span between now and this.
    required DateTime to,
  }) = _TransitEvent;
}
