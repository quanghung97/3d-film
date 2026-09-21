import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/login/widgets/social_login_button.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// G-06 — forgot-PIN recovery: re-authenticate with the identity provider
/// (never a refresh-token call — see [JournalGateBloc] doc), then continue
/// to set-a-new-PIN once the re-authenticated identity is confirmed to match
/// the currently signed-in account.
class JournalPinForgotView extends StatelessWidget {
  const JournalPinForgotView({required this.state, super.key});

  final JournalGateReauth state;

  @override
  Widget build(BuildContext context) {
    final body = context.textTheme.body;
    final textColors = context.appColors.text;
    final isSubmitting = state.submitting;

    void dispatch(String provider) => context.read<JournalGateBloc>().add(
      JournalGateEvent.reauthRequested(provider),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: Assets.images.pinSetupBackground.image(fit: BoxFit.cover),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 16.h,
          left: 24.w,
          child: const AppBackButton(),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.journalResetPinTitle,
                  style: body.text1Intrinsic.copyWith(
                    color: textColors.base.white,
                  ),
                ),
                12.verticalSpace,
                Text(
                  l10n.journalResetPinDescription,
                  textAlign: TextAlign.center,
                  style: body.text4Intrinsic.copyWith(
                    color: textColors.base.white,
                  ),
                ),
                12.verticalSpace,
                Text(
                  l10n.journalResetPinWarning,
                  textAlign: TextAlign.center,
                  style: body.text4Intrinsic.copyWith(
                    color: context.appColors.status.error,
                  ),
                ),
                if (state.error != null) ...[
                  16.verticalSpace,
                  Text(
                    _errorMessage(state.error!),
                    key: NavJournalKey.reauthError,
                    textAlign: TextAlign.center,
                    style: body.text4Intrinsic.copyWith(
                      color: context.appColors.status.error,
                    ),
                  ),
                ],
                24.verticalSpace,
                if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                  SocialLoginButton(
                    key: NavJournalKey.reauthAppleButton,
                    label: l10n.loginContinueWithApple,
                    icon: Assets.icons.iconApple,
                    onPressed: isSubmitting
                        ? null
                        : () => dispatch(SocialAuthProvider.apple),
                  ),
                  16.verticalSpace,
                ],
                SocialLoginButton(
                  key: NavJournalKey.reauthGoogleButton,
                  label: l10n.loginContinueWithGoogle,
                  icon: Assets.icons.iconGoogle,
                  onPressed: isSubmitting
                      ? null
                      : () => dispatch(SocialAuthProvider.google),
                ),
                16.verticalSpace,
                SocialLoginButton(
                  key: NavJournalKey.reauthFacebookButton,
                  label: l10n.loginContinueWithFacebook,
                  icon: Assets.icons.iconAppFacebook,
                  onPressed: isSubmitting
                      ? null
                      : () => dispatch(SocialAuthProvider.facebook),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _errorMessage(String code) {
    if (code == 'account_mismatch') {
      return l10n.journalReauthAccountMismatchError;
    }
    return l10n.apiErrorGeneric;
  }
}
