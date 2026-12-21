import 'package:astara/common/widgets/app_debug_log_button.dart';
import 'package:astara/common/widgets/keys/app_debug_log_button_key.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders nothing when the inspector is disabled', (tester) async {
    await tester.pumpWidget(
      _harness(AppDebugLogButton(enabled: false, onPressed: () {})),
    );

    expect(find.byKey(AppDebugLogButtonKey.button), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the inspector when tapped', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      _harness(AppDebugLogButton(enabled: true, onPressed: () => opened++)),
    );

    final button = find.byKey(AppDebugLogButtonKey.button);
    expect(button, findsOneWidget);
    await tester.tap(button);

    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('snaps to the nearest horizontal edge after a drag', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(AppDebugLogButton(enabled: true, onPressed: () {})),
    );
    final button = find.byKey(AppDebugLogButtonKey.button);
    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;

    await tester.drag(button, Offset(-screenWidth * 0.75, -100));
    await tester.pump();

    expect(tester.getTopLeft(button).dx, 0);
    expect(tester.getTopRight(button).dx, lessThan(screenWidth / 2));
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget button) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: Stack(children: [const SizedBox.expand(), button])),
  ),
);
