import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/login/widgets/social_login_button.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Login presentation backed by the PIN flow, without mutating the auth session.
class JournalPinReauthScreen extends StatelessWidget {
  const JournalPinReauthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<JournalGateBloc, JournalGateState>(
      listener: (context, state) {
        if (state is JournalGateNeedSetPin && state.isReset) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.pop();
          });
        }

        if (state.isSubmitting) {
          AppLoading.show();
        } else {
          AppLoading.dismiss(context);
          if (state.hasError) {
            final error = state.error!;
            AppToast.show(
              message: error.meta['reason'] == 'account_mismatch'
                  ? l10n.journalReauthAccountMismatchError
                  : error.displayError(l10n),
              type: AppToastType.error,
            );
          }
        }
      },
      builder: (context, state) {
        final busy = state.isSubmitting;
        final error = state.error;
        void signIn(SocialAuthProvider provider) => context
            .read<JournalGateBloc>()
            .add(JournalGateEvent.reauthRequested(provider));
        return PopScope(
          canPop: !busy,
          child: Scaffold(
            body: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: Assets.images.imageWelcomeBackground.provider(),
                  fit: BoxFit.cover,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    SizedBox.expand(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          children: [
                            Assets.images.imageWelcomeHero.image(
                              height: 404.h,
                              fit: BoxFit.contain,
                            ),
                            24.verticalSpace,
                            Text(
                              l10n.welcomeGivingJourneyTitle,
                              textAlign: TextAlign.center,
                              style: context.textTheme.title.display.copyWith(
                                color: context.appColors.text.base.white,
                                fontWeight: FontWeight.w400,
                                fontFamily: AppTokenFontFamilies.serif,
                              ),
                            ),
                            24.verticalSpace,
                            if (defaultTargetPlatform ==
                                TargetPlatform.iOS) ...[
                              SocialLoginButton(
                                buttonKey: NavJournalKey.reauthAppleButton,
                                label: l10n.loginContinueWithApple,
                                icon: Assets.icons.iconApple,
                                onPressed: busy
                                    ? null
                                    : () => signIn(SocialAuthProvider.apple),
                              ),
                              16.verticalSpace,
                            ],
                            SocialLoginButton(
                              buttonKey: NavJournalKey.reauthGoogleButton,
                              label: l10n.loginContinueWithGoogle,
                              icon: Assets.icons.iconGoogle,
                              onPressed: busy
                                  ? null
                                  : () => signIn(SocialAuthProvider.google),
                            ),
                            16.verticalSpace,
                            SocialLoginButton(
                              buttonKey: NavJournalKey.reauthFacebookButton,
                              label: l10n.loginContinueWithFacebook,
                              icon: Assets.icons.iconAppFacebook,
                              onPressed: busy
                                  ? null
                                  : () => signIn(SocialAuthProvider.facebook),
                            ),

                            if (error != null) ...[
                              16.verticalSpace,
                              Text(
                                error.meta['reason'] == 'account_mismatch'
                                    ? l10n.journalReauthAccountMismatchError
                                    : error.displayError(l10n),
                                key: NavJournalKey.reauthError,
                                textAlign: TextAlign.center,
                                style: context.textTheme.body.text4Intrinsic
                                    .copyWith(
                                      color: context.appColors.status.error,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16.w,
                      top: 0,
                      child: AppBarWrapper(
                        title: '',
                        onBack: busy ? () {} : () => context.pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
