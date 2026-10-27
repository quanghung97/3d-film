import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/payment/models/requests/store_claim_request.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test('serializes only the Store claim contract fields', () {
    const request = StoreClaimRequest(
      provider: StorePaymentProvider.apple,
      productRef: StoreProductId.monthly,
      receiptData: 'opaque-store-proof',
    );

    expect(request.toJson(), {
      'provider': 'apple',
      'productRef': 'com.geniport.astara.monthly',
      'receiptData': 'opaque-store-proof',
    });
  });

  test('omits the client plan when restoring an Android subscription', () {
    const request = StoreClaimRequest(
      provider: StorePaymentProvider.google,
      receiptData: 'opaque-play-token',
    );

    expect(request.toJson(), {
      'provider': 'google',
      'receiptData': 'opaque-play-token',
    });
  });
}
