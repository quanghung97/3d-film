import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_selection_toolbar.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';

const _askKey = ValueKey<String>('toolbar-ask');
const _copyKey = ValueKey<String>('toolbar-copy');
const _toolbarKey = ValueKey<String>('toolbar');

void main() {
  testWidgets('shows each action as a labelled button', (tester) async {
    await _pump(tester, onAsk: () {}, onCopy: () {});

    expect(
      tester.getSemantics(find.byKey(_askKey)),
      matchesSemantics(
        label: 'Ask the Priest',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.byKey(_copyKey)),
      matchesSemantics(label: 'Copy', isButton: true, hasTapAction: true),
    );
    // Side by side, in the order given.
    expect(
      tester.getCenter(find.byKey(_askKey)).dx,
      lessThan(tester.getCenter(find.byKey(_copyKey)).dx),
    );
  });

  testWidgets('runs the tapped action only', (tester) async {
    final tapped = <String>[];
    await _pump(
      tester,
      onAsk: () => tapped.add('ask'),
      onCopy: () => tapped.add('copy'),
    );

    await tester.tap(find.byKey(_copyKey));
    await tester.pump();

    expect(tapped, ['copy']);
  });

  testWidgets('lights up the action under the finger', (tester) async {
    await _pump(tester, onAsk: () {}, onCopy: () {});
    final unactive = tester.element(find.byKey(_askKey)).appColors.bg.unactive;

    expect(_fill(tester, _askKey), isNull);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_askKey)),
    );
    await tester.pump();
    expect(_fill(tester, _askKey), unactive);
    expect(_fill(tester, _copyKey), isNull);

    await gesture.up();
    await tester.pump();
    expect(_fill(tester, _askKey), isNull);
  });

  testWidgets('fits longer localized labels without overflowing', (
    tester,
  ) async {
    await _pump(
      tester,
      onAsk: () {},
      onCopy: () {},
      askLabel: 'Hỏi The Priest về đoạn này',
      copyLabel: 'Sao chép',
    );

    expect(tester.takeException(), isNull);
  });

  for (final (ask, copy) in [
    ('Ask the Priest', 'Copy'),
    ('Hỏi The Priest', 'Sao chép'),
  ]) {
    testWidgets('predicts its own width for "$ask" / "$copy"', (tester) async {
      tester.view
        ..physicalSize = const Size(390 * 3, 844 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        onAsk: () {},
        onCopy: () {},
        askLabel: ask,
        copyLabel: copy,
      );

      final context = tester.element(find.byKey(_toolbarKey));
      final predicted = AppSelectionToolbar.widthOf(context, [
        AppSelectionToolbarAction(label: ask, onPressed: () {}),
        AppSelectionToolbarAction(label: copy, onPressed: () {}),
      ]);

      expect(tester.getSize(find.byKey(_toolbarKey)).width, predicted);
    });
  }
}

Color? _fill(WidgetTester tester, Key key) {
  final decoration = tester.widget<Container>(find.byKey(key)).decoration;
  return (decoration as BoxDecoration?)?.color;
}

Future<void> _pump(
  WidgetTester tester, {
  required VoidCallback onAsk,
  required VoidCallback onCopy,
  String askLabel = 'Ask the Priest',
  String copyLabel = 'Copy',
}) async {
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.vedic,
        home: Scaffold(
          body: Center(
            child: AppSelectionToolbar(
              key: _toolbarKey,
              actions: [
                AppSelectionToolbarAction(
                  label: askLabel,
                  onPressed: onAsk,
                  actionKey: _askKey,
                ),
                AppSelectionToolbarAction(
                  label: copyLabel,
                  onPressed: onCopy,
                  actionKey: _copyKey,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
