import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:lifelight/presentation/login/widgets/social_login_button.dart';
import 'package:lifelight/presentation/login/widgets/terms_agreement_label.dart';

/// Social login screen reached at [Routes.login].
///
/// Offers Google/Facebook/Apple sign-in (Apple gated to iOS), each
/// dispatching [LoginSocialRequested]. On [AppBlocStatus.success] it forwards
/// the resolved user to the app-scoped `AuthBloc`; on failure it shows an
/// error [AppToast]. The social buttons stay disabled until the Terms
/// checkbox is accepted — screen-local `_accepted` state, not bloc-worthy (a
/// single transient toggle with no cross-widget consumer).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final ValueNotifier<bool> _acceptedNotifier = ValueNotifier(false);

  @override
  void dispose() {
    _acceptedNotifier.dispose();
    super.dispose();
  }

  void _dispatch(BuildContext context, String provider) {
    if (!_acceptedNotifier.value) {
      AppToast.show(
        message: AppLocalizations.of(context)!.loginTermsRequired,
        type: AppToastType.error,
      );
      return;
    }
    context.read<LoginBloc>().add(LoginEvent.socialRequested(provider));
  }

  void _loginListener(BuildContext context, LoginState state) {
    if (state.status == AppBlocStatus.loading) {
      AppLoading.show();
      return;
    }
    AppLoading.dismiss(context);
    if (!context.mounted) return;
    if (state.status == AppBlocStatus.success && state.user != null) {
      context.read<AuthBloc>().add(AuthEvent.loginSucceeded(state.user!));
    } else if (state.status == AppBlocStatus.failure) {
      AppToast.show(
        message: state.error?.displayError(l10n) ?? l10n.loginFailedGeneric,
        type: AppToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      safeArenaBottom: false,
      backgroundImage: Assets.images.imageWelcomeBackground.provider(),
      body: BlocConsumer<LoginBloc, LoginState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _loginListener,
        builder: (context, state) {
          final isLoading = state.status == AppBlocStatus.loading;
          return ValueListenableBuilder<bool>(
            valueListenable: _acceptedNotifier,
            builder: (context, accepted, child) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Assets.images.imageWelcomeHero.image(
                    height: 404.h,
                    fit: BoxFit.contain,
                  ),
                  24.verticalSpace,
                  Text(
                    l10n.welcomeGivingJourneyTitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.of(context).title.display.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      fontFamily: AppTokenFontFamilies.serif,
                    ),
                  ),
                  24.verticalSpace,
                  const Spacer(),
                  if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                    SocialLoginButton(
                      label: l10n.loginContinueWithApple,
                      icon: Assets.icons.iconApple,
                      onPressed: isLoading
                          ? null
                          : () => _dispatch(context, SocialAuthProvider.apple),
                    ),
                    16.verticalSpace,
                  ],
                  SocialLoginButton(
                    label: l10n.loginContinueWithGoogle,
                    icon: Assets.icons.iconGoogle,
                    onPressed: isLoading
                        ? null
                        : () => _dispatch(context, SocialAuthProvider.google),
                  ),
                  16.verticalSpace,
                  SocialLoginButton(
                    label: l10n.loginContinueWithFacebook,
                    icon: Assets.icons.iconAppFacebook,
                    onPressed: isLoading
                        ? null
                        : () => _dispatch(context, SocialAuthProvider.facebook),
                  ),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: accepted,
                        activeColor: context.appColors.action.link,
                        onChanged: (value) =>
                            _acceptedNotifier.value = value ?? false,
                      ),
                      const Flexible(child: TermsAgreementLabel()),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
