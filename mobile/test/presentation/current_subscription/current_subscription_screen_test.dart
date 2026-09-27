import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/current_subscription/current_subscription_screen.dart';
import 'package:lifelight/presentation/current_subscription/keys/current_subscription_key.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';

void main() {
  late Size originalSize;
  late double originalDevicePixelRatio;

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    originalSize = view.physicalSize;
    originalDevicePixelRatio = view.devicePixelRatio;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 900);
    addTearDown(() {
      view.devicePixelRatio = originalDevicePixelRatio;
      view.physicalSize = originalSize;
    });
  });

  testWidgets('renders the annual plan name, price and billing period', (
    tester,
  ) async {
    await _pumpScreen(tester, _snapshot(StoreProductId.annual));

    expect(_textOf(tester, CurrentSubscriptionKey.planName), 'Pro Yearly');
    expect(_textOf(tester, CurrentSubscriptionKey.price), r'$99.99');
    expect(_textOf(tester, CurrentSubscriptionKey.billingPeriod), '/ year');
  });

  testWidgets('shows a shimmer card while the subscription is loading', (
    tester,
  ) async {
    final products = Completer<List<IapProduct>>();

    await _pumpScreen(
      tester,
      _snapshot(StoreProductId.annual),
      productsFuture: products.future,
      waitForProducts: false,
    );

    try {
      expect(find.byKey(CurrentSubscriptionKey.card), findsOneWidget);
      expect(find.byKey(CurrentSubscriptionKey.cardShimmer), findsOneWidget);
      expect(find.byKey(CurrentSubscriptionKey.planName), findsNothing);
    } finally {
      if (!products.isCompleted) products.complete(_products);
      await tester.pump();
      await tester.pump();
    }
  });

  testWidgets('renders the monthly plan name, price and billing period', (
    tester,
  ) async {
    await _pumpScreen(tester, _snapshot(StoreProductId.monthly));

    expect(_textOf(tester, CurrentSubscriptionKey.planName), 'Pro Monthly');
    expect(_textOf(tester, CurrentSubscriptionKey.price), r'$9.99');
    expect(_textOf(tester, CurrentSubscriptionKey.billingPeriod), '/ month');
  });

  testWidgets('shows ACTIVE and the next renewal date while auto-renewing', (
    tester,
  ) async {
    await _pumpScreen(tester, _snapshot(StoreProductId.annual));

    expect(_textOf(tester, CurrentSubscriptionKey.statusBadge), 'ACTIVE');
    expect(
      _textOf(tester, CurrentSubscriptionKey.renewalLine),
      'Next renewal: July 14, 2027',
    );
  });

  testWidgets('shows the expiry line instead of renewal when auto-renew is off', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      _snapshot(StoreProductId.annual, autoRenewing: false),
    );

    expect(
      _textOf(tester, CurrentSubscriptionKey.renewalLine),
      'Expires on: July 14, 2027',
    );
  });

  testWidgets('maps a grace-period subscription onto its own badge', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      _snapshot(
        StoreProductId.annual,
        status: StoreSubscriptionStatus.gracePeriod,
      ),
    );

    expect(_textOf(tester, CurrentSubscriptionKey.statusBadge), 'GRACE PERIOD');
  });

  testWidgets('lists the western Pro features under the heading', (
    tester,
  ) async {
    await _pumpScreen(tester, _snapshot(StoreProductId.annual));

    expect(
      _textOf(tester, CurrentSubscriptionKey.featuresHeading),
      'INCLUDED PRO FEATURES',
    );
    expect(
      _textOf(tester, CurrentSubscriptionKey.featureItem(0)),
      'Ask the Priest 3× every day',
    );
    expect(
      _textOf(tester, CurrentSubscriptionKey.featureItem(3)),
      'Refine your birth chart with free rectification',
    );
    expect(find.byKey(CurrentSubscriptionKey.featureItem(4)), findsNothing);
  });

  testWidgets('lists the vedic Pro features when the vedic theme is active', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      _snapshot(StoreProductId.annual),
      theme: AppTheme.vedic,
    );

    expect(
      _textOf(tester, CurrentSubscriptionKey.featureItem(0)),
      'Unlimited Jyotishi audio readings',
    );
    expect(
      _textOf(tester, CurrentSubscriptionKey.featureItem(4)),
      'Encrypted offline journal backup & sync',
    );
  });

  testWidgets('renders the thank-you note from the design', (tester) async {
    await _pumpScreen(tester, _snapshot(StoreProductId.annual));

    expect(
      _textOf(tester, CurrentSubscriptionKey.thanksNote),
      'Your celestial guide is fully unlocked. Thank you for '
      'supporting your astronomical journey.',
    );
  });

  testWidgets('stays free of overflow on a short viewport', (tester) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(390, 640);
    addTearDown(() => view.physicalSize = const Size(390, 900));

    await _pumpScreen(tester, _snapshot(StoreProductId.annual));

    expect(tester.takeException(), isNull);
  });
}

String? _textOf(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data;

PaymentStateSnapshotEntity _snapshot(
  StoreProductId productId, {
  bool autoRenewing = true,
  StoreSubscriptionStatus status = StoreSubscriptionStatus.active,
}) => PaymentStateSnapshotEntity(
  entitlement: const PaymentEntitlementEntity(plan: PaymentPlan.pro),
  subscription: PaymentSubscriptionSnapshotEntity(
    provider: StorePaymentProvider.google,
    currentProductId: productId,
    billingPeriod: productId == StoreProductId.annual
        ? StoreBillingPeriod.yearly
        : StoreBillingPeriod.monthly,
    status: status,
    currentPeriodStart: '2026-07-14T00:00:00Z',
    currentPeriodEnd: '2027-07-14T00:00:00Z',
    autoRenewing: autoRenewing,
  ),
);

Future<void> _pumpScreen(
  WidgetTester tester,
  PaymentStateSnapshotEntity snapshot, {
  ThemeData? theme,
  Future<List<IapProduct>>? productsFuture,
  bool waitForProducts = true,
}) async {
  final iap = _FakeIapService(productsFuture: productsFuture);
  final bloc = PaywallBloc(
    iap,
    _StubPaymentRepository(snapshot),
    const NoopAnalyticsService(),
  );
  addTearDown(bloc.close);
  addTearDown(iap.dispose);

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: theme ?? AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: const CurrentSubscriptionScreen(),
        ),
      ),
    ),
  );
  bloc.add(const PaywallEvent.productsRequested());
  await tester.pump();
  if (waitForProducts) await tester.pump();
}

final class _FakeIapService implements IIapService {
  _FakeIapService({this.productsFuture});

  final Future<List<IapProduct>>? productsFuture;
  final _purchaseController = StreamController<IapPurchase>.broadcast();

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<void> buy(IapProduct product) async {}

  @override
  Future<void> changeSubscription(IapProduct product) async {}

  @override
  Future<List<IapProduct>> queryProducts() async {
    if (productsFuture != null) return productsFuture!;
    return _products;
  }

  @override
  Future<List<IapPurchase>> restorePurchases() async => const [];

  @override
  Future<void> completePurchase(IapPurchase purchase) async {}

  Future<void> dispose() => _purchaseController.close();
}

const _products = [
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

final class _StubPaymentRepository implements IPaymentRepository {
  _StubPaymentRepository(this._snapshot);

  final PaymentStateSnapshotEntity _snapshot;

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async => _snapshot;

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) async => _snapshot;

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) async => _snapshot;
}
