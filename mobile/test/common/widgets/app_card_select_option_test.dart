import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_card_select_option.dart';
import 'package:lifelight/common/widgets/keys/app_card_select_option_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders the label', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppCardSelectOption(label: 'Know exactly', selected: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppCardSelectOptionKey.label)).data,
      'Know exactly',
    );
    expect(tester.takeException(), isNull);
  });

  for (final selected in [false, true]) {
    testWidgets('renders selected=$selected without exception', (tester) async {
      await tester.pumpWidget(
        _harness(
          AppCardSelectOption(label: 'Know exactly', selected: selected),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppCardSelectOptionKey.option), findsOneWidget);
      expect(find.byKey(AppCardSelectOptionKey.indicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows a trailing icon only when asked', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppCardSelectOption(
          label: 'Know exactly',
          selected: false,
          showTrailingIcon: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppCardSelectOptionKey.trailingIcon), findsOneWidget);

    await tester.pumpWidget(
      _harness(
        const AppCardSelectOption(label: 'Know exactly', selected: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppCardSelectOptionKey.trailingIcon), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(
        AppCardSelectOption(
          label: 'Know exactly',
          selected: false,
          onTap: () => taps++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppCardSelectOptionKey.option));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes its selected state to accessibility', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _harness(
        const AppCardSelectOption(label: 'Know exactly', selected: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.byKey(AppCardSelectOptionKey.option)),
      matchesSemantics(isSelected: true, hasSelectedState: true),
    );
    handle.dispose();
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);
