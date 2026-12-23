import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/payment/apis/payment_api.dart';
import 'package:astara/data/payment/models/requests/store_claim_request.dart';
import 'package:astara/data/payment/models/responses/payment_state_snapshot_model.dart';
import 'package:astara/data/payment/repositories/payment_repository_impl.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test(
    'verified legacy Apple proof classifies sandbox; explicit unknown or conflict stays closed',
    () async {
      final start = DateTime.utc(2026, 12);
      final end = DateTime.utc(2027);
      final payload = base64Url
          .encode(
            utf8.encode(
              jsonEncode({
                'environment': 'Sandbox',
                'transactionId': 'test-id',
                'productId': StoreProductId.monthly.wireValue,
                'purchaseDate': start.millisecondsSinceEpoch,
                'expiresDate': end.millisecondsSinceEpoch,
              }),
            ),
          )
          .replaceAll('=', '');
      final proof = 'header.$payload.signature';
      final snapshot = {
        'entitlement': {'plan': 'pro'},
        'subscription': {
          'provider': 'apple',
          'currentProductId': StoreProductId.monthly.wireValue,
          'billingPeriod': 'monthly',
          'status': 'active',
          'autoRenewing': true,
          'currentPeriodStart': start.toIso8601String(),
          'currentPeriodEnd': end.toIso8601String(),
          'isTrial': false,
        },
      };
      final api = _RecordingPaymentApi();
      final repository = PaymentRepositoryImpl(api);
      for (final (metadata, expected) in [
        (<String, Object?>{}, VerifiedPurchaseEnvironment.sandbox),
        (
          {
            'verifiedPurchaseEnvironment': null,
            'verifiedPurchaseEventId': null,
          },
          VerifiedPurchaseEnvironment.unknown,
        ),
        (
          {
            'verifiedPurchaseEnvironment': 'production',
            'verifiedPurchaseEventId': 'a' * 64,
          },
          VerifiedPurchaseEnvironment.unknown,
        ),
      ]) {
        api.claim = PaymentClaimResponseModel.fromJson({
          'snapshot': snapshot,
          ...metadata,
        });
        final result = await repository.verify(
          provider: StorePaymentProvider.apple,
          productRef: StoreProductId.monthly,
          receiptData: proof,
        );
        expect(result.verifiedPurchaseEnvironment, expected);
        expect(
          result.verifiedPurchaseEventId,
          expected == VerifiedPurchaseEnvironment.sandbox
              ? matches(RegExp(r'^[a-f0-9]{64}$'))
              : isNull,
        );
        expect(result.isPro, isTrue);
      }
    },
  );

  test(
    'Google environment comes only from the verified API metadata',
    () async {
      final api = _RecordingPaymentApi();
      final repository = PaymentRepositoryImpl(api);
      for (final (value, expected) in [
        ('production', VerifiedPurchaseEnvironment.production),
        ('sandbox', VerifiedPurchaseEnvironment.sandbox),
        (42, VerifiedPurchaseEnvironment.unknown),
      ]) {
        api.claim = PaymentClaimResponseModel.fromJson({
          'snapshot': {
            'entitlement': {'plan': 'pro'},
          },
          'verifiedPurchaseEnvironment': value,
          'verifiedPurchaseEventId': 'a' * 64,
        });
        final result = await repository.verify(
          provider: StorePaymentProvider.google,
          productRef: null,
          receiptData: 'opaque-token',
        );
        expect(result.verifiedPurchaseEnvironment, expected);
        expect(result.isPro, isTrue);
      }
    },
  );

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
        'productRef': 'com.geniport.astara.monthly',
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
  PaymentClaimResponseModel? claim;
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
    return _envelope(claim ?? PaymentClaimResponseModel(snapshot: _snapshot()));
  }
}

ApiResponse<T> _envelope<T>(T data) =>
    ApiResponse(success: true, message: 'ok', data: data);

PaymentStateSnapshotModel _snapshot() => PaymentStateSnapshotModel.fromJson({
  'entitlement': {'plan': 'pro'},
  'subscription': null,
});
