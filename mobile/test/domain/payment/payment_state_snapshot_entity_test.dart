import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test('uses the server entitlement plan as the only Pro decision', () {
    const proSnapshot = PaymentStateSnapshotEntity(
      entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      subscription: PaymentSubscriptionSnapshotEntity(
        provider: StorePaymentProvider.apple,
        currentProductId: StoreProductId.monthly,
        billingPeriod: StoreBillingPeriod.monthly,
        status: StoreSubscriptionStatus.active,
        currentPeriodStart: '2026-09-12T00:00:00.000Z',
        currentPeriodEnd: '2026-10-12T00:00:00.000Z',
        autoRenewing: false,
      ),
    );
    const freeSnapshot = PaymentStateSnapshotEntity(
      entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      subscription: PaymentSubscriptionSnapshotEntity(
        provider: StorePaymentProvider.google,
        currentProductId: StoreProductId.annual,
        billingPeriod: StoreBillingPeriod.yearly,
        status: StoreSubscriptionStatus.gracePeriod,
        currentPeriodStart: '2026-09-12T00:00:00.000Z',
        currentPeriodEnd: '2027-09-12T00:00:00.000Z',
        autoRenewing: true,
      ),
    );

    expect(proSnapshot.isPro, isTrue);
    expect(freeSnapshot.isPro, isFalse);
  });
}
