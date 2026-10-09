import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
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
  /// IANA [timezone] they live in.
  ///
  /// An empty list is a valid answer: the engine has no windows for the day.
  Future<List<CalendarTimeWindow>> loadMuhurta({
    required DateTime day,
    required MuhurtaPurpose purpose,
    required AstrologyMode mode,
    required double latitude,
    required double longitude,
    required String timezone,
  });
}
