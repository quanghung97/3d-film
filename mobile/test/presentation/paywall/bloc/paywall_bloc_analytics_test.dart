import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/data/payment/models/responses/payment_state_snapshot_model.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';

final _proSnapshot = PaymentStateSnapshotEntity(
  entitlement: const PaymentEntitlementEntity(plan: PaymentPlan.pro),
  verifiedPurchaseEnvironment: VerifiedPurchaseEnvironment.production,
  verifiedPurchaseEventId: 'b' * 64,
  subscription: const PaymentSubscriptionSnapshotEntity(
    provider: StorePaymentProvider.google,
    currentProductId: StoreProductId.monthly,
    billingPeriod: StoreBillingPeriod.monthly,
    status: StoreSubscriptionStatus.active,
    currentPeriodStart: '2026-12-03T00:00:00.000Z',
    currentPeriodEnd: '2027-01-03T00:00:00.000Z',
    autoRenewing: true,
    hasVerifiedTrialState: true,
  ),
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
  group('verified sandbox and unknown environments', () {
    for (final purchase in [_purchased, _applePurchased]) {
      for (final isTrial in [false, true]) {
        test(
          'sandbox ${purchase.provider} ${isTrial ? 'trial' : 'paid'} is nonfinancial',
          () async {
            final analytics = FakeAnalyticsService();
            final iap = _FakeIapService(currencyCode: '');
            final base = isTrial
                ? _trialSnapshot(purchase.provider!)
                : _proSnapshot.copyWith(
                    subscription: _proSnapshot.subscription!.copyWith(
                      provider: purchase.provider!,
                    ),
                  );
            final bloc = PaywallBloc(
              iap,
              _ConfigurablePaymentRepository(
                snapshot: base.copyWith(
                  verifiedPurchaseEnvironment:
                      VerifiedPurchaseEnvironment.sandbox,
                ),
              ),
              analytics,
            );
            addTearDown(bloc.close);
            addTearDown(iap.dispose);
            await _buyMonthly(bloc, iap, purchase: purchase);
            final name = isTrial ? 'trial_start_sandbox' : 'purchase_sandbox';
            expect(
              analytics.events
                  .where((event) => event.name == name)
                  .single
                  .parameters,
              {
                'product_id': StoreProductId.monthly.wireValue,
                'plan': 'pro',
                'event_id': (isTrial ? 'a' : 'b') * 64,
              },
            );
            expect(analytics.names, isNot(contains('start_trial')));
            expect(analytics.purchases, isEmpty);
            expect(analytics.appStoreTransactions, isEmpty);
            expect(iap.completedPurchases, contains(purchase));
          },
        );
      }
      test(
        'unknown ${purchase.provider} proof grants entitlement without revenue',
        () async {
          final analytics = FakeAnalyticsService();
          final iap = _FakeIapService();
          final bloc = PaywallBloc(
            iap,
            _ConfigurablePaymentRepository(
              snapshot: _proSnapshot.copyWith(
                verifiedPurchaseEnvironment:
                    VerifiedPurchaseEnvironment.unknown,
                verifiedPurchaseEventId: null,
                subscription: _proSnapshot.subscription!.copyWith(
                  provider: purchase.provider!,
                ),
              ),
            ),
            analytics,
          );
          addTearDown(bloc.close);
          addTearDown(iap.dispose);
          await _buyMonthly(bloc, iap, purchase: purchase);
          expect(analytics.purchases, isEmpty);
          expect(analytics.appStoreTransactions, isEmpty);
          expect(analytics.names, isNot(contains('purchase_sandbox')));
          expect(iap.completedPurchases, contains(purchase));
        },
      );
    }
  });

  group('start_trial', () {
    test(
      'changing plans during an existing trial is not a new trial conversion',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final trial = _trialSnapshot(StorePaymentProvider.google);
        final bloc = PaywallBloc(
          iap,
          _ConfigurablePaymentRepository(
            snapshot: trial,
            entitlementSnapshot: trial,
          ),
          analytics,
        );
        addTearDown(bloc.close);
        addTearDown(iap.dispose);
        bloc.add(const PaywallEvent.productsRequested());
        await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
        bloc.add(const PaywallEvent.planSelected(StoreProductId.annual));
        await bloc.stream.firstWhere(
          (state) => state.selectedProductId == StoreProductId.annual,
        );
        bloc.add(const PaywallEvent.purchaseRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.loading,
        );
        final success = bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.success,
        );
        iap.emitPurchase(
          const IapPurchase(
            status: IapPurchaseStatus.purchased,
            provider: StorePaymentProvider.google,
            productId: null,
            receiptData: 'plan-change-proof',
            transactionId: 'plan-change',
          ),
        );
        await success;
        expect(analytics.names, isNot(contains('start_trial')));
        expect(analytics.purchases, isEmpty);
      },
    );

    test(
      'buying the already active plan does not emit a new trial conversion',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final trial = _trialSnapshot(StorePaymentProvider.google);
        final repository = _ConfigurablePaymentRepository(
          snapshot: trial,
          entitlementSnapshot: trial,
        );
        final bloc = PaywallBloc(iap, repository, analytics);
        addTearDown(bloc.close);
        addTearDown(iap.dispose);
        bloc.add(const PaywallEvent.productsRequested());
        await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
        bloc.add(const PaywallEvent.purchaseRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.loading,
        );
        final success = bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.success,
        );
        iap.emitPurchase(_purchased);
        await success;
        expect(analytics.names, isNot(contains('start_trial')));
      },
    );

    test(
      'different callback objects for one Store transaction are processed once',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final verification = Completer<PaymentStateSnapshotEntity>();
        final repository = _ConfigurablePaymentRepository(
          snapshot: _freeSnapshot,
          verifyFuture: verification.future,
        );
        final bloc = PaywallBloc(iap, repository, analytics);
        addTearDown(bloc.close);
        addTearDown(iap.dispose);
        bloc.add(const PaywallEvent.productsRequested());
        await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
        bloc.add(const PaywallEvent.purchaseRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.loading,
        );
        iap.emitPurchase(_purchased);
        await Future<void>.delayed(Duration.zero);
        final redelivery = IapPurchase(
          status: IapPurchaseStatus.purchased,
          provider: _purchased.provider,
          productId: _purchased.productId,
          receiptData: 'refreshed-proof',
          transactionId: _purchased.transactionId,
        );
        iap.emitPurchase(redelivery);
        await Future<void>.delayed(Duration.zero);
        expect(repository.verifyCalls, 1);
        expect(iap.completedPurchases, isEmpty);
        final success = bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.success,
        );
        verification.complete(_trialSnapshot(StorePaymentProvider.google));
        await success;
        iap.emitPurchase(redelivery);
        await Future<void>.delayed(Duration.zero);
        expect(
          analytics.names.where((name) => name == 'start_trial'),
          hasLength(1),
        );
        expect(repository.verifyCalls, 1);
      },
    );

    test('rapid purchase taps start one Store purchase', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(
          snapshot: _trialSnapshot(StorePaymentProvider.google),
        ),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);
      bloc.add(const PaywallEvent.productsRequested());
      await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
      bloc.add(const PaywallEvent.purchaseRequested());
      bloc.add(const PaywallEvent.purchaseRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.loading,
      );
      await Future<void>.delayed(Duration.zero);
      expect(iap.buyCalls, 1);
      final success = bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.success,
      );
      iap.emitPurchase(_purchased);
      await success;
      expect(
        analytics.names.where((name) => name == 'start_trial'),
        hasLength(1),
      );
    });

    test(
      'restore intent survives network retry and refreshed receipt',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final repository = _ConfigurablePaymentRepository(
          snapshot: _trialSnapshot(StorePaymentProvider.google),
          error: const AppFailure(AppFailureReason.network),
        );
        final bloc = PaywallBloc(iap, repository, analytics);
        addTearDown(bloc.close);
        addTearDown(iap.dispose);
        iap.restoreFuture = Future.value([_purchased]);
        bloc.add(const PaywallEvent.restoreRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.failure,
        );
        expect(analytics.names, isNot(contains('start_trial')));
        expect(iap.completedPurchases, isEmpty);
        repository.error = null;
        final success = bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.success,
        );
        iap.emitPurchase(
          IapPurchase(
            status: IapPurchaseStatus.purchased,
            provider: _purchased.provider,
            productId: _purchased.productId,
            receiptData: 'refreshed-restore-proof',
            transactionId: _purchased.transactionId,
          ),
        );
        await success;
        expect(repository.verifyCalls, 0);
        expect(repository.restoreCalls, 2);
        expect(analytics.names, isNot(contains('start_trial')));
        expect(analytics.parametersOf(AnalyticsEvent.restorePurchase), {
          'plans_restored': 1,
        });
      },
    );

    for (final invalid in [
      'missing identity',
      'provider mismatch',
      'inactive state',
    ]) {
      test('suppresses trial conversion with $invalid', () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final trial = _trialSnapshot(StorePaymentProvider.apple);
        final subscription = trial.subscription!;
        final invalidTrial = trial.copyWith(
          subscription: switch (invalid) {
            'missing identity' => subscription.copyWith(
              trialStartEventId: null,
            ),
            'provider mismatch' => subscription.copyWith(
              provider: StorePaymentProvider.google,
            ),
            _ => subscription.copyWith(status: StoreSubscriptionStatus.revoked),
          },
        );
        final bloc = PaywallBloc(
          iap,
          _ConfigurablePaymentRepository(snapshot: invalidTrial),
          analytics,
        );
        addTearDown(bloc.close);
        addTearDown(iap.dispose);
        await _buyMonthly(bloc, iap, purchase: _applePurchased);
        expect(analytics.names, isNot(contains('start_trial')));
        expect(analytics.purchases, isEmpty);
        expect(analytics.appStoreTransactions, isEmpty);
      });
    }

    for (final asStreamUpdate in [false, true]) {
      test(
        'restore returning purchased does not emit a new conversion (stream: $asStreamUpdate)',
        () async {
          final analytics = FakeAnalyticsService();
          final iap = _FakeIapService();
          final repository = _ConfigurablePaymentRepository(
            snapshot: _trialSnapshot(StorePaymentProvider.google),
          );
          final bloc = PaywallBloc(iap, repository, analytics);
          addTearDown(bloc.close);
          addTearDown(iap.dispose);
          final restore = Completer<List<IapPurchase>>();
          iap.restoreFuture = restore.future;
          bloc.add(const PaywallEvent.restoreRequested());
          await bloc.stream.firstWhere(
            (state) => state.purchaseStatus == AppBlocStatus.loading,
          );
          final success = bloc.stream.firstWhere(
            (state) => state.purchaseStatus == AppBlocStatus.success,
          );
          if (asStreamUpdate) {
            iap.emitPurchase(_purchased);
            await success;
            restore.complete([_purchased]);
          } else {
            restore.complete([_purchased]);
            await success;
          }
          await Future<void>.delayed(Duration.zero);
          expect(analytics.names, isNot(contains('start_trial')));
          expect(analytics.purchases, isEmpty);
          expect(repository.verifyCalls, 0);
          expect(repository.restoreCalls, 1);
          expect(analytics.parametersOf(AnalyticsEvent.restorePurchase), {
            'plans_restored': 1,
          });
        },
      );
    }

    for (final (purchase, currencyCode) in [
      (_purchased, 'USD'),
      (_purchased, ''),
      (_applePurchased, 'USD'),
      (_applePurchased, ''),
    ]) {
      test(
        'reports a verified trial once without paid revenue (${purchase.provider}, $currencyCode)',
        () async {
          final analytics = FakeAnalyticsService();
          final iap = _FakeIapService(currencyCode: currencyCode);
          final bloc = PaywallBloc(
            iap,
            _ConfigurablePaymentRepository(
              snapshot: _trialSnapshot(purchase.provider!),
            ),
            analytics,
          );
          addTearDown(bloc.close);
          addTearDown(iap.dispose);

          bloc.add(const PaywallEvent.productsRequested());
          await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
          expect(analytics.names, isNot(contains('start_trial')));

          bloc.add(const PaywallEvent.purchaseRequested());
          await bloc.stream.firstWhere(
            (state) => state.purchaseStatus == AppBlocStatus.loading,
          );
          expect(analytics.names, isNot(contains('start_trial')));
          final success = bloc.stream.firstWhere(
            (state) => state.purchaseStatus == AppBlocStatus.success,
          );
          iap.emitPurchase(purchase);
          await success;
          iap.emitPurchase(purchase);
          await Future<void>.delayed(Duration.zero);

          expect(
            analytics.events
                .where((event) => event.name == 'start_trial')
                .map((event) => event.parameters),
            [
              {
                'product_id': StoreProductId.monthly.wireValue,
                'plan': 'pro',
                'trial_ends_at': '2026-12-06T00:00:00.000Z',
                'event_id': 'a' * 64,
              },
            ],
          );
          expect(analytics.purchases, isEmpty);
          expect(analytics.appStoreTransactions, isEmpty);
        },
      );
    }

    test('restore of an active trial does not start a new trial', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(
          snapshot: _trialSnapshot(StorePaymentProvider.google),
        ),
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

      expect(analytics.names, isNot(contains('start_trial')));
      expect(analytics.purchases, isEmpty);
      expect(analytics.parametersOf(AnalyticsEvent.restorePurchase), {
        'plans_restored': 1,
      });
    });

    test('a rejected trial records neither trial start nor revenue', () async {
      final analytics = FakeAnalyticsService();
      final iap = _FakeIapService();
      final bloc = PaywallBloc(
        iap,
        _ConfigurablePaymentRepository(
          snapshot: _trialSnapshot(StorePaymentProvider.google, plan: 'free'),
        ),
        analytics,
      );
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      await _buyMonthly(bloc, iap, expectedStatus: AppBlocStatus.failure);

      expect(analytics.names, isNot(contains('start_trial')));
      expect(analytics.purchases, isEmpty);
    });

    test(
      'waits for backend verification before logging a trial start',
      () async {
        final analytics = FakeAnalyticsService();
        final iap = _FakeIapService();
        final verification = Completer<PaymentStateSnapshotEntity>();
        final repository = _ConfigurablePaymentRepository(
          snapshot: _freeSnapshot,
          verifyFuture: verification.future,
        );
        final bloc = PaywallBloc(iap, repository, analytics);
        addTearDown(bloc.close);
        addTearDown(iap.dispose);
        bloc.add(const PaywallEvent.productsRequested());
        await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
        bloc.add(const PaywallEvent.purchaseRequested());
        await bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.loading,
        );
        iap.emitPurchase(
          const IapPurchase(
            status: IapPurchaseStatus.pending,
            provider: StorePaymentProvider.google,
            productId: StoreProductId.monthly,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(analytics.names, isNot(contains('start_trial')));
        iap.emitPurchase(_purchased);
        await Future<void>.delayed(Duration.zero);
        expect(analytics.names, isNot(contains('start_trial')));
        expect(analytics.purchases, isEmpty);
        final success = bloc.stream.firstWhere(
          (state) => state.purchaseStatus == AppBlocStatus.success,
        );
        verification.complete(_trialSnapshot(StorePaymentProvider.google));
        await success;
        expect(
          analytics.names.where((name) => name == 'start_trial'),
          hasLength(1),
        );
      },
    );
  });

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
        expect(analytics.names, isNot(contains('start_trial')));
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
            _ConfigurablePaymentRepository(
              snapshot: _proSnapshot.copyWith(
                subscription: _proSnapshot.subscription!.copyWith(
                  provider: StorePaymentProvider.apple,
                ),
              ),
            ),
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
            _ConfigurablePaymentRepository(
              snapshot: _proSnapshot.copyWith(
                subscription: _proSnapshot.subscription!.copyWith(
                  provider: StorePaymentProvider.apple,
                ),
              ),
            ),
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

  test(
    'checkout tracks one real purchase attempt and the selected product',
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
      bloc.add(const PaywallEvent.purchaseRequested());
      await Future<void>.delayed(Duration.zero);
      expect(analytics.checkoutProducts, isEmpty);
      bloc.add(const PaywallEvent.productsRequested());
      await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
      bloc.add(const PaywallEvent.planSelected(StoreProductId.annual));
      await Future<void>.delayed(Duration.zero);
      expect(analytics.checkoutProducts, isEmpty);
      bloc.add(const PaywallEvent.purchaseRequested());
      bloc.add(const PaywallEvent.purchaseRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.loading,
      );
      await Future<void>.delayed(Duration.zero);
      expect(analytics.checkoutProducts, [StoreProductId.annual]);
      expect(analytics.purchases, isEmpty);
    },
  );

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
      bloc.add(const PaywallEvent.viewed(PaywallTrigger.ordinary));
      await Future<void>.delayed(Duration.zero);

      expect(
        analytics.names.where((name) => name == 'paywall_view'),
        hasLength(1),
      );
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

