import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';

const _proSnapshot = PaymentStateSnapshotEntity(
  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
);

const _freeSnapshot = PaymentStateSnapshotEntity(
  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
);

const _purchased = IapPurchase(
  status: IapPurchaseStatus.purchased,
  provider: StorePaymentProvider.google,
  productId: StoreProductId.monthly,
  receiptData: 'opaque-proof',
  transactionId: 'GPA.1234-5678-9012-34567',
);

const _applePurchased = IapPurchase(
  status: IapPurchaseStatus.purchased,
  provider: StorePaymentProvider.apple,
  productId: StoreProductId.monthly,
  receiptData: 'signed-proof',
  transactionId: '123456789',
);

void main() {
  group('subscription_purchase (Sheet 1 #37, typed purchase)', () {
    test(
      'a verified purchase is reported as a revenue event, not a log',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final bloc = PaywallBloc(
          iap,
          _ConfigurablePaymentRepository(snapshot: _proSnapshot),
          analytics,
        );
        addTearDown(bloc.close);
        addTearDown(iap.dispose);

        await _buyMonthly(bloc, iap);

        expect(analytics.purchases, hasLength(1));
        final purchase = analytics.purchases.single;
        expect(purchase.productId, StoreProductId.monthly.wireValue);
        expect(purchase.plan, 'pro');
        expect(purchase.value, 9.99);
        expect(purchase.currency, 'USD');
        expect(analytics.appStoreTransactions, isEmpty);
      },
    );

    test('a purchase does not infer an entitlement change on mobile', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      await _buyMonthly(bloc, iap);

      expect(analytics.propertyOf(AnalyticsUserProperty.plan), isNull);
    });

    test('a backend rejection reports no revenue', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _freeSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.productsRequested());
      await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
      bloc.add(const PaywallEvent.purchaseRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.loading,
      );
      final failure = bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.failure,
      );
      iap.emitPurchase(_purchased);
      await failure;

      expect(analytics.purchases, isEmpty);
      expect(analytics.propertyOf(AnalyticsUserProperty.plan), isNull);
    });

    test('a Store price without a currency reports no revenue', () async {
      // Firebase rejects a value without its currency, so an unpriced Store
      // catalog must suppress the event rather than report a guessed amount.
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService(currencyCode: '');
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      await _buyMonthly(bloc, iap);

      expect(analytics.purchases, isEmpty);
      expect(analytics.propertyOf(AnalyticsUserProperty.plan), isNull);
    });
  });

  group('StoreKit 2 in_app_purchase', () {
    for (final currency in ['USD', '']) {
      test(
        'logs one transaction without duplicate revenue (currency: $currency)',
        () async {
          final analytics = FakeAnalyticsService();
          final iap = _FakeIapService(currencyCode: currency);
          final bloc = PaywallBloc(
            iap,
            _ConfigurablePaymentRepository(snapshot: _proSnapshot),
            analytics,
          );
          addTearDown(bloc.close);
          addTearDown(iap.dispose);

          await _buyMonthly(bloc, iap, purchase: _applePurchased);
          iap.emitPurchase(_applePurchased);
          await Future<void>.delayed(Duration.zero);

          expect(analytics.appStoreTransactions, ['123456789']);
          expect(analytics.purchases, isEmpty);
        },
      );
    }

    test('backend rejection records no StoreKit revenue', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _freeSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      await _buyMonthly(
        bloc,
        iap,
        purchase: _applePurchased,
        expectedStatus: AppBlocStatus.failure,
      );

      expect(analytics.appStoreTransactions, isEmpty);
      expect(analytics.purchases, isEmpty);
    });

    for (final transactionId in [null, '']) {
      test(
        'retains purchase reporting without a Store ID ($transactionId)',
        () async {
          final analytics = FakeAnalyticsService();
          final iap = _FakeIapService();
          final bloc = PaywallBloc(
            iap,
            _ConfigurablePaymentRepository(snapshot: _proSnapshot),
            analytics,
          );
          addTearDown(bloc.close);
          addTearDown(iap.dispose);

          await _buyMonthly(
            bloc,
            iap,
            purchase: IapPurchase(
              status: IapPurchaseStatus.purchased,
              provider: StorePaymentProvider.apple,
              productId: StoreProductId.monthly,
              receiptData: 'signed-proof',
              transactionId: transactionId,
            ),
          );

          expect(analytics.appStoreTransactions, isEmpty);
          expect(analytics.purchases, hasLength(1));
        },
      );
    }

    test('restoring an App Store transaction records no new revenue', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);
      iap.restoreFuture = Future.value(const [
        IapPurchase(
          status: IapPurchaseStatus.restored,
          provider: StorePaymentProvider.apple,
          productId: StoreProductId.monthly,
          receiptData: 'restore-proof',
          transactionId: '123456789',
        ),
      ]);

      bloc.add(const PaywallEvent.restoreRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.success,
      );

      expect(analytics.appStoreTransactions, isEmpty);
      expect(analytics.purchases, isEmpty);
      expect(analytics.parametersOf(AnalyticsEvent.restorePurchase), {
        'plans_restored': 1,
      });
    });
  });

  group('paywall_view (Sheet 1 #36)', () {
    test('an ordinary open reports pro_feature', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.viewed(PaywallTrigger.ordinary));
      await Future<void>.delayed(Duration.zero);

      expect(analytics.parametersOf(AnalyticsEvent.paywallView), {
        'reason': 'pro_feature',
      });
    });

    test('an onboarding open reports onboarding', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.viewed(PaywallTrigger.onboarding));
      await Future<void>.delayed(Duration.zero);

      expect(
        analytics.parametersOf(AnalyticsEvent.paywallView)?['reason'],
        'onboarding',
      );
    });

    test('loading the catalog alone is not a view', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.productsRequested());
      await bloc.stream.firstWhere((state) => state.products.isNotEmpty);

      expect(analytics.logged(AnalyticsEvent.paywallView), isFalse);
    });
  });

  group('iap_verify_fail (Sheet 1 #41)', () {
    test(
      'a failed receipt verification reports the product and code',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final bloc = PaywallBloc(
          iap,
          _ConfigurablePaymentRepository(
            error: const AppFailure(AppFailureReason.storeClaimInvalid),
          ),
          analytics,
        );
        addTearDown(bloc.close);
        addTearDown(iap.dispose);

        bloc.add(const PaywallEvent.productsRequested());
        await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
        bloc.add(const PaywallEvent.purchaseRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.loading,
        );
        final failure = bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.failure,
        );
        iap.emitPurchase(_purchased);
        await failure;

        // The reported vocabulary is now the app's own failure reason rather
        // than the raw backend code: the bloc no longer receives a wire code,
        // and the reason is the more stable label — it survives a backend
        // renumbering and still names the same condition.
        expect(analytics.parametersOf(AnalyticsEvent.iapVerifyFail), {
          'product_id': StoreProductId.monthly.wireValue,
          'error_code': AppFailureReason.storeClaimInvalid.name,
        });
        expect(analytics.purchases, isEmpty);
      },
    );

    test(
      'a purchase update missing its receipt still reports the failure',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final bloc = PaywallBloc(
          iap,
          _ConfigurablePaymentRepository(snapshot: _proSnapshot),
          analytics,
        );
        addTearDown(bloc.close);
        addTearDown(iap.dispose);

        bloc.add(const PaywallEvent.productsRequested());
        await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
        bloc.add(const PaywallEvent.purchaseRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.loading,
        );
        final failure = bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.failure,
        );
        iap.emitPurchase(
          const IapPurchase(
            status: IapPurchaseStatus.purchased,
            provider: StorePaymentProvider.google,
            productId: StoreProductId.monthly,
          ),
        );
        await failure;

        expect(analytics.parametersOf(AnalyticsEvent.iapVerifyFail), {
          'product_id': StoreProductId.monthly.wireValue,
          'error_code': AppFailureReason.purchaseFailed.name,
        });
      },
    );
  });

  group('restore_purchase (Sheet 1 #43)', () {
    test(
      'a Store restore rejected by the backend reports no restore',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final bloc = PaywallBloc(
          iap,
          _ConfigurablePaymentRepository(snapshot: _freeSnapshot),
          analytics,
        );
        addTearDown(bloc.close);
        addTearDown(iap.dispose);
        iap.restoreFuture = Future.value(const [
          IapPurchase(
            status: IapPurchaseStatus.restored,
            provider: StorePaymentProvider.google,
            productId: StoreProductId.monthly,
            receiptData: 'restore-proof',
          ),
        ]);

        bloc.add(const PaywallEvent.restoreRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.failure,
        );

        expect(analytics.logged(AnalyticsEvent.restorePurchase), isFalse);
        expect(analytics.propertyOf(AnalyticsUserProperty.plan), isNull);
      },
    );

    test('a successful restore reports how many plans came back', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);
      iap.restoreFuture = Future.value(const [
        IapPurchase(
          status: IapPurchaseStatus.restored,
          provider: StorePaymentProvider.google,
          productId: StoreProductId.monthly,
          receiptData: 'restore-proof',
        ),
      ]);

      bloc.add(const PaywallEvent.restoreRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.success,
      );

      expect(analytics.parametersOf(AnalyticsEvent.restorePurchase), {
        'plans_restored': 1,
      });
      expect(analytics.propertyOf(AnalyticsUserProperty.plan), isNull);
      expect(
        analytics.purchases,
        isEmpty,
        reason: 'a restore recovers an existing plan; it is not new revenue',
      );
    });

    test('an empty restore reports nothing', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(snapshot: _proSnapshot),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.restoreRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.failure,
      );

      expect(analytics.logged(AnalyticsEvent.restorePurchase), isFalse);
    });
  });
}

