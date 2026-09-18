import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/presentation/nav_profile/widgets/bottom_sheet/language_bottom_sheet.dart';
import 'package:lifelight/presentation/nav_profile/widgets/legals_section.dart';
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

  void _onLanguageCodeChangeListener(
    BuildContext context,
    AppLanguageState state,
  ) {
    context.read<AuthBloc>().add(const AuthEvent.startupRequested());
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
        BlocListener<AppLanguageBloc, AppLanguageState>(
          listenWhen: (previous, current) =>
              previous.languageCode != current.languageCode,
          listener: _onLanguageCodeChangeListener,
        ),
      ],
      child: Padding(
        padding: EdgeInsets.all(16.r).copyWith(bottom: 24.h),
        child: Column(
          children: [
            //* User profile
            const UserProfileSection(),

            32.verticalSpace,
            Expanded(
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
                  ],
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

  void _onJournalPinPressed(BuildContext context) {
    // TODO: Navigate to journal PIN settings.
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

  void _onLogoutPressed(BuildContext context) {
    context.read<AuthBloc>().add(const AuthEvent.loggedOut());
  }

  void _onDeleteAccountPressed(BuildContext context) {
    // TODO: Open delete-account confirmation.
  }
}
