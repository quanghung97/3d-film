import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'dart:async';

import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/app_current_version.dart';
import 'package:lifelight/presentation/nav_profile/widgets/bottom_sheet/astrology_system_sheet.dart';
import 'package:lifelight/presentation/nav_profile/widgets/bottom_sheet/language_bottom_sheet.dart';
import 'package:lifelight/presentation/nav_profile/widgets/delete_account_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/legals_section.dart';
import 'package:lifelight/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/preferences_section.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:lifelight/presentation/nav_profile/widgets/subscription_wallet_section.dart';
import 'package:lifelight/presentation/nav_profile/widgets/user_profile_section/user_profile_section.dart';
import 'package:lifelight/shared/utils/app_utils.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.createPreferences, super.key});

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

  void _onLanguageCodeChangeListener(
    BuildContext context,
    AppLanguageState state,
  ) {
    context.read<AuthBloc>().add(const AuthEvent.startupRequested());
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
        BlocListener<AppLanguageBloc, AppLanguageState>(
          listenWhen: (previous, current) =>
              previous.languageCode != current.languageCode,
          listener: _onLanguageCodeChangeListener,
        ),
      ],
      child: Column(
        children: [
          //* User Profile Section: avatar, name and email above the list
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 48.h, 24.w, 24.h),
            child: const UserProfileSection(),
          ),

          Expanded(
            child: RefreshWrapper(
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    //* Preferences Section: reading, PIN, language, system, alerts
                    PreferencesSection(
                      onReadingVoicePressed: () {
                        _onReadingVoicePressed(context);
                      },
                      onReadingDepthPressed: () {
                        _onReadingDepthPressed(context);
                      },
                      onJournalPinPressed: () {
                        _onJournalPinPressed(context);
                      },
                      onLanguagePressed: () {
                        _onLanguagePressed(context);
                      },
                      onAstrologySystemPressed: () {
                        _onAstrologySystemPressed(context);
                      },
                    ),

                    // A full-width line centred in Figma's 24 + 24 gap.
                    Divider(
                      key: NavProfileKey.subscriptionDivider,
                      height: 48.h,
                      thickness: 1.r,
                      color: context.appColors.stroke.strokeColor3,
                    ),

                    //* Subscription & Wallet Section: plan and restore rows
                    SubscriptionWalletSection(
                      onCurrentSubscriptionPressed: () {
                        _onCurrentSubscriptionPressed(context);
                      },
                      onRestorePurchasesPressed: () {
                        _onRestorePurchasesPressed(context);
                      },
                    ),

                    Divider(
                      key: NavProfileKey.legalsDivider,
                      height: 48.h,
                      thickness: 1.r,
                      color: context.appColors.stroke.strokeColor3,
                    ),

                    //* Legals Section: policies, log out and delete account
                    LegalsSection(
                      onTermsPressed: () {
                        _onTermsPressed(context);
                      },
                      onPrivacyPressed: () {
                        _onPrivacyPressed(context);
                      },
                      onLogoutPressed: () {
                        _onLogoutPressed(context);
                      },
                      onDeleteAccountPressed: () {
                        _onDeleteAccountPressed(context);
                      },
                    ),
                    16.verticalSpace,
                    const AppCurrentVersion(),

                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        ],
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
            languageBloc.add(AppLanguageEvent.languageChanged(languageCode));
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
    await AppDialogWrapper.showOrnamentalDialog(
      context: context,
      content: (dialogCtx) => LogoutConfirmContent(
        onLogoutConfirmed: () {
          context.read<AuthBloc>().add(const AuthEvent.loggedOut());
        },
      ),
    );
  }

  void _onDeleteAccountPressed(BuildContext context) {
    AppDialogWrapper.showOrnamentalDialog(
      context: context,
      content: (dialogCtx) => DeleteAccountContent(
        onDeleteConfirmed: () {
          context.read<AuthBloc>().add(const AuthEvent.deleteAccount());
        },
      ),
    );
  }
}
