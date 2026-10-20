import 'package:injectable/injectable.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/data/calendar/apis/calendar_api.dart';
import 'package:lifelight/data/calendar/models/requests/muhurta_request.dart';
import 'package:lifelight/data/calendar/models/requests/personalized_calendar_request.dart';
import 'package:lifelight/data/calendar/models/responses/muhurta_response.dart';
import 'package:lifelight/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/calendar/i_calendar_repository.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

@LazySingleton(as: ICalendarRepository)
class CalendarRepositoryImpl implements ICalendarRepository {
  CalendarRepositoryImpl(this._api, this._language);

  final CalendarApi _api;
  final AppLanguageManager _language;

  @override
  Future<List<CalendarTimeWindow>> loadMuhurta({
    required DateTime day,
    required MuhurtaPurpose purpose,
    required AstrologyMode mode,
    required double latitude,
    required double longitude,
    required String timezone,
    String? languageCode,
  }) => guardFailure(() async {
    final response = await _api.getMuhurta(
      MuhurtaRequest(
        date: day.toYYYYMMDD(),
        purpose: purpose,
        mode: mode,
        language: languageCode ?? _language.languageCode,
        currentLatitude: latitude,
        currentLongitude: longitude,
        currentTimezone: timezone,
      ),
    );
    return response.requireData().toEntities(day);
  });

  @override
  Future<List<CalendarDaySummary>> loadMonth({
    required DateTime month,
    required AstrologyMode mode,
    required String languageCode,
    String? timezone,
  }) => guardFailure(() async {
    final first = DateTime(month.year, month.month);
    final last = DateTime(month.year, month.month + 1, 0);
    final response = await _api.getPersonalizedCalendar(
      PersonalizedCalendarRequest(
        from: first.toYYYYMMDD(),
        to: last.toYYYYMMDD(),
        mode: mode,
        language: languageCode,
        currentTimezone: timezone,
      ),
    );
    return response.requireData().toEntities();
  });
}
