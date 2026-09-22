import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/intro/widgets/rectification_intro_paragraph.dart';
import 'package:lifelight/presentation/rectification/intro/widgets/rectification_intro_promo_box.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Scrollable content for the rectification intro screen.
class RectificationIntroContent extends StatelessWidget {
  const RectificationIntroContent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        55.verticalSpace,
        SizedBox(
          height: 232.h,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: context.appThemeAssets.rectificationIntroIllustration
                  .image(
                    key: RectificationKey.introIllustration,
                    fit: BoxFit.contain,
                  ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: [
              RectificationIntroParagraph(
                textKey: RectificationKey.introParagraph1,
                text: l10n.rectificationIntroParagraph1,
                highlight: 'Life map',
              ),
              SizedBox(height: AppSpacing.lg),
              RectificationIntroParagraph(
                textKey: RectificationKey.introParagraph2,
                text: l10n.rectificationIntroParagraph2,
                highlight: 'Rectification',
              ),
              SizedBox(height: AppSpacing.lg),
              RectificationIntroPromoBox(
                key: RectificationKey.introPromoBox,
                text: l10n.rectificationIntroPromoFirstFree,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
