import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_typography.dart';

void main() {
  testWidgets('normal face is IBM Plex Mono at every supported weight', (
    tester,
  ) async {
    late AppTypography typography;
    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            typography = context.textTheme;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final normal = typography.normal.text4;
    for (final style in [
      normal.regular,
      normal.medium,
      normal.semibold,
      normal.bold,
    ]) {
      expect(style.fontFamily, 'IBM Plex Mono');
      expect(style.fontSize, typography.body.text4.fontSize);
    }
    expect(typography.body.text4.fontNormal.fontFamily, 'IBM Plex Mono');
    expect(typography.body.text4Mono.fontFamily, 'IBM Plex Mono');
    expect(typography.body.text5Mono.fontFamily, 'IBM Plex Mono');
    expect(typography.body.text4.fontFamily, 'Lora');
    expect(identical(typography.normal, typography.normal), isTrue);
  });

  testWidgets('normal face follows the nearest updated theme', (tester) async {
    late AppTypography typography;
    Future<void> pump(Color color, double size) => tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: ThemeData(
            textTheme: TextTheme(
              bodyMedium: TextStyle(color: color, fontSize: size),
            ),
          ),
          home: Builder(
            builder: (context) {
              typography = context.textTheme;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    await pump(Colors.red, 14);
    final before = typography.normal;
    expect(before.compact.color, Colors.red);
    await pump(Colors.blue, 20);
    await tester.pumpAndSettle();
    expect(typography.normal.compact.color, Colors.blue);
    expect(typography.normal.compact.fontSize, 20);
    expect(identical(before, typography.normal), isFalse);
  });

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

  testWidgets('exposes semantic typography through context.textTheme', (
    tester,
  ) async {
    late AppTypography typography;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            typography = context.textTheme;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(typography.body.compact.fontWeight, FontWeight.w400);
  });

  testWidgets('provides body text 3 medium', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text3.medium;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 16.sp);
    expect(style.fontWeight, FontWeight.w500);
    expect(style.height, 1);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides body text 1 semibold', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text1.semibold;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 24.sp);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.height, 1);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides body text 5 regular', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text5;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 12.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 1);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides body text 6 regular (message bubble timestamps)', (
    tester,
  ) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text6;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 10.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 1.2743);
    expect(style.letterSpacing, 0);
  });

  testWidgets(
    'provides body text 4 caption (127.43% intrinsic, rectification step '
    'label)',
    (tester) async {
      late TextStyle style;

      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (context) {
              style = context.textTheme.normal.text4Caption;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(style.fontFamily, AppTokenFontFamilies.normal);
      expect(style.fontSize, 14.sp);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.height, 1.2743);
      expect(style.letterSpacing, 0);
    },
  );

  testWidgets('provides normal-face body text through context.textTheme', (
    tester,
  ) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.normal.text5;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.normal);
    expect(style.fontSize, 12.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 1);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides body text 4 regular', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    late TextStyle style;
    late TextStyle intrinsic;
    late TextStyle normal;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            final body = context.textTheme.body;
            style = body.text4;
            intrinsic = body.text4Intrinsic;
            normal = body.text4Normal140.fontNormal;

            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 14.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 1);
    expect(style.letterSpacing, 0);
    expect(intrinsic.height, closeTo(17.92 / 14, 0.001));
    expect(normal.height, closeTo(1.4, 0.001));
    expect(normal.fontFamily, 'IBM Plex Mono');

    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    expect(style.height, 1);
  });

  testWidgets('provides isolated comfortable body text 3 at 150%', (
    tester,
  ) async {
    late AppBodyTypography body;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            body = context.textTheme.body;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final style = body.text3Comfortable150;
    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 16.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 24 / 16);
    expect(style.letterSpacing, 0);
    expect(body.text3.height, 1);
    expect(body.text3Intrinsic.height, 20.48 / 16);
    expect(body.text3Normal140.height, 22.4 / 16);
    expect(body.text4Intrinsic.height, 17.92 / 14);
    expect(body.text2Intrinsic.height, 25.6 / 20);
  });

  testWidgets('provides intrinsic body text 3 regular', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text3Intrinsic;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 16.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 20.48 / 16);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides the regular display title used by welcome screens', (
    tester,
  ) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.title.displayRegular;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 32.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 40.96 / 32);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides intrinsic body text 4 regular', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text4Intrinsic;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 14.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 17.92 / 14);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides onboarding introduction body text', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text4OnboardingIntro;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, 'Cormorant Garamond');
    expect(style.fontSize, 14.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 16.954 / 14);
    expect(style.letterSpacing, 0);
  });

  // Flow G journal variants (docs/design/flow-g-journal-figma-audit.md §3.1).
  testWidgets('provides intrinsic body text 2 regular', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text2Intrinsic;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 20.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 25.6 / 20);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides intrinsic body text 5 regular at 128%', (tester) async {
    late TextStyle style;
    late TextStyle existing;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text5Intrinsic128;
            existing = context.textTheme.body.text5Intrinsic;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 12.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 15.36 / 12);
    expect(style.letterSpacing, 0);

    // The pre-existing 125% variant has eight consumers outside the journal;
    // the new 128% one must be additive, not a redefinition of it.
    expect(existing.height, 15 / 12);
    expect(style.height, isNot(existing.height));
  });

  testWidgets('provides Normal body text 4 at 140%', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text4Normal140.fontNormal;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.normal);
    expect(style.fontSize, 14.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 19.6 / 14);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides body text 3 at 140%', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text3Normal140.semibold;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.serif);
    expect(style.fontSize, 16.sp);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.height, 22.4 / 16);
    expect(style.letterSpacing, 0);
  });

  testWidgets('provides Normal body text 5 at 140%', (tester) async {
    late TextStyle style;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            style = context.textTheme.body.text5Normal140.fontNormal;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(style.fontFamily, AppTokenFontFamilies.normal);
    expect(style.fontSize, 12.sp);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 16.8 / 12);
    expect(style.letterSpacing, 0);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);
