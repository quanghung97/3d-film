import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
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
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:lifelight/presentation/login/widgets/social_login_button.dart';

/// Social login screen reached at [Routes.login].
///
/// Offers Google/Facebook/Apple sign-in (Apple gated to iOS), each
/// dispatching [LoginSocialRequested]. On [AppBlocStatus.success] it forwards
/// the resolved user to the app-scoped `AuthBloc`; on failure it shows an
/// error [AppToast]. The social buttons stay disabled until the Terms
/// checkbox is accepted — screen-local `_accepted` state, not bloc-worthy (a
/// single transient toggle with no cross-widget consumer).
class LoginScreen extends StatefulWidget {
  const LoginScreen({this.returnLocation, super.key});

  /// Optional route to restore after an authenticated paywall entry.
  final String? returnLocation;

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
    context.read<LoginBloc>().add(
      LoginEvent.socialRequested(
        provider: provider,
        language: Localizations.localeOf(context).languageCode,
      ),
    );
  }

  void _loginListener(BuildContext context, LoginState state) {
    if (state.status == AppBlocStatus.loading) {
      AppLoading.show();
      return;
    }
    AppLoading.dismiss(context);
    if (!context.mounted) return;
    if (state.status == AppBlocStatus.success && state.session != null) {
      final authBloc = context.read<AuthBloc>();
      authBloc.add(AuthEvent.sessionAdopted(state.session!));
      final returnLocation = widget.returnLocation;
      if (returnLocation != null) {
        // The paywall is an allowed pre-auth location. Move there before the
        // auth-state refresh redirects this login route to the home route.
        context.go(returnLocation);
      }
    } else if (state.status == AppBlocStatus.failure &&
        state.error?.kind != ApiExceptionKind.client) {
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
      safeArenaTop: false,
      padding: EdgeInsets.all(AppSpacing.xl),
      backgroundImage: Assets.images.imageWelcomeBackground.provider(),
      body: BlocConsumer<LoginBloc, LoginState>(
        buildWhen: (previous, current) => previous.status != current.status,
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

                  TextButton(
                    onPressed: () => context.push(Routes.pinSetup),
                    child: const Text('PIN Setup'),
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
