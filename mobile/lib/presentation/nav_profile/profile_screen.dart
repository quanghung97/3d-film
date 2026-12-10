import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/widgets/app_back_button.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/account_confirmation_dialog.dart';
import 'package:astara/common/widgets/loading/app_loading.dart';
import 'package:astara/common/widgets/refresh_wrapper.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'dart:async';

import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/widgets/app_current_version.dart';
import 'package:astara/presentation/nav_profile/widgets/bottom_sheet/astrology_system_sheet.dart';
import 'package:astara/presentation/nav_profile/widgets/bottom_sheet/language_bottom_sheet.dart';
import 'package:astara/presentation/nav_profile/widgets/delete_account_content.dart';
import 'package:astara/presentation/nav_profile/widgets/legals_section.dart';
import 'package:astara/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:astara/presentation/nav_profile/widgets/preferences_section.dart';
import 'package:astara/presentation/nav_profile/widgets/profile_extra_settings.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/nav_profile/widgets/subscription_wallet_section.dart';
import 'package:astara/presentation/nav_profile/widgets/user_profile_section/user_profile_section.dart';
import 'package:astara/shared/utils/app_utils.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.createPreferences,
    this.onBack,
    super.key,
  });

  final VoidCallback? onBack;

  /// Builds the bloc the astrology-system sheet owns, supplied by the Home
  /// composition boundary. A factory rather than an instance: the sheet is
  /// created and closed per opening, so a dismissed sheet leaves no
  /// half-changed selection for the next one to inherit.
  final InterpretationPreferencesBloc Function() createPreferences;

  void _authLogoutStatusListener(BuildContext context, AuthState state) {
    if (state.logoutStatus.isLoading) {
      AppLoading.show();
    } else {
      AppLoading.dismiss(context);
    }
  }

  void _authDeleteAccountStatusListener(BuildContext context, AuthState state) {
    if (state.deleteAccountStatus.isLoading) {
      AppLoading.show();
    } else {
      AppLoading.dismiss(context);
      final l10n = AppLocalizations.of(context)!;
      if (state.deleteAccountStatus.isFailure) {
        AppToast.show(
          message: state.deleteAccountError.displayMessageOrGeneric(l10n),
        );
      } else if (state.deleteAccountStatus.isSuccess) {
        AppToast.show(message: l10n.deleteAccountSuccess);
      }
    }
  }

  Future<void> _onRefresh(BuildContext context) async {
    final bloc = context.read<UserProfileBloc>();
    final completed = bloc.stream.firstWhere(
      (state) => !state.status.isLoading,
    );
    bloc.add(const UserProfileEvent.getUser());
    await completed;
  }

  void _authUserChangeListener(BuildContext context, AuthState state) {
    context.read<UserProfileBloc>().add(
      UserProfileEvent.started(initialUser: state.user),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.logoutStatus != current.logoutStatus,
          listener: _authLogoutStatusListener,
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.deleteAccountStatus != current.deleteAccountStatus,
          listener: _authDeleteAccountStatusListener,
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.user != current.user && current is AuthAuthenticated,
          listener: _authUserChangeListener,
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F0F0F), Color(0xFF0F0F0F), Color(0xFF30281D)],
              stops: [0, 0.7962, 1],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //* Profile Toolbar Section: Back to the previous destination.
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    context.w(20),
                    context.r(20),
                    context.w(20),
                    context.r(20),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      label: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      button: true,
                      child: AppBackButton(
                        key: NavProfileKey.back,
                        onPressed:
                            onBack ?? () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshWrapper(
                    onRefresh: () => _onRefresh(context),
                    child: SingleChildScrollView(
                      key: NavProfileKey.scrollView,
                      padding: EdgeInsets.fromLTRB(
                        context.w(24),
                        context.r(8),
                        context.w(24),
                        MediaQuery.paddingOf(context).bottom + context.h(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          //* Identity Section: Existing avatar and account metadata.
                          const UserProfileSection(),
                          SizedBox(height: context.r(32)),

                          //* Preferences Section: Reading, language and notifications.
                          PreferencesSection(
                            onReadingVoicePressed: () =>
                                _onReadingVoicePressed(context),
                            onReadingDepthPressed: () =>
                                _onReadingDepthPressed(context),
                            onLanguagePressed: () =>
                                _onLanguagePressed(context),
                          ),
                          Divider(
                            key: NavProfileKey.subscriptionDivider,
                            height: context.r(48),
                            thickness: 1,
                            color: context.appColors.stroke.strokeColor3,
                          ),

                          //* Subscription Section: Plan and restore purchases.
                          SubscriptionWalletSection(
                            onCurrentSubscriptionPressed: () =>
                                _onCurrentSubscriptionPressed(context),
                            onRestorePurchasesPressed: () =>
                                _onRestorePurchasesPressed(context),
                          ),
                          Divider(
                            key: NavProfileKey.legalsDivider,
                            height: context.r(48),
                            thickness: 1,
                            color: context.appColors.stroke.strokeColor3,
                          ),

                          //* Legal Section: Policies and account actions.
                          LegalsSection(
                            onTermsPressed: () => _onTermsPressed(context),
                            onPrivacyPressed: () => _onPrivacyPressed(context),
                            onLogoutPressed: () => _onLogoutPressed(context),
                            onDeleteAccountPressed: () =>
                                _onDeleteAccountPressed(context),
                          ),
                          SizedBox(height: context.r(38)),

                          //* Extra Settings Section: Existing account controls below the reference.
                          ProfileExtraSettings(
                            onJournalPinPressed: () =>
                                _onJournalPinPressed(context),
                            onAstrologySystemPressed: () =>
                                _onAstrologySystemPressed(context),
                          ),
                          SizedBox(height: context.h(16)),
                          const AppCurrentVersion(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onReadingVoicePressed(BuildContext context) {
    context.push(Routes.settingReadingVoice);
  }

  void _onReadingDepthPressed(BuildContext context) {
    context.push(Routes.settingReadingDepth);
  }

  void _onAstrologySystemPressed(BuildContext context) {
    final user = context.read<AuthBloc>().state.user;

    AppBottomSheet.show(
      context: context,
      builder: (context) => BlocProvider(
        create: (context) => createPreferences()
          ..add(
            InterpretationPreferencesEvent.initial(
              astrologyMode: user?.astrologyMode ?? AstrologyMode.western,
            ),
          ),
        child: const AstrologySystemBottomSheet(),
      ),
    );
  }

  /// S-07-01 §4a — change the journal PIN.
  ///
  /// A pushed full-screen route rather than a sheet: Figma `601:9553`/
  /// `601:9480`/`860:9221` draw the three steps as the same chrome-free PIN
  /// screen the gate uses, and the keypad needs the whole height.
  void _onJournalPinPressed(BuildContext context) {
    if (context.read<AuthBloc>().state.user?.hasJournalPin == false) {
      context.push(Routes.journalPin);
      return;
    }
    context.push(Routes.journalChangePin);
  }

  void _onLanguagePressed(BuildContext context) {
    final languageBloc = context.read<AppLanguageBloc>();
    AppBottomSheet.show(
      context: context,
      builder: (context) => BlocProvider<AppLanguageBloc>.value(
        value: languageBloc,
        child: LanguageBottomSheet(
          onChanged: (languageCode) {
            languageBloc.add(
              AppLanguageEvent.languageChanged(
                languageCode,
                restartFromSettings: true,
              ),
            );
          },
        ),
      ),
    );
  }

  void _onCurrentSubscriptionPressed(BuildContext context) {
    context.push(Routes.paywall);
  }

  void _onRestorePurchasesPressed(BuildContext context) {
    context.push(Routes.restorePurchaseConfirm).then((val) {
      if (val == true && context.mounted) {
        context.read<AuthBloc>().add(const AuthEvent.userUpdated());
      }
    });
  }

  void _onTermsPressed(BuildContext context) {
    AppUtils.openUrl(AppConstants.termsOfServiceLink);
  }

  void _onPrivacyPressed(BuildContext context) {
    AppUtils.openUrl(AppConstants.privacyPolicyLink);
  }

  Future<void> _onLogoutPressed(BuildContext context) async {
    await AccountConfirmationDialog.show(
      context,
      (dialogCtx) => LogoutConfirmContent(
        onLogoutConfirmed: () {
          Navigator.of(dialogCtx).pop();
          context.read<AuthBloc>().add(const AuthEvent.loggedOut());
        },
      ),
    );
  }

  void _onDeleteAccountPressed(BuildContext context) {
    AccountConfirmationDialog.show(
      context,
      (dialogCtx) => DeleteAccountContent(
        onDeleteConfirmed: () {
          context.read<AuthBloc>().add(const AuthEvent.deleteAccount());
        },
      ),
    );
  }
}
