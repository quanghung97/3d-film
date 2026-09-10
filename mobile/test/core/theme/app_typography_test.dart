import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_typography.dart';

void main() {
  testWidgets('every semantic text style resolves to the serif family', (
    tester,
  ) async {
    late AppTypography typography;
    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            typography = AppTypography.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final styles = <String, TextStyle>{
      'title.display': typography.title.display,
      'title.large': typography.title.large,
      'title.medium': typography.title.medium,
      'title.small': typography.title.small,
      'body.regular': typography.body.regular,
      'body.emphasis': typography.body.emphasis,
      'body.compact': typography.body.compact,
      'body.secondary': typography.body.secondary,
      'label.small': typography.label.small,
    };

    for (final entry in styles.entries) {
      expect(
        entry.value.fontFamily,
        AppTokenFontFamilies.serif,
        reason: '${entry.key} should use the serif family',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('weight override extensions preserve the serif family', (
    tester,
  ) async {
    late AppTypography typography;
    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            typography = AppTypography.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final medium = typography.body.compact.medium;
    expect(medium.fontFamily, AppTokenFontFamilies.serif);
    expect(medium.fontWeight, FontWeight.w500);

    final semibold = typography.body.compact.semibold;
    expect(semibold.fontFamily, AppTokenFontFamilies.serif);
    expect(semibold.fontWeight, FontWeight.w600);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: child),
  ),
);
