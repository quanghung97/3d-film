import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/common/widgets/keys/app_chip_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders the label', (tester) async {
    await tester.pumpWidget(
      _harness(const AppChip(label: 'Sao Hỏa', selected: false)),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(AppChipKey.label)).data, 'Sao Hỏa');
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders default and selected without exception', (
    tester,
  ) async {
    for (final selected in [false, true]) {
      await tester.pumpWidget(
        _harness(AppChip(label: 'Chip', selected: selected)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppChipKey.chip), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(
        AppChip(label: 'Chip', selected: false, onTap: () => taps++),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppChipKey.chip));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) =>
      MaterialApp(theme: AppTheme.light, home: Scaffold(body: child)),
);
