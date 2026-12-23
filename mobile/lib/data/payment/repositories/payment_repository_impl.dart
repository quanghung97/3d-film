import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/data/core/api_response_extensions.dart';
import 'package:astara/data/payment/apis/payment_api.dart';
import 'package:astara/data/payment/models/requests/store_claim_request.dart';
import 'package:astara/data/payment/models/responses/payment_state_snapshot_model.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';

/// Maps the payment HTTP boundary into server-authoritative domain snapshots.
@LazySingleton(as: IPaymentRepository)
class PaymentRepositoryImpl implements IPaymentRepository {
  PaymentRepositoryImpl(this._api);

  final PaymentApi _api;

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async => guardFailure(() async {
    final response = await _api.verify(
      StoreClaimRequest(
        provider: provider,
        productRef: provider == StorePaymentProvider.apple ? productRef : null,
        receiptData: receiptData,
      ),
    );
    final claim = response.requireData();
    final snapshot = paymentStateSnapshotToEntity(claim.snapshot);
    var environment = claim.verifiedPurchaseEnvironment;
    var eventId = claim.verifiedPurchaseEventId;
    // This decoder runs only after the server accepted the exact Apple JWS.
    // It never authorizes entitlement or classifies opaque Google tokens.
    if (provider == StorePaymentProvider.apple) {
      final payload = _verifiedApplePayload(receiptData);
      if (payload != null) {
        final appleEnvironment = switch (payload['environment']) {
          'Production' => VerifiedPurchaseEnvironment.production,
          'Sandbox' ||
          'Xcode' ||
          'LocalTesting' => VerifiedPurchaseEnvironment.sandbox,
          _ => VerifiedPurchaseEnvironment.unknown,
        };
        final transactionId = payload['transactionId'];
        final appleEventId = transactionId is String && transactionId.isNotEmpty
            ? sha256
                  .convert(utf8.encode('astara:purchase:apple:$transactionId'))
                  .toString()
            : null;
        if (claim.legacyPurchaseMetadata &&
            _matchesAppleSubscription(snapshot, payload)) {
          environment = appleEnvironment;
          eventId = appleEventId;
        } else if (environment != appleEnvironment || eventId != appleEventId) {
          environment = VerifiedPurchaseEnvironment.unknown;
          eventId = null;
        }
      }
    }
    return snapshot.copyWith(
      verifiedPurchaseEnvironment: environment,
      verifiedPurchaseEventId:
          environment == VerifiedPurchaseEnvironment.unknown ? null : eventId,
    );
  });

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async => guardFailure(() async {
    final response = await _api.restore(
      StoreClaimRequest(
        provider: provider,
        productRef: provider == StorePaymentProvider.apple ? productRef : null,
        receiptData: receiptData,
      ),
    );
    return paymentStateSnapshotToEntity(response.requireData().snapshot);
  });

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      guardFailure(() async {
        return paymentStateSnapshotToEntity(
          (await _api.getEntitlement()).requireData(),
        );
      });
}

Map<String, dynamic>? _verifiedApplePayload(String jws) {
  final parts = jws.split('.');
  if (parts.length != 3 || parts.any((part) => part.isEmpty)) return null;
  try {
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return payload is Map<String, dynamic> ? payload : null;
  } on FormatException {
    return null;
  }
}

bool _matchesAppleSubscription(
  PaymentStateSnapshotEntity snapshot,
  Map<String, dynamic> payload,
) {
  final subscription = snapshot.subscription;
  return snapshot.isPro &&
      subscription != null &&
      subscription.provider == StorePaymentProvider.apple &&
      subscription.status == StoreSubscriptionStatus.active &&
      subscription.hasVerifiedTrialState &&
      subscription.currentProductId.wireValue == payload['productId'] &&
      payload['purchaseDate'] is int &&
      payload['expiresDate'] is int &&
      DateTime.tryParse(
            subscription.currentPeriodStart,
          )?.millisecondsSinceEpoch ==
          payload['purchaseDate'] &&
      DateTime.tryParse(
            subscription.currentPeriodEnd,
          )?.millisecondsSinceEpoch ==
          payload['expiresDate'] &&
      payload['revocationDate'] == null &&
      subscription.isTrial == (payload['offerDiscountType'] == 'FREE_TRIAL');
}
