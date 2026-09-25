import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/theme/app_theme.dart';

const _tabAKey = ValueKey<String>('tab-a');
const _tabBKey = ValueKey<String>('tab-b');

Widget _wrap(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) =>
      MaterialApp(theme: AppTheme.western, home: Scaffold(body: child)),
);

void main() {
  testWidgets('renders every tab label', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AppSegmentedTabs(
          items: const [
            AppSegmentedTabItem(label: 'Chronicle List', itemKey: _tabAKey),
            AppSegmentedTabItem(label: 'Time Wheel', itemKey: _tabBKey),
          ],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Chronicle List'), findsOneWidget);
    expect(find.text('Time Wheel'), findsOneWidget);
  });

  testWidgets('tapping an inactive tab reports its index', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      _wrap(
        AppSegmentedTabs(
          items: const [
            AppSegmentedTabItem(label: 'Chronicle List', itemKey: _tabAKey),
            AppSegmentedTabItem(label: 'Time Wheel', itemKey: _tabBKey),
          ],
          selectedIndex: 0,
          onChanged: (index) => tapped = index,
        ),
      ),
    );

    await tester.tap(find.byKey(_tabBKey));
    await tester.pump();

    expect(tapped, 1);
  });

  testWidgets('the active tab renders the ornate background', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        AppSegmentedTabs(
          items: const [
            AppSegmentedTabItem(label: 'Chronicle List', itemKey: _tabAKey),
            AppSegmentedTabItem(label: 'Time Wheel', itemKey: _tabBKey),
          ],
          selectedIndex: 1,
          onChanged: (_) {},
        ),
      ),
    );

    final activeFinder = find.byKey(_tabBKey);
    final inactiveFinder = find.byKey(_tabAKey);
    expect(
      find.descendant(of: activeFinder, matching: find.byType(Image)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: inactiveFinder, matching: find.byType(Image)),
      findsNothing,
    );
  });
}
