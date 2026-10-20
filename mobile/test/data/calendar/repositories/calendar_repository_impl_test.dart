import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/calendar/apis/calendar_api.dart';
import 'package:lifelight/data/calendar/models/requests/muhurta_request.dart';
import 'package:lifelight/data/calendar/models/requests/personalized_calendar_request.dart';
import 'package:lifelight/data/calendar/models/responses/muhurta_response.dart';
import 'package:lifelight/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:lifelight/data/calendar/repositories/calendar_repository_impl.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

void main() {
  test(
    'loadMonth sends the inclusive month range and explicit language',
    () async {
      final api = _FakeCalendarApi();
      final repository = CalendarRepositoryImpl(
        api,
        AppLanguageManager()..updateLanguage('en'),
      );

      final days = await repository.loadMonth(
        month: DateTime(2028, 2, 17, 9),
        mode: AstrologyMode.western,
        languageCode: 'vi',
        timezone: 'Asia/Tokyo',
      );

      expect(api.monthRequest?.toJson(), {
        'from': '2028-02-01',
        'to': '2028-02-29',
        'mode': 'western',
        'language': 'vi',
        'currentTimezone': 'Asia/Tokyo',
      });
      expect(days, [
        CalendarDaySummary(
          date: DateTime(2028, 2),
          tag: AstrologyTag.supportive,
        ),
        CalendarDaySummary(date: DateTime(2028, 2, 2)),
      ]);
    },
  );

  test('loadMonth omits an unknown timezone and covers 31 days', () async {
    final api = _FakeCalendarApi();
    await CalendarRepositoryImpl(api, AppLanguageManager()).loadMonth(
      month: DateTime(2026, 12),
      mode: AstrologyMode.vedic,
      languageCode: 'en',
    );

    expect(api.monthRequest?.toJson(), {
      'from': '2026-12-01',
      'to': '2026-12-31',
      'mode': 'vedic',
      'language': 'en',
    });
  });

  test('loadMonth turns a failed read into an app failure', () async {
    final api = _FakeCalendarApi()
      ..error = ApiException.customError(errorMessage: 'engine down');

    await expectLater(
      CalendarRepositoryImpl(api, AppLanguageManager()).loadMonth(
        month: DateTime(2026, 10),
        mode: AstrologyMode.vedic,
        languageCode: 'en',
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test(
    'asks for the day, purpose, mode, language, current place and timezone',
    () async {
      final api = _FakeCalendarApi();
      final repository = CalendarRepositoryImpl(
        api,
        AppLanguageManager()..updateLanguage('en'),
      );

      final windows = await repository.loadMuhurta(
        day: DateTime(2026, 10, 3, 18),
        purpose: MuhurtaPurpose.business,
        mode: AstrologyMode.vedic,
        latitude: 20.95,
        longitude: 105.76,
        timezone: 'Asia/Ho_Chi_Minh',
      );

      expect(api.request?.toJson(), {
        'date': '2026-10-03',
        'purpose': 'Business',
        'mode': 'vedic',
        'language': 'en',
        'currentLatitude': 20.95,
        'currentLongitude': 105.76,
        'currentTimezone': 'Asia/Ho_Chi_Minh',
      });
      expect(windows.single.start, DateTime(2026, 10, 3, 7, 47));
    },
  );

  test(
    'loadMuhurta uses the explicit language instead of the manager',
    () async {
      final api = _FakeCalendarApi();
      final language = AppLanguageManager()..updateLanguage('en');
      final repository = CalendarRepositoryImpl(api, language);

      await repository.loadMuhurta(
        day: DateTime(2026, 10, 3),
        purpose: MuhurtaPurpose.business,
        mode: AstrologyMode.western,
        latitude: 21,
        longitude: 105.8,
        timezone: 'Asia/Ho_Chi_Minh',
        languageCode: 'vi',
      );

      expect(api.request?.language, 'vi');
      expect(language.languageCode, 'en');
    },
  );

  test('turns a failed read into an app failure', () async {
    final api = _FakeCalendarApi()
      ..error = ApiException.customError(errorMessage: 'engine down');

    await expectLater(
      CalendarRepositoryImpl(api, AppLanguageManager()).loadMuhurta(
        day: DateTime(2026, 10, 3),
        purpose: MuhurtaPurpose.contract,
        mode: AstrologyMode.western,
        latitude: 0,
        longitude: 0,
        timezone: 'UTC',
      ),
      throwsA(isA<AppFailure>()),
    );
  });
}

final class _FakeCalendarApi implements CalendarApi {
  MuhurtaRequest? request;
  PersonalizedCalendarRequest? monthRequest;
  Object? error;

  @override
  Future<ApiResponse<PersonalizedCalendarResponse>> getPersonalizedCalendar(
    PersonalizedCalendarRequest request,
  ) async {
    monthRequest = request;
    if (error case final failure?) throw failure;
    return ApiResponse(
      success: true,
      message: 'OK',
      data: PersonalizedCalendarResponse.fromJson({
        'days': [
          {
            'date': '2028-02-01',
            'personal': {'tag': 'supportive'},
          },
          {'date': '2028-02-02'},
        ],
      }),
    );
  }

  @override
  Future<ApiResponse<MuhurtaResponse>> getMuhurta(
    MuhurtaRequest request,
  ) async {
    this.request = request;
    if (error case final failure?) throw failure;
    return ApiResponse(
      success: true,
      message: 'OK',
      data: MuhurtaResponse.fromJson({
        'available': true,
        'windows': [
          {'startTime': '07:47', 'endTime': '08:32', 'quality': 'Suitable'},
        ],
      }),
    );
  }
}