PaymentStateSnapshotEntity _trialSnapshot(
  StorePaymentProvider provider, {
  String plan = 'pro',
}) =>
    paymentStateSnapshotToEntity(
      PaymentStateSnapshotModel.fromJson({
        'entitlement': {'plan': plan},
        'subscription': {
          'provider': provider.name,
          'currentProductId': StoreProductId.monthly.wireValue,
          'billingPeriod': 'monthly',
          'status': 'active',
          'currentPeriodStart': '2026-12-03T00:00:00.000Z',
          'currentPeriodEnd': '2026-12-06T00:00:00.000Z',
          'autoRenewing': true,
          'isTrial': true,
          'trialEndsAt': '2026-12-06T00:00:00.000Z',
          'trialStartEventId': 'a' * 64,
        },
      }),
    ).copyWith(
      verifiedPurchaseEnvironment: VerifiedPurchaseEnvironment.production,
      verifiedPurchaseEventId: 'b' * 64,
    );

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
  int buyCalls = 0;

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<void> buy(IapProduct product) async {
    buyCalls++;
  }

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
  _ConfigurablePaymentRepository({
    this.snapshot,
    this.error,
    this.verifyFuture,
    this.entitlementSnapshot,
  });

  final PaymentStateSnapshotEntity? snapshot;
  AppFailure? error;
  final Future<PaymentStateSnapshotEntity>? verifyFuture;
  final PaymentStateSnapshotEntity? entitlementSnapshot;
  int verifyCalls = 0;
  int restoreCalls = 0;

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async {
    verifyCalls++;
    if (error != null) throw error!;
    if (verifyFuture != null) return verifyFuture!;
    return snapshot!;
  }

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async {
    restoreCalls++;
    if (error != null) throw error!;
    return snapshot!;
  }

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async {
    if (snapshot == null) {
      throw const AppFailure(AppFailureReason.unknown);
    }
    return entitlementSnapshot ?? _freeSnapshot;
  }
}
