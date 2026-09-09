import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  for (final active in [false, true]) {
    testWidgets('renders with active=$active without exception', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          SizedBox(width: 358, height: 110, child: AppDialogBg(active: active)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppDialogBgKey.frame), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('active and inactive render different assets', (tester) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 358,
          height: 110,
          child: AppDialogBg(active: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final activeAsset = _assetName(tester);

    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 358,
          height: 110,
          child: AppDialogBg(active: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final inactiveAsset = _assetName(tester);

    expect(activeAsset, isNot(inactiveAsset));
    expect(tester.takeException(), isNull);
  });

  testWidgets('lays out at the size its parent gives it', (tester) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 300,
          height: 90,
          child: AppDialogBg(active: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final size = tester.getSize(find.byKey(AppDialogBgKey.frame));
    expect(size.width, 300);
    expect(size.height, 90);
    expect(tester.takeException(), isNull);
  });
}

String _assetName(WidgetTester tester) =>
    tester.widget<Widget>(find.byKey(AppDialogBgKey.frame)).toString();

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: Center(child: child)),
  ),
);