Future<void> _buyMonthly(
  PaywallBloc bloc,
  _FakeIapService iap, {
  IapPurchase purchase = _purchased,
  AppBlocStatus expectedStatus = AppBlocStatus.success,
}) async {
  bloc.add(const PaywallEvent.productsRequested());
  await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
  bloc.add(const PaywallEvent.purchaseRequested());
  await bloc.stream.firstWhere(
    (state) => state.purchaseStatus == AppBlocStatus.loading,
  );
  final success = bloc.stream.firstWhere(
    (state) => state.purchaseStatus == expectedStatus,
  );
  iap.emitPurchase(purchase);
  await success;
}

final class _FakeIapService implements IIapService {
  _FakeIapService({this.currencyCode = 'USD'});

  final String currencyCode;
  final _purchaseController = StreamController<IapPurchase>.broadcast();
  final completedPurchases = <IapPurchase>[];
  Future<List<IapPurchase>>? restoreFuture;

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<void> buy(IapProduct product) async {}

  @override
  Future<List<IapProduct>> queryProducts() async => [
    IapProduct(
      productId: StoreProductId.monthly,
      title: 'Monthly',
      priceDisplay: r'$9.99',
      rawPrice: 9.99,
      currencyCode: currencyCode,
    ),
    IapProduct(
      productId: StoreProductId.annual,
      title: 'Yearly',
      priceDisplay: r'$99.99',
      rawPrice: 99.99,
      currencyCode: currencyCode,
    ),
  ];

  @override
  Future<void> changeSubscription(IapProduct product) async {}

  @override
  Future<List<IapPurchase>> restorePurchases() async {
    final future = restoreFuture;
    return future == null ? const [] : await future;
  }

  @override
  Future<void> completePurchase(IapPurchase purchase) async {
    completedPurchases.add(purchase);
  }

  void emitPurchase(IapPurchase purchase) => _purchaseController.add(purchase);

  Future<void> dispose() => _purchaseController.close();
}

final class _ConfigurablePaymentRepository implements IPaymentRepository {
  _ConfigurablePaymentRepository({this.snapshot, this.error});

  final PaymentStateSnapshotEntity? snapshot;
  final AppFailure? error;

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async {
    if (error != null) throw error!;
    return snapshot!;
  }

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async {
    if (error != null) throw error!;
    return snapshot!;
  }

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async {
    if (snapshot == null) {
      throw const AppFailure(AppFailureReason.unknown);
    }
    return snapshot!;
  }
}
