import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/setting_card/setting_card.dart';
import 'package:lifelight/common/widgets/setting_card/setting_tile.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc_wrapper.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';

class PreferencesSection extends StatelessWidget {
  const PreferencesSection({
    required this.onReadingVoicePressed,
    required this.onReadingDepthPressed,
    required this.onJournalPinPressed,
    required this.onAiOptinChanged,
    required this.onLanguagePressed,
    super.key,
  });

  final VoidCallback onReadingVoicePressed;
  final VoidCallback onReadingDepthPressed;
  final VoidCallback onJournalPinPressed;

  /// REQ-JOUR-003. Receives the REQUESTED value; the caller confirms
  /// (N-LEGAL-02) and calls the API, so the switch only moves once the change
  /// has actually been accepted.
  final ValueChanged<bool> onAiOptinChanged;

  final VoidCallback onLanguagePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<UserProfileBloc, UserProfileState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final user = state.user;

        return AppLanguageBlocWrapper(
          builder: (context, selectedLanguage) {
            return SettingsCard(
              children: [
                SettingsTile(
                  title: l10n.settingsReadingVoiceTitle,
                  subtitle: user?.readingVoice?.title(l10n) ?? '...',
                  showDivider: true,
                  onTap: onReadingVoicePressed,
                ),
                SettingsTile(
                  title: l10n.settingsReadingDepthTitle,
                  subtitle: user?.readingLength?.title(l10n) ?? '...',
                  showDivider: true,
                  onTap: onReadingDepthPressed,
                ),
                SettingsTile(
                  title: l10n.settingsJournalSecurityPinTitle,
                  subtitle: l10n.settingsJournalSecurityPinChange,
                  showDivider: true,
                  onTap: onJournalPinPressed,
                ),
                SettingsTile(
                  title: l10n.journalAiOptinTitle,
                  subtitle: l10n.journalAiOptinSubtitle,
                  switchKey: NavProfileKey.aiOptinSwitch,
                  switchValue: user?.journalAiOptin ?? false,
                  onSwitchChanged: onAiOptinChanged,
                ),

                SettingsTile(
                  title: l10n.settingsLanguageTitle,
                  subtitle: AppLanguageManager.mapLanguageCodeToName(
                    selectedLanguage,
                  ),
                  onTap: onLanguagePressed,
                ),
              ],
            );
          },
        );
      },
    );
  }
}
