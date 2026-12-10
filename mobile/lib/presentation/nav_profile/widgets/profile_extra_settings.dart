import 'package:astara/common/display/astrology_mode_display.dart';
import 'package:astara/common/widgets/setting_card/setting_card.dart';
import 'package:astara/common/widgets/setting_card/setting_tile.dart';
import 'package:astara/common/wrapper/auth_user_wrapper.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:flutter/material.dart';

/// Account settings retained below the rows shown in the Profile reference.
class ProfileExtraSettings extends StatelessWidget {
  const ProfileExtraSettings({
    required this.onJournalPinPressed,
    required this.onAstrologySystemPressed,
    super.key,
  });

  final VoidCallback onJournalPinPressed;
  final VoidCallback onAstrologySystemPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthUserWrapper(
      builder: (context, user) => SettingsCard(
        children: [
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
          SettingsTile(
            key: NavProfileKey.astrologySystemTile,
            title: l10n.settingsAstrologySystemTitle,
            verticalPadding: 16,
            subtitle: user.astrologyMode.displayName(l10n),
            subtitleKey: NavProfileKey.astrologySystemSubtitle,
            onTap: onAstrologySystemPressed,
          ),
        ],
      ),
    );
  }
}
