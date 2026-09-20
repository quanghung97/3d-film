/// The screening outcome that decides what the first rectification turn
/// sends the backend (SRS 0.1: "Biết chính xác · Chỉ biết khoảng giờ · Không
/// biết"). Purely a mobile-side UI concept — it is resolved into either
/// `knownTime` or `estimatedWindow` before calling
/// [IRectificationRepository.startSession], so it has no backend wire form.
enum BirthTimeKnowledgeCase {
  /// The user already has a birth time on file but the resulting chart feels
  /// wrong; the app pads it and lets the engine narrow further (backend Case
  /// A, `KNOWN_TIME_PADDING_HOURS`).
  knownTime,

  /// The user only recalls an approximate window and confirms it via a
  /// [BirthPeriod] chip (backend Case B).
  estimatedWindow,

  /// The user does not know their birth time at all; they still resolve an
  /// [estimatedWindow]-shaped range via a [BirthPeriod] chip (SRS 0.1's third
  /// option, best-guess).
  unknown,
}
