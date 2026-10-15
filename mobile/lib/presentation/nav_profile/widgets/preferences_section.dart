import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/setting_card/setting_card.dart';
import 'package:lifelight/common/widgets/setting_card/setting_tile.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc_wrapper.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/common/display/astrology_mode_display.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/notification_permission_content.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:lifelight/presentation/notification/cubit/notification_status_cubit.dart';

class PreferencesSection extends StatelessWidget {
  const PreferencesSection({
    required this.onReadingVoicePressed,
    required this.onReadingDepthPressed,
    required this.onJournalPinPressed,
    required this.onLanguagePressed,
    required this.onAstrologySystemPressed,
    super.key,
  });

  final VoidCallback onReadingVoicePressed;
  final VoidCallback onReadingDepthPressed;
  final VoidCallback onJournalPinPressed;

  final VoidCallback onLanguagePressed;
  final VoidCallback onAstrologySystemPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AuthUserWrapper(
      builder: (context, user) {
        return AppLanguageBlocWrapper(
          builder: (context, selectedLanguage) {
            return SettingsCard(
              children: [
                SettingsTile(
                  title: l10n.settingsReadingVoiceTitle,
                  subtitle: user.readingVoice?.title(l10n) ?? '...',
                  onTap: onReadingVoicePressed,
                ),
                SettingsTile(
                  title: l10n.settingsReadingDepthTitle,
                  subtitle: user.readingLength?.title(l10n) ?? '...',
                  onTap: onReadingDepthPressed,
                ),
                SettingsTile(
                  key: NavProfileKey.journalPinTile,
                  title: l10n.settingsJournalSecurityPinTitle,
                  titleKey: NavProfileKey.journalPinTitle,
                  subtitle: user.hasJournalPin == false
                      ? l10n.settingsJournalSecurityPinCreate
                      : l10n.settingsJournalSecurityPinChange,
                  subtitleKey: NavProfileKey.journalPinDescription,
                  onTap: onJournalPinPressed,
                ),
                // SettingsTile(
                //   title: l10n.journalAiOptinTitle,
                //   subtitle: l10n.journalAiOptinSubtitle,
                //   switchKey: NavProfileKey.aiOptinSwitch,
                //   switchValue: user.journalAiOptin ?? false,
                //   onSwitchChanged: onAiOptinChanged,
                // ),

                SettingsTile(
                  key: NavProfileKey.languagePreferenceTile,
                  title: l10n.settingsLanguageTitle,
                  subtitle: AppLanguageManager.mapLanguageCodeToName(
                    selectedLanguage,
                  ),
                  onTap: onLanguagePressed,
                ),
                SettingsTile(
                  key: NavProfileKey.astrologySystemTile,
                  title: l10n.settingsAstrologySystemTitle,
                  verticalPadding: 16,
                  subtitle: user.astrologyMode.displayName(l10n),
                  subtitleKey: NavProfileKey.astrologySystemSubtitle,
                  onTap: onAstrologySystemPressed,
                ),
                BlocListener<NotificationStatusCubit, NotificationStatusState>(
                  listenWhen: (previous, current) =>
                      !previous.showSettingsPrompt &&
                      current.showSettingsPrompt,
                  listener: (context, _) {
                    unawaited(
                      AppDialogWrapper.showOrnamentalDialog<void>(
                        context: context,
                        content: (_) => NotificationPermissionContent(
                          onOpenSettings: () {
                            unawaited(
                              context
                                  .read<NotificationStatusCubit>()
                                  .openSettings(),
                            );
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    );
                  },
                  child:
                      BlocBuilder<
                        NotificationStatusCubit,
                        NotificationStatusState
                      >(
                        builder: (context, state) => SettingsTile(
                          key: NavProfileKey.notificationOption,
                          title: l10n.settingsNotificationsTitle,
                          verticalPadding: 16,
                          // "Checking" only until the first read; after
                          // that the tile keeps its value and changes only
                          // when the status does.
                          subtitle: state.hasLoaded
                              ? _notificationStatusLabel(l10n, state)
                              : l10n.settingsNotificationsStatusChecking,
                          subtitleKey: NavProfileKey.notificationStatus,
                          switchKey: NavProfileKey.notificationSwitch,
                          switchValue: state.isEnabled,
                          onSwitchChanged: state.isLoading
                              ? null
                              : context.read<NotificationStatusCubit>().toggle,
                        ),
                      ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

String _notificationStatusLabel(
  AppLocalizations l10n,
  NotificationStatusState state,
) {
  if (!state.appEnabled) {
    return l10n.settingsNotificationsStatusDisabled;
  }

  return switch (state.status) {
    NotificationPermissionState.authorized =>
      l10n.settingsNotificationsStatusEnabled,
    NotificationPermissionState.provisional =>
      l10n.settingsNotificationsStatusProvisional,
    NotificationPermissionState.notDetermined =>
      l10n.settingsNotificationsStatusNotDetermined,
    NotificationPermissionState.denied ||
    NotificationPermissionState.deniedPermanently =>
      l10n.settingsNotificationsStatusDisabled,
    NotificationPermissionState.unableToDetermine =>
      l10n.settingsNotificationsStatusUnavailable,
  };
}
