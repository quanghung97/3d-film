import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/payment/apis/payment_api.dart';
import 'package:lifelight/data/payment/models/requests/store_claim_request.dart';
import 'package:lifelight/data/payment/models/responses/payment_state_snapshot_model.dart';
import 'package:lifelight/data/payment/repositories/payment_repository_impl.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test(
    'uses the raw entitlement endpoint as the authoritative state read',
    () async {
      final api = _RecordingPaymentApi();
      final repository = PaymentRepositoryImpl(api);

      final snapshot = await repository.getEntitlement();

      expect(api.getEntitlementCalls, 1);
      expect(snapshot.entitlement.plan, PaymentPlan.pro);
    },
  );

  test(
    'uses the restore route and maps only its nested authoritative snapshot',
    () async {
      final api = _RecordingPaymentApi();
      final repository = PaymentRepositoryImpl(api);

      final snapshot = await repository.restore(
        provider: StorePaymentProvider.apple,
        productRef: StoreProductId.monthly,
        receiptData: 'opaque-restore-proof',
      );

      expect(api.restoreRequest?.toJson(), {
        'provider': 'apple',
        'productRef': 'com.geniport.lifelight.monthly',
        'receiptData': 'opaque-restore-proof',
      });
      expect(snapshot.entitlement.plan, PaymentPlan.pro);
    },
  );

  test('Android restore omits the unobservable Google base plan', () async {
    final api = _RecordingPaymentApi();
    final repository = PaymentRepositoryImpl(api);

    await repository.restore(
      provider: StorePaymentProvider.google,
      productRef: StoreProductId.monthly,
      receiptData: 'opaque-play-token',
    );

    expect(api.restoreRequest?.toJson(), {
      'provider': 'google',
      'receiptData': 'opaque-play-token',
    });
  });

  test(
    'Android verification omits the unobservable Google base plan',
    () async {
      final api = _RecordingPaymentApi();
      final repository = PaymentRepositoryImpl(api);

      await repository.verify(
        provider: StorePaymentProvider.google,
        productRef: StoreProductId.annual,
        receiptData: 'opaque-play-token',
      );

      expect(api.verifyRequest?.toJson(), {
        'provider': 'google',
        'receiptData': 'opaque-play-token',
      });
    },
  );

  test(
    'uses the verify route and maps only its nested authoritative snapshot',
    () async {
      final api = _RecordingPaymentApi();
      final repository = PaymentRepositoryImpl(api);

      final snapshot = await repository.verify(
        provider: StorePaymentProvider.google,
        productRef: StoreProductId.annual,
        receiptData: 'opaque-store-proof',
      );

      expect(api.verifyRequest?.toJson(), {
        'provider': 'google',
        'receiptData': 'opaque-store-proof',
      });
      expect(snapshot.entitlement.plan, PaymentPlan.pro);
    },
  );
}

final class _RecordingPaymentApi implements PaymentApi {
  int getEntitlementCalls = 0;
  StoreClaimRequest? verifyRequest;
  StoreClaimRequest? restoreRequest;

  @override
  Future<ApiResponse<PaymentStateSnapshotModel>> getEntitlement() async {
    getEntitlementCalls += 1;
    return _envelope(_snapshot());
  }

  @override
  Future<ApiResponse<PaymentClaimResponseModel>> restore(
    StoreClaimRequest request,
  ) async {
    restoreRequest = request;
    return _envelope(PaymentClaimResponseModel(snapshot: _snapshot()));
  }

  @override
  Future<ApiResponse<PaymentClaimResponseModel>> verify(
    StoreClaimRequest request,
  ) async {
    verifyRequest = request;
    return _envelope(PaymentClaimResponseModel(snapshot: _snapshot()));
  }
}

ApiResponse<T> _envelope<T>(T data) =>
    ApiResponse(success: true, message: 'ok', data: data);

PaymentStateSnapshotModel _snapshot() => PaymentStateSnapshotModel.fromJson({
  'entitlement': {'plan': 'pro'},
  'subscription': null,
});
