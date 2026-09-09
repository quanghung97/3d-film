import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/welcome/keys/welcome_key.dart';

/// First screen shown to a fresh, unauthenticated install at [Routes.welcome].
///
/// "Get started" navigates to [Routes.onboarding]. Returning users can tap
/// "Already have an account? Log in" to go straight to [Routes.login].
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.surface.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Assets.images.imageWelcomeHero.image(height: 220.h),
              SizedBox(height: AppSpacing.xxl),
              Text(
                l10n.welcomeTitle,
                style: AppTypography.of(context).title.display,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                l10n.welcomeSubtitle,
                style: AppTypography.of(context).body.secondary,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  key: WelcomeKey.getStartedButton,
                  label: l10n.welcomeGetStarted,
                  size: AppButtonSize.l,
                  onPressed: () => context.go(Routes.onboarding),
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              Text.rich(
                TextSpan(
                  text: '${l10n.welcomeAlreadyHaveAccount} ',
                  style: AppTypography.of(context).body.secondary,
                  children: [
                    TextSpan(
                      text: l10n.welcomeLogIn,
                      style: AppTypography.of(context).body.compact.copyWith(
                        color: context.appColors.action.link,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => context.go(Routes.login),
                    ),
                  ],
                ),
              ),
              //* Component Audit Section: debug-only entry to the
              //* design-system gallery; never shipped in a release build.
              if (kDebugMode)
                TextButton(
                  key: WelcomeKey.componentAuditButton,
                  onPressed: () => context.push(Routes.componentAudit),
                  child: const Text('Component Audit'),
                ),
              SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
