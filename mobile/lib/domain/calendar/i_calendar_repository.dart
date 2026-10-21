import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';

/// Reads the Personalized Calendar's good and bad hours.
///
/// Modelled on `POST /vedic/muhurta`
/// (`backend/src/modules/vedic/controllers/vedic.controller.ts`); the server
/// resolves the reader's chart from the session.
abstract interface class ICalendarRepository {
  /// The [day]'s windows for [purpose], in [mode]'s vocabulary, worked out
  /// for where the reader is now ([latitude], [longitude]) and told in the
  /// IANA [timezone] they live in. Uses the app language unless an explicit
  /// request [languageCode] is supplied.
  ///
  /// An empty list is a valid answer: the engine has no windows for the day.
  Future<List<CalendarTimeWindow>> loadMuhurta({
    required DateTime day,
    required MuhurtaPurpose purpose,
    required AstrologyMode mode,
    required double latitude,
    required double longitude,
    required String timezone,
    String? languageCode,
  });

  /// The day summaries of [month]'s calendar month (any day within it), in
  /// [mode]'s vocabulary and the reader's app [languageCode], worked out for
  /// the effective IANA [timezone] when known.
  ///
  /// Needs no device location. Preserves the engine's ordered representative
  /// phases and every original personal interval for each returned day.
  Future<List<CalendarDaySummary>> loadMonth({
    required DateTime month,
    required AstrologyMode mode,
    required String languageCode,
    String? timezone,
  });
}
