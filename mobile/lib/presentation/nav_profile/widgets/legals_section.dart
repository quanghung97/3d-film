import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/setting_card/setting_card.dart';
import 'package:lifelight/common/widgets/setting_card/setting_tile.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

class LegalsSection extends StatelessWidget {
  const LegalsSection({
    this.onTermsPressed,
    this.onPrivacyPressed,
    this.onLogoutPressed,
    this.onDeleteAccountPressed,
    super.key,
  });

  final VoidCallback? onTermsPressed;
  final VoidCallback? onPrivacyPressed;
  final VoidCallback? onLogoutPressed;
  final VoidCallback? onDeleteAccountPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SettingsCard(
      group: l10n.settingsLegalsSectionTitle,
      groupKey: NavProfileKey.legalsSectionTitle,
      children: [
        SettingsTile(
          title: l10n.settingsTermsAndConditionsTitle,
          onTap: onTermsPressed,
        ),
        SettingsTile(
          title: l10n.settingsPrivacyPolicyTitle,
          onTap: onPrivacyPressed,
        ),
        SettingsTile(
          key: NavProfileKey.logoutTile,
          title: l10n.settingsLogoutTitle,
          onTap: onLogoutPressed,
        ),
        SettingsTile(
          title: l10n.settingsDeleteAccountTitle,
          titleKey: NavProfileKey.deleteAccountTitle,
          destructive: true,
          onTap: onDeleteAccountPressed,
        ),
      ],
    );
  }
}
