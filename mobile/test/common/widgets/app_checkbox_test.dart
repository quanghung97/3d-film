import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_checkbox.dart';
import 'package:lifelight/common/widgets/keys/app_checkbox_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders off without exception', (tester) async {
    await tester.pumpWidget(
      _harness(AppCheckbox(value: false, onChanged: (_) {})),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppCheckboxKey.checkbox), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders on without exception', (tester) async {
    await tester.pumpWidget(
      _harness(AppCheckbox(value: true, onChanged: (_) {})),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppCheckboxKey.checkbox), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping while off invokes onChanged with true', (tester) async {
    bool? changedTo;
    await tester.pumpWidget(
      _harness(
        AppCheckbox(value: false, onChanged: (value) => changedTo = value),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppCheckboxKey.checkbox));
    await tester.pumpAndSettle();

    expect(changedTo, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping while on invokes onChanged with false', (tester) async {
    bool? changedTo;
    await tester.pumpWidget(
      _harness(
        AppCheckbox(value: true, onChanged: (value) => changedTo = value),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppCheckboxKey.checkbox));
    await tester.pumpAndSettle();

    expect(changedTo, isFalse);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);
