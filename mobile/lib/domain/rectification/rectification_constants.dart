/// Rectification (Flow E) constants mirrored from the backend
/// (`backend/src/modules/rectification/constants/rectification.constants.ts`).
///
/// Kept in `domain/` (not baked into a single data-layer implementation) so a
/// presentation-layer gate (e.g. the Q&A composer's `n/14` counter) and every
/// [IRectificationRepository] implementation read the same numbers.
abstract final class RectificationConstants {
  /// The Q&A conversation never forwards more than this many follow-up turns
  /// to the engine (`MAX_QUESTIONS`).
  static const int maxQuestions = 14;

  /// SRS `V-01`: the submit path is disabled below this many answered turns.
  /// Not a backend-enforced bound — a mobile-only gate (`G-03`).
  static const int minAnswersToSubmit = 3;

  /// Case A padding applied around a known-but-unverified birth time
  /// (`KNOWN_TIME_PADDING_HOURS`).
  static const int knownTimePaddingHours = 2;

  /// The longest birth-time window the user may declare on the screening
  /// screen, in hours.
  static const int maxEstimatedWindowHours = 4;

  /// Free-swap window length after apply, in the user's device timezone
  /// (`FREE_SWAP_WINDOW_DAYS`).
  static const int freeSwapWindowDays = 2;
}
