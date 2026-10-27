import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/calendar/models/requests/muhurta_request.dart';
import 'package:astara/data/calendar/models/requests/personalized_calendar_request.dart';
import 'package:astara/data/calendar/models/responses/muhurta_response.dart';
import 'package:astara/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:retrofit/retrofit.dart';

part 'calendar_api.g.dart';

/// Retrofit client for the Personalized Calendar's reads
/// (`backend/src/modules/vedic/controllers/vedic.controller.ts`).
@RestApi()
@injectable
abstract class CalendarApi {
  @factoryMethod
  factory CalendarApi(@Named(DioScope.main) Dio dio) = _CalendarApi;

  /// One day's good and bad windows for a purpose.
  @POST('/vedic/muhurta')
  Future<ApiResponse<MuhurtaResponse>> getMuhurta(
    @Body() MuhurtaRequest request,
  );

  /// One month of day summaries for the reader's chart.
  @POST('/vedic/personalized-calendar')
  Future<ApiResponse<PersonalizedCalendarResponse>> getPersonalizedCalendar(
    @Body() PersonalizedCalendarRequest request,
  );
}
