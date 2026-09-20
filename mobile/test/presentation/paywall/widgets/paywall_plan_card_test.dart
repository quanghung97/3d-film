import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';
import 'package:lifelight/presentation/paywall/widgets/paywall_plan_card.dart';

void main() {
  testWidgets('localizes the annual plan copy', (tester) async {
    const productId = 'com.geniport.lifelight.annual';
    const product = IapProduct(
      productId: StoreProductId.annual,
      title: 'annual',
      priceDisplay: r'$89.99',
    );

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PaywallPlanCard(
              product: product,
              selected: false,
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(PaywallKey.planTitle(productId))).data,
      'Hàng năm',
    );
    expect(find.byKey(PaywallKey.trialDescription(productId)), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
