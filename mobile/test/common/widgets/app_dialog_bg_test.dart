import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/keys/app_card_bg_key.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  for (final isLighter in [false, true]) {
    testWidgets(
      'renders with ${isLighter ? 'lighter' : 'normal'} state without exception',
      (tester) async {
        await tester.pumpWidget(
          _harness(
            SizedBox(
              width: 358,
              height: 110,
              child: AppDialogBg(isLighter: isLighter),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AppDialogBgKey.frame), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('normal and lighter render their matching assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 358,
          height: 110,
          child: AppDialogBg(isLighter: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final lighterAsset = _assetName(tester, AppDialogBgKey.frame);

    await tester.pumpWidget(
      _harness(const SizedBox(width: 358, height: 110, child: AppDialogBg())),
    );
    await tester.pumpAndSettle();
    final normalAsset = _assetName(tester, AppDialogBgKey.frame);

    expect(lighterAsset, contains('image_dialog_bg_lighter.svg'));
    expect(normalAsset, contains('image_dialog_bg_default.svg'));
    expect(lighterAsset, isNot(normalAsset));
    expect(tester.takeException(), isNull);
  });

  testWidgets('lays out at the size its parent gives it', (tester) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 300,
          height: 90,
          child: AppDialogBg(isLighter: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final size = tester.getSize(find.byKey(AppDialogBgKey.frame));
    expect(size.width, 300);
    expect(size.height, 90);
    expect(tester.takeException(), isNull);
  });

  for (final isActive in [false, true]) {
    testWidgets(
      'renders with ${isActive ? 'active' : 'deactive'} state without exception',
      (tester) async {
        await tester.pumpWidget(
          _harness(
            SizedBox(
              width: 358,
              height: 80,
              child: AppCardBg(isActive: isActive),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AppCardBgKey.frame), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('active and deactive render their matching assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 358,
          height: 80,
          child: AppCardBg(isActive: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final activeAsset = _assetName(tester, AppCardBgKey.frame);

    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 358,
          height: 80,
          child: AppCardBg(isActive: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final deactiveAsset = _assetName(tester, AppCardBgKey.frame);

    expect(activeAsset, contains('image_card_active.svg'));
    expect(deactiveAsset, contains('image_card_deactive.svg'));
    expect(activeAsset, isNot(deactiveAsset));
    expect(tester.takeException(), isNull);
  });
}

String _assetName(WidgetTester tester, Key key) =>
    tester.widget<Widget>(find.byKey(key)).toString();

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: Center(child: child)),
  ),
);
