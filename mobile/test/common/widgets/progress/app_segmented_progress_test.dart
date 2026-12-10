import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/keys/app_segmented_progress_key.dart';
import 'package:astara/common/widgets/progress/app_segmented_progress.dart';
import 'package:astara/core/theme/app_theme.dart';

void main() {
  testWidgets(
    'onboarding progress uses compact gaps and only highlights the current step',
    (tester) async {
      int? tapped;
      await tester.pumpWidget(
        _harness(
          AppSegmentedProgress(
            total: 8,
            current: 7,
            completedSegments: const {0, 1, 2, 3, 4, 5},
            onSegmentTap: (index) => tapped = index,
            monochrome: true,
          ),
        ),
      );
      final first = find.byKey(AppSegmentedProgressKey.segmentVisual(0));
      final second = find.byKey(AppSegmentedProgressKey.segmentVisual(1));
      final surface = find.byKey(AppSegmentedProgressKey.progress);
      expect(
        tester.getRect(second).left - tester.getRect(first).right,
        closeTo(tester.element(first).w(2), 0.01),
      );
      expect(tester.getRect(first).bottom, tester.getRect(surface).bottom);
      expect(_opacityOf(tester, 0), 0.4);
      expect(_opacityOf(tester, 6), 1);
      await tester.tap(find.byKey(AppSegmentedProgressKey.segment(1)));
      expect(tapped, 1);
    },
  );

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
    expect(_opacityOf(tester, 2), 0.28);
    expect(tester.takeException(), isNull);
  });

  testWidgets('current at 1 activates only the first segment', (tester) async {
    await tester.pumpWidget(
      _harness(const AppSegmentedProgress(total: 3, current: 1)),
    );
    await tester.pumpAndSettle();

    expect(_opacityOf(tester, 0), 1.0);
    expect(_opacityOf(tester, 1), 0.28);
    expect(_opacityOf(tester, 2), 0.28);
  });

  testWidgets('clamps a current below range to no active segments', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const AppSegmentedProgress(total: 3, current: 0)),
    );
    await tester.pumpAndSettle();

    expect(_opacityOf(tester, 0), 0.28);
    expect(_opacityOf(tester, 1), 0.28);
    expect(_opacityOf(tester, 2), 0.28);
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

  testWidgets(
    'fills its available width and distinguishes current, saved, and unreached segments',
    (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppSegmentedProgress(
            total: 3,
            current: 2,
            completedSegments: {0},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final first = tester.getRect(
        find.byKey(AppSegmentedProgressKey.segmentVisual(0)),
      );
      final last = tester.getRect(
        find.byKey(AppSegmentedProgressKey.segmentVisual(2)),
      );
      final progress = tester.getRect(
        find.byKey(AppSegmentedProgressKey.progress),
      );
      expect(first.left, progress.left);
      expect(last.right, progress.right);
      expect(_opacityOf(tester, 0), 0.55);
      expect(_opacityOf(tester, 1), 1.0);
      expect(_opacityOf(tester, 2), 0.18);
    },
  );

  testWidgets('only lets the current and saved segments receive taps', (
    tester,
  ) async {
    final tapped = <int>[];
    await tester.pumpWidget(
      _harness(
        AppSegmentedProgress(
          total: 4,
          current: 3,
          completedSegments: const {0, 1},
          onSegmentTap: tapped.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(AppSegmentedProgressKey.progress)).height,
      greaterThan(
        tester
            .getSize(find.byKey(AppSegmentedProgressKey.segmentVisual(0)))
            .height,
      ),
    );
    tester
        .widget<GestureDetector>(find.byKey(AppSegmentedProgressKey.segment(0)))
        .onTap!();
    tester
        .widget<GestureDetector>(find.byKey(AppSegmentedProgressKey.segment(1)))
        .onTap!();
    tester
        .widget<GestureDetector>(find.byKey(AppSegmentedProgressKey.segment(2)))
        .onTap!();
    expect(
      tester
          .widget<GestureDetector>(
            find.byKey(AppSegmentedProgressKey.segment(3)),
          )
          .onTap,
      isNull,
    );

    expect(tapped, [0, 1, 2]);
  });
}

double _opacityOf(WidgetTester tester, int index) => tester
    .widget<Opacity>(find.byKey(AppSegmentedProgressKey.segmentVisual(index)))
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
