import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/ads/models/apple_attribution_request.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'apple_attribution_api.g.dart';

@RestApi()
@injectable
abstract class AppleAttributionApi {
  @factoryMethod
  factory AppleAttributionApi(@Named(DioScope.main) Dio dio) =
      _AppleAttributionApi;

  @POST('/ads/apple-attribution')
  Future<void> record(
    @Body() AppleAttributionRequest request, {
    @Extras() required Map<String, dynamic> extras,
  });
}
