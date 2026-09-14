import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/payment/apis/payment_api.dart';
import 'package:lifelight/data/payment/models/requests/store_claim_request.dart';
import 'package:lifelight/data/payment/models/responses/payment_state_snapshot_model.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';

/// Maps the payment HTTP boundary into server-authoritative domain snapshots.
@LazySingleton(as: IPaymentRepository)
class PaymentRepositoryImpl implements IPaymentRepository {
  PaymentRepositoryImpl(this._api);

  final PaymentApi _api;

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) async {
    try {
      final response = await _api.verify(
        StoreClaimRequest(
          provider: provider,
          productRef: productRef,
          receiptData: receiptData,
        ),
      );
      return paymentStateSnapshotToEntity(response.requireData().snapshot);
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) async {
    try {
      final response = await _api.restore(
        StoreClaimRequest(
          provider: provider,
          productRef: productRef,
          receiptData: receiptData,
        ),
      );
      return paymentStateSnapshotToEntity(response.requireData().snapshot);
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async {
    try {
      return paymentStateSnapshotToEntity(
        (await _api.getEntitlement()).requireData(),
      );
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }
}
