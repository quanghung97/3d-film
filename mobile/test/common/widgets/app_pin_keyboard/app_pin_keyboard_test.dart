import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_pin_keyboard/app_pin_keyboard.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  const deleteKey = ValueKey<String>('test.pinKeyboard.delete');
  const digitOneKey = ValueKey<String>('test.pinKeyboard.digit.1');

  testWidgets('key height is 54 and row gap is 12 (audit §4.2)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        AppPinKeyboard(
          onNumberPressed: (_) {},
          onDeletePressed: () {},
          numberKeys: const {1: digitOneKey},
          deleteKey: deleteKey,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final keySizedBox = tester.widget<SizedBox>(
      find
          .descendant(
            of: find.byKey(digitOneKey),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(keySizedBox.height, 54.h);

    final rowGaps = tester
        .widgetList<SizedBox>(find.byType(SizedBox))
        .where((box) => box.height != null && box.width == null)
        .map((box) => box.height)
        .toSet();
    expect(rowGaps, contains(12.h));
    expect(rowGaps, isNot(contains(14.h)));
  });

  testWidgets('defaults to the @0.04 fill and supports an @0.06 variant', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        AppPinKeyboard(
          onNumberPressed: (_) {},
          onDeletePressed: () {},
          numberKeys: const {1: digitOneKey},
          deleteKey: deleteKey,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final defaultMaterial = tester.widget<Material>(
      find.descendant(
        of: find.byKey(digitOneKey),
        matching: find.byType(Material),
      ),
    );
    expect(defaultMaterial.color, const Color(0x0AFFFFFF));

    await tester.pumpWidget(
      _harness(
        AppPinKeyboard(
          onNumberPressed: (_) {},
          onDeletePressed: () {},
          numberKeys: const {1: digitOneKey},
          deleteKey: deleteKey,
          fill: AppPinKeyboardFill.elevated,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final elevatedMaterial = tester.widget<Material>(
      find.descendant(
        of: find.byKey(digitOneKey),
        matching: find.byType(Material),
      ),
    );
    expect(elevatedMaterial.color, const Color(0x0FFFFFFF));
  });

  testWidgets('renders the exported SVG delete glyph, not Icons.backspace', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        AppPinKeyboard(
          onNumberPressed: (_) {},
          onDeletePressed: () {},
          numberKeys: const {1: digitOneKey},
          deleteKey: deleteKey,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(deleteKey),
        matching: find.byType(SvgPicture),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(deleteKey),
        matching: find.byIcon(Icons.backspace_outlined),
      ),
      findsNothing,
    );
  });

  testWidgets('taps the correct digit and delete callbacks', (tester) async {
    var lastDigit = -1;
    var deletePressed = false;
    await tester.pumpWidget(
      _harness(
        AppPinKeyboard(
          onNumberPressed: (digit) => lastDigit = digit,
          onDeletePressed: () => deletePressed = true,
          numberKeys: const {1: digitOneKey},
          deleteKey: deleteKey,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(digitOneKey));
    await tester.pumpAndSettle();
    expect(lastDigit, 1);

    await tester.tap(find.byKey(deleteKey));
    await tester.pumpAndSettle();
    expect(deletePressed, isTrue);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);
