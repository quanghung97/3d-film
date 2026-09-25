import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_list/widgets/synastry_profile_card.dart';

/// Saved-partner list and the profile-cap banner.
class SynastryProfileList extends StatelessWidget {
  const SynastryProfileList({
    required this.state,
    required this.onSelect,
    super.key,
  });

  final SynastryWorkflowState state;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final colors = context.appColors;
    final wallet = state.wallet;

    return Column(
      key: SynastryKey.profileList,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.synastryHistoryTitle,
          key: SynastryKey.profileListHeading,
          style: typography.body.text3Intrinsic.semibold.copyWith(
            color: colors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        for (final profile in state.profiles)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: SynastryProfileCard(
              profile: profile,
              turn: state.latestTurnFor(profile.id),
              onSelect: () => onSelect(profile.id),
            ),
          ),
        if (wallet != null && !wallet.canCreateProfile) ...[
          20.verticalSpace,
          Text(
            wallet.tier == SynastryTier.pro
                ? l10n.synastryProfileCapPro(wallet.profileCap)
                : l10n.synastryProfileCapFree(wallet.profileCap),
            key: SynastryKey.profileCapBanner,
            textAlign: .center,
            style: typography.body.text5Intrinsic128.medium.copyWith(
              color: colors.text.base.white,
            ),
          ),
        ],
      ],
    );
  }
}
