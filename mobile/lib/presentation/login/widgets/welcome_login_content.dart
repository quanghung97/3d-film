import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/login/keys/login_keys.dart';
import 'package:astara/presentation/login/widgets/welcome_social_button.dart';

/// Welcome artwork, introduction and social actions for the login screen.
class WelcomeLoginContent extends StatelessWidget {
  const WelcomeLoginContent({
    required this.isLoading,
    required this.onSignIn,
    super.key,
  });

  final bool isLoading;
  final ValueChanged<SocialAuthProvider> onSignIn;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: LoginKey.content,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //* Welcome artwork Section: Show the journey illustration.
              Assets.images.imageWelcomeHero.image(
                key: LoginKey.welcomeHero,
                height: 364.4.h,
                fit: BoxFit.contain,
              ),
              16.verticalSpace,
              //* Welcome message Section: Introduce the journey.
              Text(
                l10n.welcomeGivingJourneyTitle,
                key: LoginKey.welcomeTitle,
                textAlign: TextAlign.center,
                style: AppTypography.of(context).title.displayRegular.copyWith(
                  color: context.appColors.text.onOverlay,
                ),
              ),
              16.verticalSpace,
              Text.rich(
                TextSpan(
                  text: '${l10n.loginWelcomeSubtitle}\n',
                  children: [
                    TextSpan(
                      text: l10n.loginWelcomeSubtitleEmphasis,
                      style: context.textTheme.body.text4Intrinsic.semibold
                          .copyWith(
                            color: context.appColors.text.onOverlaySecondary,
                          ),
                    ),
                  ],
                ),
                key: LoginKey.welcomeSubtitle,
                textAlign: TextAlign.center,
                style: context.textTheme.body.text4Intrinsic.copyWith(
                  color: context.appColors.text.onOverlaySecondary,
                ),
              ),
              16.verticalSpace,
              //* Social sign-in Section: Offer the available providers.
              if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                WelcomeSocialButton(
                  label: l10n.loginSignUpWithApple,
                  buttonKey: LoginKey.appleButton,
                  icon: Assets.icons.iconApple,
                  onPressed: isLoading
                      ? null
                      : () => onSignIn(SocialAuthProvider.apple),
                ),
                10.verticalSpace,
              ],
              WelcomeSocialButton(
                label: l10n.loginSignUpWithGoogle,
                buttonKey: LoginKey.googleButton,
                icon: Assets.icons.iconGoogle,
                onPressed: isLoading
                    ? null
                    : () => onSignIn(SocialAuthProvider.google),
              ),
              10.verticalSpace,
              WelcomeSocialButton(
                label: l10n.loginSignUpWithFacebook,
                buttonKey: LoginKey.facebookButton,
                icon: Assets.icons.iconWelcomeFacebook,
                onPressed: isLoading
                    ? null
                    : () => onSignIn(SocialAuthProvider.facebook),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
