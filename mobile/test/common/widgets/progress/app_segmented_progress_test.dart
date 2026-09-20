import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_segmented_progress_key.dart';
import 'package:lifelight/common/widgets/progress/app_segmented_progress.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders one segment per total, no more, no less', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const AppSegmentedProgress(total: 3, current: 1)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppSegmentedProgressKey.segment(0)), findsOneWidget);
    expect(find.byKey(AppSegmentedProgressKey.segment(1)), findsOneWidget);
    expect(find.byKey(AppSegmentedProgressKey.segment(2)), findsOneWidget);
    expect(find.byKey(AppSegmentedProgressKey.segment(3)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('segments before current are active, the rest are inactive', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const AppSegmentedProgress(total: 3, current: 2)),
    );
    await tester.pumpAndSettle();

    expect(_opacityOf(tester, 0), 1.0);
    expect(_opacityOf(tester, 1), 1.0);
    expect(_opacityOf(tester, 2), 0.4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('current at 1 activates only the first segment', (tester) async {
    await tester.pumpWidget(
      _harness(const AppSegmentedProgress(total: 3, current: 1)),
    );
    await tester.pumpAndSettle();

    expect(_opacityOf(tester, 0), 1.0);
    expect(_opacityOf(tester, 1), 0.4);
    expect(_opacityOf(tester, 2), 0.4);
  });

  testWidgets('clamps a current below range to no active segments', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const AppSegmentedProgress(total: 3, current: 0)),
    );
    await tester.pumpAndSettle();

    expect(_opacityOf(tester, 0), 0.4);
    expect(_opacityOf(tester, 1), 0.4);
    expect(_opacityOf(tester, 2), 0.4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clamps a current above range to all active segments', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const AppSegmentedProgress(total: 3, current: 99)),
    );
    await tester.pumpAndSettle();

    expect(_opacityOf(tester, 0), 1.0);
    expect(_opacityOf(tester, 1), 1.0);
    expect(_opacityOf(tester, 2), 1.0);
    expect(tester.takeException(), isNull);
  });
}

double _opacityOf(WidgetTester tester, int index) => tester
    .widget<Opacity>(find.byKey(AppSegmentedProgressKey.segment(index)))
    .opacity;

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);
