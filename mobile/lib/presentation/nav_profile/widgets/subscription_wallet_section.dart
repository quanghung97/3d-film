import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/setting_card/setting_card.dart';
import 'package:lifelight/common/widgets/setting_card/setting_tile.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

class SubscriptionWalletSection extends StatelessWidget {
  const SubscriptionWalletSection({
    this.onCurrentSubscriptionPressed,
    this.onRestorePurchasesPressed,
    super.key,
  });

  final VoidCallback? onCurrentSubscriptionPressed;
  final VoidCallback? onRestorePurchasesPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<UserProfileBloc, UserProfileState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final user = state.user;
        final isPro = user?.isPro ?? false;

        return SettingsCard(
          group: l10n.settingsSubscriptionWalletSectionTitle,
          groupKey: NavProfileKey.subscriptionSectionTitle,
          children: [
            SettingsTile(
              title: l10n.settingsCurrentSubscriptionTitle,
              subtitle: isPro
                  ? l10n.settingsCurrentSubscriptionProActive
                  : l10n.settingsCurrentSubscriptionFreeActive,
              onTap: onCurrentSubscriptionPressed,
            ),
            if (!isPro)
              SettingsTile(
                title: l10n.settingsRestorePurchasesTitle,
                onTap: onRestorePurchasesPressed,
              ),
          ],
        );
      },
    );
  }
}
