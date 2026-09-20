import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/setting_card/setting_card.dart';
import 'package:lifelight/common/widgets/setting_card/setting_tile.dart';
import 'package:lifelight/l10n/app_localizations.dart';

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
      children: [
        SettingsTile(
          title: l10n.settingsTermsAndConditionsTitle,
          showDivider: true,
          onTap: onTermsPressed,
        ),
        SettingsTile(
          title: l10n.settingsPrivacyPolicyTitle,
          showDivider: true,
          onTap: onPrivacyPressed,
        ),
        SettingsTile(title: l10n.settingsLogoutTitle, onTap: onLogoutPressed),
        SettingsTile(
          title: l10n.settingsDeleteAccountTitle,
          destructive: true,
          onTap: onDeleteAccountPressed,
        ),
      ],
    );
  }
}
