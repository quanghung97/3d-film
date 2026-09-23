import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/tropical_sun_sign.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// F-03: the saved-partner list heading, one card per partner, and the
/// profile-cap banner that explains why no more partners can be added.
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
            child: _ProfileCard(
              profile: profile,
              turn: state.latestTurnFor(profile.id),
              onSelect: () => onSelect(profile.id),
            ),
          ),
        if (wallet != null && !wallet.canCreateProfile)
          Text(
            wallet.tier == SynastryTier.pro
                ? l10n.synastryProfileCapPro(wallet.profileCap)
                : l10n.synastryProfileCapFree(wallet.profileCap),
            key: SynastryKey.profileCapBanner,
            style: typography.body.text5Intrinsic128.copyWith(
              color: colors.text.yellow.primary,
            ),
          ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.turn,
    required this.onSelect,
  });

  final SynastryProfile profile;
  final SynastryTurn? turn;
  final VoidCallback onSelect;

  String _intentLabel(AppLocalizations l10n, SynastryRelationshipIntent intent) =>
      switch (intent) {
        SynastryRelationshipIntent.love => l10n.synastryIntentLove,
        SynastryRelationshipIntent.friendship => l10n.synastryIntentFriendship,
        SynastryRelationshipIntent.partnership => l10n.synastryIntentPartnership,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final colors = context.appColors;
    final locale = Localizations.localeOf(context);
    final enabled = profile.status != SynastryProfileStatus.locked;
    final metaStyle = typography.body.text5Intrinsic128.copyWith(
      color: colors.text.muted,
    );

    return InkWell(
      key: SynastryKey.profile(profile.id),
      onTap: enabled ? onSelect : null,
      child: Stack(
        children: [
          const Positioned.fill(child: AppCardBg(isActive: true)),
          Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SynastryAvatar(
                  width: 44.r,
                  sign: tropicalSunSign(DateTime.parse(profile.birthDate)),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typography.body.text4Intrinsic.semibold
                            .copyWith(color: colors.text.darkBlue.primary),
                      ),
                      if (turn != null)
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${_intentLabel(l10n, turn!.relationshipIntent)} · ',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: metaStyle,
                              ),
                            ),
                            Text(
                              turn!.status == SynastryTurnStatus.pending
                                  ? l10n.synastryReadingPendingLabel
                                  : turn!.createdAt.toLongDate(locale),
                              key: SynastryKey.profileStatus(profile.id),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: metaStyle,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  // Figma F-03 chevron stroke has no bound token.
                  color: const Color(0xFFE5C185),
                  size: 20.r,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
