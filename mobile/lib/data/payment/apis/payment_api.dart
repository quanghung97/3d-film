import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/payment/models/requests/store_claim_request.dart';
import 'package:lifelight/data/payment/models/responses/payment_state_snapshot_model.dart';
import 'package:retrofit/retrofit.dart';

part 'payment_api.g.dart';

/// Retrofit client for server-authoritative Store payment operations.
@RestApi()
@injectable
abstract class PaymentApi {
  @factoryMethod
  factory PaymentApi(@Named(DioScope.main) Dio dio) = _PaymentApi;

  /// Verifies one terminal Store proof for a normal purchase or plan change.
  @POST('/payments/verify')
  Future<ApiResponse<PaymentClaimResponseModel>> verify(
    @Body() StoreClaimRequest request,
  );

  /// Verifies one terminal Store proof emitted by a restore flow.
  @POST('/payments/restore')
  Future<ApiResponse<PaymentClaimResponseModel>> restore(
    @Body() StoreClaimRequest request,
  );

  /// Reads the enveloped, server-authoritative entitlement and display snapshot.
  @GET('/payments/entitlement')
  Future<ApiResponse<PaymentStateSnapshotModel>> getEntitlement();
}
