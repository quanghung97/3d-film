import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/rectification/intro/widgets/rectification_intro_content.dart';
import 'package:astara/presentation/rectification/intro/widgets/rectification_intro_promo_box.dart';
import 'package:astara/presentation/rectification/keys/rectification_key.dart';

/// Screen E1 of the rectification flow: explains what birth-time
/// rectification is and lets the user start the screening step (Figma
/// `2174:24758`). The theme only changes the illustration asset via
/// `context.appThemeAssets`.
class RectificationIntroScreen extends StatelessWidget {
  const RectificationIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      key: RectificationKey.introScreen,
      title: l10n.rectificationScreenTitle,
      // Figma `2174:24788` is Lora 500/20 at line height 25.6, not
      // `AppScaffold`'s 24sp default.
      titleTextStyle: context.textTheme.body.text2Intrinsic.medium.copyWith(
        color: context.appColors.text.base.white,
      ),
      paddingAll: EdgeInsets.zero,
      paddingAppBar: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      showGlowSpot: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: Assets.images.rectification.rectificationDecorationGate
                .image(fit: BoxFit.fitWidth),
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                SizedBox(height: AppSpacing.md),
                //* Intro Content Section: illustration over the two
                //* explanatory paragraphs (Figma `2174:24789`).
                const Expanded(
                  child: SingleChildScrollView(
                    child: RectificationIntroContent(),
                  ),
                ),
                //* Bottom CTA Section: Start, then the first-session-free
                //* caption (Figma `2174:24795`).
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xl),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: AppButton(
                          buttonKey: RectificationKey.introStartButton,
                          label: l10n.rectificationIntroStartButton,
                          size: AppButtonSize.l,
                          onPressed: () => context.pushReplacement(
                            Routes.rectificationScreening,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.md),
                      RectificationIntroPromoBox(
                        key: RectificationKey.introPromoBox,
                        text: l10n.rectificationIntroPromoFirstFree,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
