import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E1 of the rectification flow: explains what birth-time
/// rectification is and lets the user start the screening step (Figma
/// `260:1168` western, `658:5364` vedic — identical layout/tokens, the theme
/// only changes the illustration asset via `context.appThemeAssets`).
class RectificationIntroScreen extends StatelessWidget {
  const RectificationIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return AppScaffold(
      key: RectificationKey.introScreen,
      title: l10n.rectificationScreenTitle,
      body: Column(
        children: [
          SizedBox(height: AppSpacing.md),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  //* Illustration Section: theme-specific rectification
                  //* artwork resolved through AppThemeAssets (Figma
                  //* `297:1289` western, `676:10062` vedic).
                  SizedBox(
                    height: 266.h,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: context
                            .appThemeAssets
                            .rectificationIntroIllustration
                            .image(
                              key: RectificationKey.introIllustration,
                              fit: BoxFit.contain,
                            ),
                      ),
                    ),
                  ),
                  //* Intro Copy Section: two explainer paragraphs with a
                  //* highlighted run each, plus the first-session-free
                  //* promo box (Figma `260:1336`).
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Column(
                      children: [
                        Text.rich(
                          _highlightedParagraph(
                            text: l10n.rectificationIntroParagraph1,
                            highlight: 'Life map',
                            baseStyle: body.text3Intrinsic.medium.copyWith(
                              color: colors.text.base.white,
                            ),
                            highlightStyle: body.text3Intrinsic.medium.copyWith(
                              color: colors.text.yellow.primary,
                            ),
                          ),
                          key: RectificationKey.introParagraph1,
                        ),
                        SizedBox(height: AppSpacing.lg),
                        Text.rich(
                          _highlightedParagraph(
                            text: l10n.rectificationIntroParagraph2,
                            highlight: 'Rectification',
                            baseStyle: body.text3Intrinsic.medium.copyWith(
                              color: colors.text.base.white,
                            ),
                            highlightStyle: body.text3Intrinsic.medium.copyWith(
                              color: colors.text.yellow.primary,
                            ),
                          ),
                          key: RectificationKey.introParagraph2,
                        ),
                        SizedBox(height: AppSpacing.lg),
                        _PromoBox(
                          key: RectificationKey.introPromoBox,
                          text: l10n.rectificationIntroPromoFirstFree,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          //* Bottom CTA Section: primary Start button, pushes Screen E2
          //* (Task 3).
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.xl),
            child: AppButton(
              buttonKey: RectificationKey.introStartButton,
              label: l10n.rectificationIntroStartButton,
              onPressed: () => context.push(Routes.rectificationScreening),
            ),
          ),
        ],
      ),
    );
  }
}

/// Splits [text] into a small run tree so [highlight] renders in
/// [highlightStyle] while the rest keeps [baseStyle] — Figma's
/// `styleOverrideTable` marks this phrase with a different bound colour
/// inside an otherwise single-style paragraph.
TextSpan _highlightedParagraph({
  required String text,
  required String highlight,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  final index = text.indexOf(highlight);
  if (index < 0) return TextSpan(text: text, style: baseStyle);

  return TextSpan(
    children: [
      TextSpan(text: text.substring(0, index), style: baseStyle),
      TextSpan(text: highlight, style: highlightStyle),
      TextSpan(
        text: text.substring(index + highlight.length),
        style: baseStyle,
      ),
    ],
  );
}

/// The "first rectification is free" promo strip (Figma `260:1339`).
class _PromoBox extends StatelessWidget {
  const _PromoBox({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.overlay,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(
          color: const Color(0xFFE5C185).withValues(alpha: 0.15),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Assets.icons.iconRectificationPromo.svg(width: 16.r, height: 16.r),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: context.textTheme.body.text4Medium.copyWith(
                  color: colors.text.yellow.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
