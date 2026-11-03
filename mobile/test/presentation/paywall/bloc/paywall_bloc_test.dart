import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';

void main() {
  test('pending keeps the purchase expected until purchased', () async {
    final iap = _FakeIapService();
    final payment = _ConfigurablePaymentRepository(
      snapshot: const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      ),
    );
    final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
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
        provider: StorePaymentProvider.apple,
        productId: StoreProductId.monthly,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    const purchase = IapPurchase(
      status: IapPurchaseStatus.purchased,
      provider: StorePaymentProvider.apple,
      productId: StoreProductId.monthly,
      receiptData: 'signed-proof',
    );
    iap.emitPurchase(purchase);
    await Future<void>.delayed(Duration.zero);
    expect(payment.verifiedProduct, StoreProductId.monthly);
    expect(bloc.state.purchaseStatus, AppBlocStatus.success);
    iap.emitPurchase(purchase);
    await Future<void>.delayed(Duration.zero);
    expect(iap.completedPurchases, [purchase]);
  });

  test(
    'retryable verification keeps proof unfinished for redelivery',
    () async {
      final iap = _FakeIapService();
      final payment = _ConfigurablePaymentRepository(
        snapshot: const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
        ),
        error: const AppFailure(AppFailureReason.storeVerificationUnavailable),
      );
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
      addTearDown(bloc.close);
      addTearDown(iap.dispose);
      bloc.add(const PaywallEvent.productsRequested());
      await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
      bloc.add(const PaywallEvent.purchaseRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.loading,
      );
      const purchase = IapPurchase(
        status: IapPurchaseStatus.purchased,
        provider: StorePaymentProvider.apple,
        productId: StoreProductId.monthly,
        receiptData: 'retry-proof',
      );
      final failure = bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.failure,
      );
      iap.emitPurchase(purchase);
      await failure;
      expect(iap.completedPurchases, isEmpty);
      payment.error = null;
      final success = bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.success,
      );
      iap.emitPurchase(
        IapPurchase(
          status: IapPurchaseStatus.pending,
          provider: purchase.provider,
          productId: purchase.productId,
          receiptData: purchase.receiptData,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final redelivery = IapPurchase(
        status: purchase.status,
        provider: purchase.provider,
        productId: purchase.productId,
        receiptData: purchase.receiptData,
      );
      iap.emitPurchase(redelivery);
      await success;
      expect(iap.completedPurchases, [redelivery]);
    },
  );

  test('Android restore resolves its base plan through the backend', () async {
    final iap = _FakeIapService();
    final payment = _ConfigurablePaymentRepository(
      snapshot: const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      ),
    );
    final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    const purchase = IapPurchase(
      status: IapPurchaseStatus.restored,
      provider: StorePaymentProvider.google,
      productId: null,
      receiptData: 'restore-proof',
    );
    iap.restoreFuture = Future.value([purchase]);
    final success = bloc.stream.firstWhere(
      (state) => state.purchaseStatus == AppBlocStatus.success,
    );
    bloc.add(const PaywallEvent.restoreRequested());
    await success;
    expect(payment.restoredProduct, isNull);
    expect(iap.completedPurchases, [purchase]);
  });

  test('unprompted shared Android SKU never reaches the backend', () async {
    final iap = _FakeIapService();
    final payment = _ConfigurablePaymentRepository(
      snapshot: const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      ),
    );
    final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    bloc.add(const PaywallEvent.productsRequested());
    await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
    const purchase = IapPurchase(
      status: IapPurchaseStatus.purchased,
      provider: StorePaymentProvider.google,
      productId: null,
      receiptData: 'stale-proof',
    );
    iap.emitPurchase(purchase);
    await Future<void>.delayed(Duration.zero);
    expect(payment.verifiedProduct, isNull);
    expect(iap.completedPurchases, [purchase]);
  });

  test('Android purchase without a base plan exits loading', () async {
    final iap = _FakeIapService();
    final payment = _ConfigurablePaymentRepository(
      snapshot: const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      ),
    );
    final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    bloc.add(const PaywallEvent.productsRequested());
    await bloc.stream.firstWhere((state) => state.products.isNotEmpty);
    bloc.add(const PaywallEvent.purchaseRequested());
    await bloc.stream.firstWhere(
      (state) => state.purchaseStatus == AppBlocStatus.loading,
    );
    const purchase = IapPurchase(
      status: IapPurchaseStatus.purchased,
      provider: StorePaymentProvider.google,
      productId: null,
      receiptData: 'unknown-product-proof',
    );
    iap.emitPurchase(purchase);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.purchaseStatus, AppBlocStatus.success);
    expect(payment.verifiedProduct, isNull);
    iap.emitPurchase(purchase);
    await Future<void>.delayed(Duration.zero);
    expect(iap.completedPurchases, [purchase]);
  });

  test(
    'a stale Store-queued purchase arriving without a buy/restore is finished '
    'silently and never reaches the backend',
    () async {
      final iap = _FakeIapService();
      final payment = _ConfigurablePaymentRepository(
        snapshot: const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
        ),
      );
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.productsRequested());
      await bloc.stream.firstWhere(
        (state) =>
            state.loadProductsStatus == AppBlocStatus.initial &&
            state.products.isNotEmpty,
      );

      const purchase = IapPurchase(
        status: IapPurchaseStatus.purchased,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
        receiptData: 'opaque-proof',
      );
      iap.emitPurchase(purchase);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.purchaseStatus, isNot(AppBlocStatus.success));
      expect(
        bloc.state.purchaseStatus,
        isNot(AppBlocStatus.failure),
        reason: 'nothing the user did should surface an error toast',
      );
      expect(
        payment.verifiedProduct,
        isNull,
        reason: 'a stale transaction must never spam the verify endpoint',
      );
      expect(iap.completedPurchases, [purchase]);
    },
  );

  test(
    'completes a native purchase only after a verified Pro snapshot',
    () async {
      final iap = _FakeIapService();
      final payment = _ConfigurablePaymentRepository(
        snapshot: const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
        ),
      );
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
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
      const purchase = IapPurchase(
        status: IapPurchaseStatus.purchased,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
        receiptData: 'opaque-proof',
      );

      iap.emitPurchase(purchase);

      expect((await success).paymentState, same(payment.snapshot));
      expect(payment.verifiedProduct, StoreProductId.monthly);
      expect(iap.completedPurchases, [purchase]);
    },
  );

  test(
    'finishes the native transaction even when verification fails, so a retry never sees a pending transaction',
    () async {
      final iap = _FakeIapService();
      final payment = _ConfigurablePaymentRepository(
        error: const AppFailure(AppFailureReason.storeClaimInvalid),
      );
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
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
      const purchase = IapPurchase(
        status: IapPurchaseStatus.purchased,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
        receiptData: 'opaque-proof',
      );
      iap.emitPurchase(purchase);

      expect(
        (await failure).error,
        const AppFailure(AppFailureReason.storeClaimInvalid),
      );
      expect(iap.completedPurchases, [purchase]);
    },
  );

  test(
    'finishes the native transaction when the backend explicitly rejects entitlement',
    () async {
      final iap = _FakeIapService();
      final payment = _ConfigurablePaymentRepository(
        snapshot: const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
        ),
      );
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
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
      const purchase = IapPurchase(
        status: IapPurchaseStatus.purchased,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
        receiptData: 'opaque-proof',
      );
      iap.emitPurchase(purchase);

      expect(
        (await failure).error,
        const AppFailure(AppFailureReason.notEntitled),
      );
      expect(iap.completedPurchases, [purchase]);
    },
  );

  test(
    'waits for the terminal restore result instead of treating an in-flight restore as empty',
    () async {
      final iap = _FakeIapService();
      final payment = _ConfigurablePaymentRepository(
        snapshot: const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
        ),
      );
      final restore = Completer<List<IapPurchase>>();
      iap.restoreFuture = restore.future;
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.restoreRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.purchaseStatus, AppBlocStatus.loading);

      const purchase = IapPurchase(
        status: IapPurchaseStatus.restored,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
        receiptData: 'restore-proof',
      );
      final success = bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.success,
      );
      restore.complete([purchase]);

      await success;
      expect(payment.restoredProduct, StoreProductId.monthly);
      expect(iap.completedPurchases, [purchase]);
    },
  );

  test(
    'uses the platform subscription-change operation without changing the current backend snapshot locally',
    () async {
      final iap = _FakeIapService();
      const currentSnapshot = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
        subscription: PaymentSubscriptionSnapshotEntity(
          provider: StorePaymentProvider.google,
          currentProductId: StoreProductId.monthly,
          billingPeriod: StoreBillingPeriod.monthly,
          status: StoreSubscriptionStatus.active,
          currentPeriodStart: '2026-09-01T00:00:00.000Z',
          currentPeriodEnd: '2026-10-01T00:00:00.000Z',
          autoRenewing: true,
        ),
      );
      final payment = _ConfigurablePaymentRepository(snapshot: currentSnapshot);
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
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
      iap.emitPurchase(
        const IapPurchase(
          status: IapPurchaseStatus.purchased,
          provider: StorePaymentProvider.google,
          productId: StoreProductId.monthly,
          receiptData: 'opaque-proof',
        ),
      );
      await success;

      bloc.add(const PaywallEvent.planSelected(StoreProductId.annual));
      bloc.add(const PaywallEvent.purchaseRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.initial,
      );

      expect(iap.changedProducts, [StoreProductId.annual]);
      expect(bloc.state.paymentState, same(currentSnapshot));
    },
  );

  test(
    'loads the current backend snapshot so selecting the other product starts a Store change',
    () async {
      final iap = _FakeIapService();
      const currentSnapshot = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
        subscription: PaymentSubscriptionSnapshotEntity(
          provider: StorePaymentProvider.apple,
          currentProductId: StoreProductId.annual,
          billingPeriod: StoreBillingPeriod.yearly,
          status: StoreSubscriptionStatus.active,
          currentPeriodStart: '2026-09-01T00:00:00.000Z',
          currentPeriodEnd: '2027-09-01T00:00:00.000Z',
          autoRenewing: true,
        ),
      );
      final payment = _ConfigurablePaymentRepository(snapshot: currentSnapshot);
      final bloc = PaywallBloc(iap, payment, const NoopAnalyticsService());
      addTearDown(bloc.close);
      addTearDown(iap.dispose);

      bloc.add(const PaywallEvent.productsRequested());
      await bloc.stream.firstWhere(
        (state) => state.paymentState == currentSnapshot,
      );
      bloc.add(const PaywallEvent.planSelected(StoreProductId.monthly));
      bloc.add(const PaywallEvent.purchaseRequested());
      await bloc.stream.firstWhere(
        (state) => state.purchaseStatus == AppBlocStatus.initial,
      );

      expect(iap.changedProducts, [StoreProductId.monthly]);
      expect(bloc.state.paymentState, same(currentSnapshot));
    },
  );
}

final class _FakeIapService implements IIapService {
  final _purchaseController = StreamController<IapPurchase>.broadcast();
  final completedPurchases = <IapPurchase>[];
  final changedProducts = <StoreProductId>[];
  Future<List<IapPurchase>>? restoreFuture;

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<void> buy(IapProduct product) async {}

  @override
  Future<List<IapProduct>> queryProducts() async => const [
    IapProduct(
      productId: StoreProductId.monthly,
      title: 'Monthly',
      priceDisplay: r'$9.99',
    ),
    IapProduct(
      productId: StoreProductId.annual,
      title: 'Yearly',
      priceDisplay: r'$99.99',
    ),
  ];

  @override
  Future<void> changeSubscription(IapProduct product) async {
    changedProducts.add(product.productId);
  }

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
  AppFailure? error;
  StoreProductId? verifiedProduct;
  StoreProductId? restoredProduct;

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async {
    verifiedProduct = productRef;
    if (error != null) throw error!;
    return snapshot!;
  }

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async {
    restoredProduct = productRef;
    if (error != null) throw error!;
    return snapshot!;
  }

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async => snapshot!;
}
