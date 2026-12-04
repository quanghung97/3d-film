import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/film/models/film_upcoming_response.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'film_upcoming_api.g.dart';

@RestApi()
@injectable
abstract class FilmUpcomingApi {
  @factoryMethod
  factory FilmUpcomingApi(@Named(DioScope.main) Dio dio) = _FilmUpcomingApi;

  @GET('/home/upcoming-transits')
  Future<ApiResponse<FilmUpcomingResponse>> read(
    @Query('atUtcMs') int atUtcMs,
    @Query('language') String language,
    @CancelRequest() CancelToken cancelToken,
  );
}
