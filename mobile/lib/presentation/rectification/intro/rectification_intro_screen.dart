import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/intro/widgets/rectification_intro_content.dart';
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

    return AppScaffold(
      key: RectificationKey.introScreen,
      title: l10n.rectificationScreenTitle,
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
                const Expanded(
                  child: SingleChildScrollView(
                    child: RectificationIntroContent(),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: AppButton(
                    buttonKey: RectificationKey.introStartButton,
                    label: l10n.rectificationIntroStartButton,
                    onPressed: () =>
                        context.push(Routes.rectificationScreening),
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
