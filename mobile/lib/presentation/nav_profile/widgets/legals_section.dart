import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/presentation/privacy/keys/ads_consent_key.dart';
import 'package:astara/presentation/privacy/widgets/ads_consent_dialog.dart';
import 'package:astara/common/widgets/setting_card/setting_card.dart';
import 'package:astara/common/widgets/setting_card/setting_tile.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';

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
    final adsConsent = context.read<AdsConsentService?>();

    return SettingsCard(
      children: [
        SettingsTile(
          title: l10n.settingsTermsAndConditionsTitle,
          titleKey: NavProfileKey.termsTitle,
          onTap: onTermsPressed,
        ),
        SettingsTile(
          title: l10n.settingsPrivacyPolicyTitle,
          onTap: onPrivacyPressed,
        ),
        if (adsConsent != null)
          SettingsTile(
            key: AdsConsentKey.settings,
            title: l10n.adsMeasurementTitle,
            onTap: () async {
              final choice = await AdsConsentDialog.show(context);
              if (choice != null) await adsConsent.setDecision(choice);
            },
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
