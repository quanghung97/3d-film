import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  test('Ask composer preserves its unbound Figma fills', () {
    expect(AppColors.conversationComposerFieldFill, const Color(0xFF1D1F20));
    expect(AppColors.conversationComposerPlaceholder, const Color(0xFF8E8E93));
  });

  test('carousel overlay border preserves Figma binding 798:6666', () {
    for (final theme in [AppTheme.western, AppTheme.vedic]) {
      final colors = theme.extension<AppColors>()!;
      expect(colors.border.onOverlay, const Color(0x33FFFFFF));
      expect(colors.border.copyWith().onOverlay, colors.border.onOverlay);
      expect(
        colors.border.lerp(colors.border, 0.5).onOverlay,
        colors.border.onOverlay,
      );
    }
  });

  test('life-cycle status text preserves Figma binding 2296:18731', () {
    expect(AppColors.lifeCycleStatusText, const Color(0xFFF7DE92));
  });

  test('exposes the Terms and Privacy brand gradient', () {
    expect(AppColors.termsPrivacyGradient.colors, const [
      Color(0xFFA5734A),
      Color(0xFFE0B177),
    ]);
  });

  testWidgets('exposes the scaffold background color', (tester) async {
    late Color scaffoldColor;

    await tester.pumpWidget(
      Theme(
        data: AppTheme.vedic,
        child: Builder(
          builder: (context) {
            scaffoldColor = context.appColors.bg.scaffold;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(scaffoldColor, const Color(0xFF0B0B0E));
  });

  testWidgets('exposes base white text colors', (tester) async {
    late AppTextColors textColors;

    await tester.pumpWidget(
      Theme(
        data: AppTheme.vedic,
        child: Builder(
          builder: (context) {
            textColors = context.appColors.text;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(textColors.base.white, const Color(0xFFFFFFFF));
    expect(textColors.base.whiteSecondary, const Color(0xCCFFFFFF));
  });

  testWidgets('exposes unactive background and yellow primary text colors', (
    tester,
  ) async {
    late AppColors colors;

    await tester.pumpWidget(
      Theme(
        data: AppTheme.vedic,
        child: Builder(
          builder: (context) {
            colors = context.appColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(colors.bg.unactive, const Color(0x0FFFFFFF));
    expect(colors.text.yellow.primary, const Color(0xFFF4DFBA));
  });
}
