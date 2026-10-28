import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/widgets/loading/app_loading.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:astara/presentation/login/widgets/reactivate_account_content.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/toast/app_toast_type.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:astara/presentation/login/keys/login_keys.dart';
import 'package:astara/presentation/login/widgets/social_login_button.dart';

/// Social login screen reached at [Routes.login].
///
/// Offers Google/Facebook/Apple sign-in (Apple gated to iOS), each
/// dispatching [LoginSocialRequested]. On [AppBlocStatus.success] it forwards
/// the resolved user to the app-scoped `AuthBloc`; on failure it shows an
/// error [AppToast]. Terms and privacy consent is collected at the onboarding
/// consent checkpoint, not here.
class LoginScreen extends StatefulWidget {
  const LoginScreen({this.returnLocation, super.key});

  /// Optional route to restore after an authenticated paywall entry.
  final String? returnLocation;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with WidgetsBindingObserver {
  bool _trackingAttempted = false;
  Future<void>? _trackingRequest;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _requestTrackingIfReady(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _requestTrackingIfReady();
  }

  void _requestTrackingIfReady() {
    if (!mounted ||
        _trackingAttempted ||
        defaultTargetPlatform != TargetPlatform.iOS ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _trackingAttempted = true;
    _trackingRequest = _requestTracking();
  }

  Future<void> _requestTracking() async {
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (!mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        _trackingAttempted = false;
        return;
      }
      if (status == TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
        // Allow the native permission sheet to dismiss before a sign-in sheet.
        await Future<void>.delayed(const Duration(milliseconds: 600));
      }
    } catch (_) {
      // Permission availability must not prevent sign-in (including Limited Login).
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _dispatch(
    BuildContext context,
    SocialAuthProvider provider,
  ) async {
    await _trackingRequest;
    if (!context.mounted) return;
    context.read<LoginBloc>().add(
      LoginEvent.socialRequested(
        provider: provider,
        language: Localizations.localeOf(context).languageCode,
      ),
    );
  }

  Future<void> _loginListener(BuildContext context, LoginState state) async {
    if (state.status == AppBlocStatus.loading) {
      AppLoading.show();
      return;
    }
    AppLoading.dismiss(context);
    if (!context.mounted) return;
    if (state.requiresReactivation) {
      final loginBloc = context.read<LoginBloc>();
      final choice = await AppDialogWrapper.showOrnamentalDialog<bool>(
        context: context,
        fitContent: true,
        content: (dialogContext) => ReactivateAccountContent(
          onChoice: (reactivate) => Navigator.of(dialogContext).pop(reactivate),
        ),
      );
      if (!loginBloc.isClosed) {
        loginBloc.add(
          LoginEvent.reactivationChosen(reactivate: choice == true),
        );
      }
      return;
    }
    if (state.status == AppBlocStatus.success && state.user != null) {
      final authBloc = context.read<AuthBloc>();
      authBloc.add(AuthEvent.loginSucceeded(state.user!));
      final returnLocation = widget.returnLocation;
      if (returnLocation != null) {
        // The paywall is an allowed pre-auth location. Move there before the
        // auth-state refresh redirects this login route to the home route.
        context.go(returnLocation);
      }
    } else if (state.status == AppBlocStatus.failure &&
        state.error?.isCancelled != true) {
      final l10n = AppLocalizations.of(context)!;
      AppToast.show(
        message: state.error?.displayMessage(l10n) ?? l10n.loginFailedGeneric,
        type: AppToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      safeArenaBottom: false,
      padding: EdgeInsets.all(AppSpacing.xl),
      backgroundImage: Assets.images.imageWelcomeBackground.provider(),
      body: BlocConsumer<LoginBloc, LoginState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.requiresReactivation != current.requiresReactivation,
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.requiresReactivation != current.requiresReactivation,
        listener: _loginListener,
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;
          final isLoading =
              state.status == AppBlocStatus.loading ||
              state.requiresReactivation;
          return LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: LoginKey.content,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Assets.images.imageWelcomeHero.image(
                      key: LoginKey.welcomeHero,
                      height: 404.h,
                      fit: BoxFit.contain,
                    ),
                    24.verticalSpace,
                    Text(
                      l10n.welcomeGivingJourneyTitle,
                      key: LoginKey.welcomeTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.of(context).title.displayRegular
                          .copyWith(color: context.appColors.text.onOverlay),
                    ),
                    24.verticalSpace,
                    if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                      SocialLoginButton(
                        label: l10n.loginContinueWithApple,
                        icon: Assets.icons.iconApple,
                        onPressed: isLoading
                            ? null
                            : () =>
                                  _dispatch(context, SocialAuthProvider.apple),
                      ),
                      10.verticalSpace,
                    ],
                    SocialLoginButton(
                      label: l10n.loginContinueWithGoogle,
                      icon: Assets.icons.iconGoogle,
                      onPressed: isLoading
                          ? null
                          : () => _dispatch(context, SocialAuthProvider.google),
                    ),
                    10.verticalSpace,
                    SocialLoginButton(
                      label: l10n.loginContinueWithFacebook,
                      icon: Assets.icons.iconAppFacebook,
                      onPressed: isLoading
                          ? null
                          : () =>
                                _dispatch(context, SocialAuthProvider.facebook),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
