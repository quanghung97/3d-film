import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/ask/models/requests/create_ask_turn_request.dart';
import 'package:lifelight/data/ask/models/responses/ask_turn_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:retrofit/retrofit.dart';

part 'ask_api.g.dart';

@RestApi()
@injectable
abstract class AskApi {
  @factoryMethod
  factory AskApi(@Named(DioScope.main) Dio dio) = _AskApi;

  @GET('/ask/turns')
  Future<ApiResponse<List<AskTurnResponse>>> getTurns({
    @Query('page') required int page,
    @Query('limit') required int limit,
  });

  @POST('/ask/turns/{id}/open')
  Future<ApiResponse<AskTurnResponse>> openTurn(@Path('id') String turnId);

  @POST('/ask/turns')
  Future<ApiResponse<AskTurnResponse>> submitTurn(
    @Body() CreateAskTurnRequest request,
  );
}
