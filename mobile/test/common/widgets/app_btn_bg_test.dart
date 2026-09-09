import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_btn_bg.dart';
import 'package:lifelight/common/widgets/keys/app_btn_bg_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders at an arbitrary size without exception', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const SizedBox(width: 358, height: 76, child: AppBtnBg())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppBtnBgKey.background), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) =>
      MaterialApp(theme: AppTheme.light, home: Scaffold(body: child)),
);
