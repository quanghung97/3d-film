import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';
import 'package:lifelight/presentation/paywall/paywall_screen.dart';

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

  testWidgets('returns true after a successful purchase', (tester) async {
    final iap = _FakeIapService();
    final paywallBloc = PaywallBloc(iap);
    addTearDown(paywallBloc.close);
    addTearDown(iap.dispose);
    final purchaseResult = await _pumpPaywall(tester, paywallBloc);

    await tester.tap(find.byKey(PaywallKey.startTrialButton));
    await tester.pump();
    iap.emitPurchase(
      const IapPurchase(
        status: IapPurchaseStatus.purchased,
        productId: _productId,
      ),
    );
    await tester.pumpAndSettle();

    expect(await purchaseResult, isTrue);
  });

  testWidgets('shows a keyed error toast when a purchase fails', (
    tester,
  ) async {
    final iap = _FakeIapService();
    final paywallBloc = PaywallBloc(iap);
    addTearDown(paywallBloc.close);
    addTearDown(iap.dispose);
    await _pumpPaywall(tester, paywallBloc);

    await tester.tap(find.byKey(PaywallKey.startTrialButton));
    await tester.pump();
    iap.emitPurchase(
      const IapPurchase(status: IapPurchaseStatus.error, productId: _productId),
    );
    await tester.pump();

    expect(find.byKey(PaywallKey.failureToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}

const _productId = 'com.geniport.lifelight.monthly';

const _product = IapProduct(
  id: _productId,
  title: 'Monthly',
  priceDisplay: r'$9.99',
);

Future<Future<bool?>> _pumpPaywall(
  WidgetTester tester,
  PaywallBloc paywallBloc,
) async {
  final purchaseResult = Completer<bool?>();
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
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
                child: const PaywallScreen(),
              ),
            ),
          ],
        ),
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

  final ValueChanged<bool?> onResult;

  @override
  State<_PaywallLauncher> createState() => _PaywallLauncherState();
}

class _PaywallLauncherState extends State<_PaywallLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      widget.onResult(await context.push<bool>('/paywall'));
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

final class _FakeIapService implements IIapService {
  final _purchaseController = StreamController<IapPurchase>.broadcast();

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<void> buy(IapProduct product) async {}

  void emitPurchase(IapPurchase purchase) => _purchaseController.add(purchase);

  Future<void> dispose() => _purchaseController.close();

  @override
  Future<List<IapProduct>> queryProducts() async => const [_product];

  @override
  Future<void> restorePurchases() async {}
}
