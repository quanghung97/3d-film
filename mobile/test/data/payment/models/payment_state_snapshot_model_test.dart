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
      'conversationQuota': {'remaining': 1, 'limit': 1},
    });

    expect(snapshot.entitlement.plan, PaymentPlan.free);
    expect(snapshot.subscription, isNull);
  });

  test('fails closed for every unknown entitlement/subscription enum', () {
    Map<String, dynamic> json() => {
      'entitlement': {'plan': 'free'},
      'subscription': {
        'provider': 'google',
        'currentProductId': 'com.geniport.lifelight.annual',
        'billingPeriod': 'yearly',
        'status': 'active',
        'currentPeriodStart': '2026-09-12T00:00:00.000Z',
        'currentPeriodEnd': '2027-09-12T00:00:00.000Z',
        'autoRenewing': false,
      },
    };

    for (final path in const [
      ('subscription', 'provider'),
      ('subscription', 'currentProductId'),
      ('subscription', 'billingPeriod'),
      ('subscription', 'status'),
    ]) {
      final body = json();
      (body[path.$1] as Map<String, dynamic>)[path.$2] = 'future-value';
      expect(
        () => PaymentStateSnapshotModel.fromJson(body),
        throwsA(isA<ArgumentError>()),
        reason: '${path.$1}.${path.$2} cannot grant or invent payment state',
      );
    }
  });

  test('maps additive unknown entitlement plans to non-entitling Free', () {
    final snapshot = PaymentStateSnapshotModel.fromJson({
      'entitlement': {'plan': 'future-paid-tier'},
      'subscription': null,
      'conversationQuota': {'remaining': 0, 'limit': 0},
    });

    expect(snapshot.entitlement.plan, PaymentPlan.free);
    expect(
      paymentStateSnapshotToEntity(snapshot).entitlement.plan,
      PaymentPlan.free,
    );
  });

  group('conversationQuota', () {
    test('carries the exhausted quota through to the entity', () {
      final snapshot = PaymentStateSnapshotModel.fromJson({
        'entitlement': {'plan': 'free'},
        'subscription': null,
        'conversationQuota': {'remaining': 0, 'limit': 1},
      });

      final entity = paymentStateSnapshotToEntity(snapshot);

      expect(entity.conversationQuota.remaining, 0);
      expect(entity.conversationQuota.limit, 1);
      expect(entity.conversationQuota.hasRemaining, isFalse);
    });

    test('reports remaining asks when the user still has a slot', () {
      final snapshot = PaymentStateSnapshotModel.fromJson({
        'entitlement': {'plan': 'pro'},
        'subscription': null,
        'conversationQuota': {'remaining': 2, 'limit': 3},
      });

      final entity = paymentStateSnapshotToEntity(snapshot);

      expect(entity.conversationQuota.remaining, 2);
      expect(entity.conversationQuota.hasRemaining, isTrue);
    });

    test('defaults to an exhausted quota when the server omits it', () {
      final snapshot = PaymentStateSnapshotModel.fromJson({
        'entitlement': {'plan': 'free'},
        'subscription': null,
      });

      final entity = paymentStateSnapshotToEntity(snapshot);

      expect(
        entity.conversationQuota.hasRemaining,
        isFalse,
        reason: 'an unknown quota must not read as an available ask',
      );
    });
  });
}
