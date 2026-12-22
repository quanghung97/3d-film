import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/common/widgets/keys/app_button_key.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import 'package:astara/presentation/paywall/paywall_screen.dart';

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

  for (final locale in AppLocalizations.supportedLocales) {
    test('Pro conversation allowance is eight daily in $locale', () async {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.deepenYourCosmicJourneyDescription, contains('8'));
      expect(l10n.proAskPriestDaily, contains('8'));
      expect(l10n.proAskPriestDaily, isNot(contains('5')));
    });
  }

  testWidgets('onboarding shows the Store plans in a scrollable paywall', (
    tester,
  ) async {
    final iap = _FakeIapService();
    final bloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, bloc, trigger: PaywallTrigger.onboarding);

    expect(find.byKey(PaywallKey.scrollView), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(PaywallKey.description)).data,
      _description,
    );
    expect(find.byKey(PaywallKey.featureChipsScroll), findsNothing);
    expect(
      tester
          .widget<Text>(
            find.byKey(
              PaywallKey.billingCycle(StoreProductId.monthly.wireValue),
            ),
          )
          .data,
      'Billed Monthly',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(
              PaywallKey.billingCycle(StoreProductId.annual.wireValue),
            ),
          )
          .data,
      'Billed Yearly',
    );
    expect(
      tester.widget<Text>(find.byKey(PaywallKey.cancellationDisclosure)).data,
      'No commitment. Cancel anytime in settings.',
    );
    expect(
      tester
          .widget<InkWell>(find.byKey(PaywallKey.startTrialButton))
          .borderRadius,
      BorderRadius.circular(999),
    );
    expect(
      tester
          .widgetList<Text>(find.byKey(AppButtonKey.label))
          .map((t) => t.data),
      contains('Start with Pro'),
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(PaywallKey.planPrice(StoreProductId.monthly.wireValue)),
          )
          .data,
      r'$7.99',
    );
    await tester.tap(
      find.byKey(PaywallKey.planCard(StoreProductId.annual.wireValue)),
    );
    await tester.pump();
    expect(bloc.state.selectedProductId, StoreProductId.annual);
  });

  testWidgets('onboarding stays scrollable after a mounted resize', (
    tester,
  ) async {
    final iap = _FakeIapService();
    final bloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, bloc, trigger: PaywallTrigger.onboarding);

    tester.view.physicalSize = const Size(320, 700);
    await tester.pump();
    await tester.ensureVisible(find.byKey(PaywallKey.cancellationDisclosure));
    await tester.pump();
    expect(find.byKey(PaywallKey.cancellationDisclosure), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byKey(PaywallKey.cancellationDisclosure)).dy,
      lessThanOrEqualTo(
        tester.getBottomLeft(find.byKey(PaywallKey.scrollView)).dy,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('calculates annual savings from Store prices', (tester) async {
    final iap = _FakeIapService();
    final bloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, bloc);
    expect(
      tester.widget<Text>(find.byKey(PaywallKey.annualSavings)).data,
      r'Save $15.89',
    );
  });

  testWidgets('localizes annual savings in Vietnamese', (tester) async {
    final iap = _FakeIapService();
    final bloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, bloc, locale: const Locale('vi'));

    expect(
      tester.widget<Text>(find.byKey(PaywallKey.annualSavings)).data,
      'Tiết kiệm 15,89 \$',
    );
  });

  testWidgets('uses changed Store prices instead of fixed annual savings', (
    tester,
  ) async {
    final iap = _FakeIapService(
      annualPriceDisplay: r'$89.99',
      annualRawPrice: 89.99,
    );
    final bloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, bloc);

    expect(
      tester.widget<Text>(find.byKey(PaywallKey.annualSavings)).data,
      r'Save $5.89',
    );
  });

  testWidgets('returns true after a successful purchase', (tester) async {
    final iap = _FakeIapService();
    final paywallBloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(paywallBloc.close);
    addTearDown(iap.dispose);
    final purchaseResult = await _pumpPaywall(tester, paywallBloc);

    await tester.tap(find.byKey(PaywallKey.startTrialButton));
    await tester.pump();
    iap.emitPurchase(
      const IapPurchase(
        status: IapPurchaseStatus.purchased,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
        receiptData: 'opaque-proof',
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(paywallBloc.state.purchaseStatus, AppBlocStatus.success);
    expect(
      (await purchaseResult.timeout(const Duration(seconds: 1)))?.verified,
      isTrue,
    );
    // Let the success toast's auto-dismiss timer run out.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('shows a keyed success toast when a purchase is verified', (
    tester,
  ) async {
    final iap = _FakeIapService();
    final paywallBloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(paywallBloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, paywallBloc);

    await tester.tap(find.byKey(PaywallKey.startTrialButton));
    await tester.pump();
    iap.emitPurchase(
      const IapPurchase(
        status: IapPurchaseStatus.purchased,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
        receiptData: 'opaque-proof',
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(PaywallKey.successToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('shows a keyed error toast when a purchase fails', (
    tester,
  ) async {
    final iap = _FakeIapService();
    final paywallBloc = PaywallBloc(
      iap,
      _ProPaymentRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(paywallBloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, paywallBloc);

    await tester.tap(find.byKey(PaywallKey.startTrialButton));
    await tester.pump();
    iap.emitPurchase(
      const IapPurchase(
        status: IapPurchaseStatus.error,
        provider: StorePaymentProvider.google,
        productId: StoreProductId.monthly,
      ),
    );
    await tester.pump();

    expect(find.byKey(PaywallKey.failureToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
    'renders each Store-localized price inside a vertically scrollable paywall',
    (tester) async {
      final iap = _FakeIapService();
      final paywallBloc = PaywallBloc(
        iap,
        _ProPaymentRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(paywallBloc.close);
      addTearDown(iap.dispose);
      await _pumpPaywall(tester, paywallBloc);

      expect(
        tester
            .widget<Text>(
              find.byKey(
                PaywallKey.planPrice(StoreProductId.monthly.wireValue),
              ),
            )
            .data,
        r'$7.99',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(PaywallKey.planPrice(StoreProductId.annual.wireValue)),
            )
            .data,
        r'$79.99',
      );
      expect(
        tester.widget<Text>(find.byKey(PaywallKey.description)).data,
        _description,
      );
      expect(find.byKey(PaywallKey.featureChipsScroll), findsNothing);
    },
  );

  for (final (locale, expected) in [
    (
      'vi',
      'Mở khóa những hiểu biết sâu sắc hơn về vũ trụ với các tính toán chiêm tinh chuyên sâu, tử vi hằng ngày và 8 câu hỏi mỗi ngày dành cho The Priest.',
    ),
    (
      'ar',
      'اكتشف رؤى كونية أعمق مع حسابات فلكية متقدمة وتوقعات فلكية يومية و8 أسئلة يوميًا لـ The Priest.',
    ),
  ]) {
    testWidgets('renders updated Pro description in $locale', (tester) async {
      final iap = _FakeIapService();
      final paywallBloc = PaywallBloc(
        iap,
        _ProPaymentRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(paywallBloc.close);
      addTearDown(iap.dispose);
      await _pumpPaywall(tester, paywallBloc, locale: Locale(locale));
      expect(
        tester.widget<Text>(find.byKey(PaywallKey.description)).data,
        expected,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'keeps both plan cards the same height when one price text is much longer',
    (tester) async {
      final iap = _FakeIapService(
        annualPriceDisplay: r'$1,999,999.00 billed once per year total',
      );
      final paywallBloc = PaywallBloc(
        iap,
        _ProPaymentRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(paywallBloc.close);
      addTearDown(iap.dispose);
      await _pumpPaywall(tester, paywallBloc);

      final monthlyHeight = tester
          .renderObject<RenderBox>(
            find.byKey(PaywallKey.planCard(StoreProductId.monthly.wireValue)),
          )
          .size
          .height;
      final annualHeight = tester
          .renderObject<RenderBox>(
            find.byKey(PaywallKey.planCard(StoreProductId.annual.wireValue)),
          )
          .size
          .height;

      expect(
        monthlyHeight,
        annualHeight,
        reason: 'plan cards must share height even when one price wraps',
      );
    },
  );
}

const _description =
    'Unlock deeper cosmic insights with advanced astrological calculations, '
    'daily horoscopes, and 8 questions a day to the Priest.';

const _product = IapProduct(
  productId: StoreProductId.monthly,
  title: 'Monthly',
  priceDisplay: r'$7.99',
  rawPrice: 7.99,
  currencyCode: 'USD',
);

Future<Future<PaywallResult?>> _pumpPaywall(
  WidgetTester tester,
  PaywallBloc paywallBloc, {
  Locale locale = const Locale('en'),
  PaywallTrigger trigger = PaywallTrigger.ordinary,
}) async {
  final purchaseResult = Completer<PaywallResult?>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/launcher',
    routes: [
      GoRoute(
        path: '/launcher',
        builder: (context, state) =>
            _PaywallLauncher(onResult: purchaseResult.complete),
      ),
      GoRoute(
        path: '/paywall',
        builder: (context, state) => BlocProvider.value(
          value: paywallBloc,
          child: PaywallScreen(trigger: trigger),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  paywallBloc.add(const PaywallEvent.productsRequested());
  await tester.pump();
  await tester.pump();
  return purchaseResult.future;
}

class _PaywallLauncher extends StatefulWidget {
  const _PaywallLauncher({required this.onResult});

  final ValueChanged<PaywallResult?> onResult;

  @override
  State<_PaywallLauncher> createState() => _PaywallLauncherState();
}

class _PaywallLauncherState extends State<_PaywallLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      widget.onResult(await context.push<PaywallResult>('/paywall'));
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

final class _FakeIapService implements IIapService {
  _FakeIapService({
    this.annualPriceDisplay = r'$79.99',
    this.annualRawPrice = 79.99,
  });

  final String annualPriceDisplay;
  final double annualRawPrice;
  final _purchaseController = StreamController<IapPurchase>.broadcast();

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<void> buy(IapProduct product) async {}

  @override
  Future<void> changeSubscription(IapProduct product) async {}

  void emitPurchase(IapPurchase purchase) => _purchaseController.add(purchase);

  Future<void> dispose() => _purchaseController.close();

  @override
  Future<List<IapProduct>> queryProducts() async => [
    _product,
    IapProduct(
      productId: StoreProductId.annual,
      title: 'Yearly',
      priceDisplay: annualPriceDisplay,
      rawPrice: annualRawPrice,
      currencyCode: 'USD',
    ),
  ];

  @override
  Future<List<IapPurchase>> restorePurchases() async => const [];

  @override
  Future<void> completePurchase(IapPurchase purchase) async {}
}

final class _ProPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async => const PaymentStateSnapshotEntity(
    entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
  );

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => verify(
    provider: provider,
    productRef: productRef,
    receiptData: receiptData,
  );

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() => verify(
    provider: StorePaymentProvider.google,
    productRef: StoreProductId.monthly,
    receiptData: 'unused',
  );
}
