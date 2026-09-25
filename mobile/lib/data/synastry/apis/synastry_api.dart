import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_profile_request.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_turn_request.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_profile_response.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_turn_response.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_wallet_response.dart';
import 'package:retrofit/retrofit.dart';

part 'synastry_api.g.dart';

@RestApi()
@injectable
abstract class SynastryApi {
  @factoryMethod
  factory SynastryApi(@Named(DioScope.main) Dio dio) = _SynastryApi;

  @GET('/synastry/profiles')
  Future<ApiResponse<List<SynastryProfileResponse>>> getProfiles();

  @POST('/synastry/profiles')
  Future<ApiResponse<SynastryProfileResponse>> createProfile(
    @Body() CreateSynastryProfileRequest request,
  );

  @GET('/synastry/wallet')
  Future<ApiResponse<SynastryWalletResponse>> getWallet();

  @GET('/synastry')
  Future<ApiResponse<List<SynastryTurnResponse>>> getTurns({
    @Query('page') required int page,
    @Query('limit') required int limit,
  });

  @POST('/synastry')
  Future<ApiResponse<SynastryTurnResponse>> submitTurn(
    @Body() CreateSynastryTurnRequest request,
  );

  @GET('/synastry/{id}')
  Future<ApiResponse<SynastryTurnResponse>> getTurn(@Path('id') String turnId);

  @POST('/synastry/{id}/open')
  Future<ApiResponse<SynastryTurnResponse>> openTurn(@Path('id') String turnId);
}
