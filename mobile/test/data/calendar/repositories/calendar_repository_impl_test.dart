import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/calendar/apis/calendar_api.dart';
import 'package:lifelight/data/calendar/models/requests/muhurta_request.dart';
import 'package:lifelight/data/calendar/models/responses/muhurta_response.dart';
import 'package:lifelight/data/calendar/repositories/calendar_repository_impl.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

void main() {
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
  Object? error;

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
