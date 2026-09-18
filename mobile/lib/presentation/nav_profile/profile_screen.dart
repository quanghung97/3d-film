import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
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

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.logoutStatus != current.logoutStatus,
      listener: _authLogoutStatusListener,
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
    // TODO: Navigate to reading voice settings.
  }

  void _onReadingDepthPressed(BuildContext context) {
    // TODO: Navigate to reading depth settings.
  }

  void _onJournalPinPressed(BuildContext context) {
    // TODO: Navigate to journal PIN settings.
  }

  void _onCurrentSubscriptionPressed(BuildContext context) {
    // TODO: Navigate to subscription/paywall.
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
