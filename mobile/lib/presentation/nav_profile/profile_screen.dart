import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'dart:async';

import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/analytics/analytics_events.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/widgets/journal_change_pin_sheet.dart';
import 'package:lifelight/presentation/nav_profile/widgets/app_current_version.dart';
import 'package:lifelight/presentation/nav_profile/widgets/bottom_sheet/language_bottom_sheet.dart';
import 'package:lifelight/presentation/nav_profile/widgets/delete_account_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/journal_ai_optin_consent_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/legals_section.dart';
import 'package:lifelight/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/preferences_section.dart';
import 'package:lifelight/presentation/nav_profile/widgets/subscription_wallet_section.dart';
import 'package:lifelight/presentation/nav_profile/widgets/user_profile_section/user_profile_section.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
      if (state.deleteAccountStatus.isFailure) {
        AppToast.show(message: state.deleteAccountError.displayErrorWithNull);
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
          listenWhen: (previous, current) => previous.user != current.user,
          listener: _authUserChangeListener,
        ),
        BlocListener<AppLanguageBloc, AppLanguageState>(
          listenWhen: (previous, current) =>
              previous.languageCode != current.languageCode,
          listener: _onLanguageCodeChangeListener,
        ),
      ],
      child: Padding(
        padding: EdgeInsets.all(16.r).copyWith(bottom: 0),
        child: Column(
          children: [
            //* User profile
            const UserProfileSection(),

            32.verticalSpace,
            Expanded(
              child: RefreshWrapper(
                onRefresh: () => _onRefresh(context),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      //* Reading preferences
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
                        onAiOptinChanged: (enabled) {
                          _onAiOptinChanged(context, enabled: enabled);
                        },
                        onLanguagePressed: () {
                          _onLanguagePressed(context);
                        },
                      ),

                      24.verticalSpace,

                      //* Subscription & Wallet
                      SubscriptionWalletSection(
                        onCurrentSubscriptionPressed: () {
                          _onCurrentSubscriptionPressed(context);
                        },
                        onRestorePurchasesPressed: () {
                          _onRestorePurchasesPressed(context);
                        },
                      ),

                      24.verticalSpace,

                      //* Legals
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
      ),
    );
  }

  void _onReadingVoicePressed(BuildContext context) {
    context.push(Routes.settingReadingVoice);
  }

  void _onReadingDepthPressed(BuildContext context) {
    context.push(Routes.settingReadingDepth);
  }
  // TODO: Navigate to reading depth settings.

  /// REQ-JOUR-003 — AI journal-read opt-in.
  ///
  /// Enabling requires explicit consent (N-LEGAL-02) before the request goes
  /// out; disabling is immediate, because withdrawing consent never needs
  /// confirming. The switch itself renders from the stored user, so it only
  /// moves once the backend has accepted the change — a failure or a declined
  /// dialog leaves it exactly where it was, with no rollback animation.
  Future<void> _onAiOptinChanged(
    BuildContext context, {
    required bool enabled,
  }) async {
    if (enabled) {
      final accepted = await AppDialogWrapper.showOrnamentalDialog<bool>(
        context: context,
        content: (dialogCtx) => JournalAiOptinConsentContent(
          onAccept: () => Navigator.of(dialogCtx).pop(true),
          onDecline: () => Navigator.of(dialogCtx).pop(false),
        ),
      );
      if (accepted != true || !context.mounted) return;
    }

    try {
      await sl<IJournalRepository>().setAiOptin(enabled: enabled);
      unawaited(
        sl<IAnalyticsService>().logEvent(
          AnalyticsEvents.aiJournalOptInChange,
          parameters: {AnalyticsEvents.paramOptIn: enabled},
        ),
      );
      if (!context.mounted) return;
      // Re-read the user so the switch reflects what the server stored rather
      // than what we asked for.
      context.read<UserProfileBloc>().add(const UserProfileEvent.getUser());
    } on ApiException catch (e) {
      if (!context.mounted) return;
      if (e.code == AppErrorCodeConstants.journalUnlockRequired) {
        // Consent about journal content is gated behind journal access, so an
        // idle re-lock sends the user to the PIN screen — same as list/compose.
        await context.push<void>(Routes.journalPin);
        return;
      }
      AppToast.show(message: e.displayErrorWithNull);
    }
  }

  /// S-07-01 §4a — change the journal PIN without leaving Profile.
  ///
  /// The sheet owns its own [JournalChangePinBloc]: the change is a one-shot
  /// interaction, so nothing outside it needs the state, and closing the sheet
  /// disposes it.
  void _onJournalPinPressed(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      builder: (sheetContext) => BlocProvider<JournalChangePinBloc>(
        create: (_) => sl<JournalChangePinBloc>(),
        child: JournalChangePinSheet(
          onChanged: () {
            Navigator.of(sheetContext).pop();
            AppToast.show(message: l10n.journalChangePinSuccess);
          },
          onLocked: (_) {
            // Three wrong attempts locked the journal. The countdown lives on
            // the PIN gate, which reads the deadline from its own probe — so
            // hand off there rather than rendering a second countdown here.
            Navigator.of(sheetContext).pop();
            context.push(Routes.journalPin);
          },
          onForgotPin: () {
            // The gate route owns the forgot-PIN flow (re-auth → set a new
            // PIN). Its own probe resolves the session state on arrival, and
            // `_onForgotPinRequested` accepts an unlocked session precisely so
            // this entry point works.
            Navigator.of(sheetContext).pop();
            context.push(Routes.journalPin);
          },
        ),
      ),
    );
  }

  void _onLanguagePressed(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      builder: (context) => LanguageBottomSheet(
        onChanged: (languageCode) {
          context.read<AppLanguageBloc>().add(
            AppLanguageEvent.languageChanged(languageCode),
          );
        },
      ),
    );
  }

  void _onCurrentSubscriptionPressed(BuildContext context) {
    context.push(Routes.paywall);
  }

  void _onRestorePurchasesPressed(BuildContext context) {
    // TODO: Restore purchases.
  }

  void _onTermsPressed(BuildContext context) {
    // TODO: Open Terms & Conditions.
  }

  void _onPrivacyPressed(BuildContext context) {
    // TODO: Open Privacy Policy.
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
