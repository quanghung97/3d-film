import 'package:json_annotation/json_annotation.dart';

/// The upcoming card's timing relative to the partner's query anchor.
enum UpcomingTransitTiming {
  /// An entry, exact or exit milestone falls in the lookback window.
  @JsonValue('just_happened')
  justHappened,

  /// A long-running transit state is already underway.
  @JsonValue('ongoing')
  ongoing,

  /// The transit lies ahead; also the fallback for older responses.
  @JsonValue('future')
  future,

  /// A timing this build does not recognise; never preferred as ongoing.
  @JsonValue('unknown')
  unknown,
}
