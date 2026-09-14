import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/payment/models/responses/payment_state_snapshot_model.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test(
    'maps the raw payment snapshot with nullable subscription and pending state',
    () {
      final snapshot = PaymentStateSnapshotModel.fromJson({
        'entitlement': {'plan': 'pro'},
        'subscription': {
          'provider': 'google',
          'currentProductId': 'com.geniport.lifelight.annual',
          'billingPeriod': 'yearly',
          'status': 'active',
          'currentPeriodStart': '2026-09-12T00:00:00.000Z',
          'currentPeriodEnd': '2027-09-12T00:00:00.000Z',
          'autoRenewing': false,
          'pendingProductId': 'com.geniport.lifelight.monthly',
          'pendingEffectiveAt': '2027-09-12T00:00:00.000Z',
        },
      });

      expect(snapshot.entitlement.plan, PaymentPlan.pro);
      expect(snapshot.subscription?.provider, StorePaymentProvider.google);
      expect(snapshot.subscription?.billingPeriod, StoreBillingPeriod.yearly);
      expect(snapshot.subscription?.pendingProductId, StoreProductId.monthly);
      expect(
        snapshot.subscription?.pendingEffectiveAt,
        '2027-09-12T00:00:00.000Z',
      );
    },
  );

  test('maps a free snapshot with no subscription', () {
    final snapshot = PaymentStateSnapshotModel.fromJson({
      'entitlement': {'plan': 'free'},
      'subscription': null,
    });

    expect(snapshot.entitlement.plan, PaymentPlan.free);
    expect(snapshot.subscription, isNull);
  });
}
