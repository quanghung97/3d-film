import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// One saved partner in the profile history list.
class SynastryProfileCard extends StatelessWidget {
  const SynastryProfileCard({
    required this.profile,
    required this.turn,
    required this.onSelect,
    super.key,
  });

  final SynastryProfile profile;
  final SynastryTurn? turn;
  final VoidCallback onSelect;

  String _intentLabel(
    AppLocalizations l10n,
    SynastryRelationshipIntent intent,
  ) => switch (intent) {
    SynastryRelationshipIntent.love => l10n.synastryIntentLove,
    SynastryRelationshipIntent.friendship => l10n.synastryIntentFriendship,
    SynastryRelationshipIntent.partnership => l10n.synastryIntentPartnership,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final colors = context.appColors;
    final enabled = profile.status != SynastryProfileStatus.locked;
    final reading = turn;
    final metaStyle = typography.body.text5Intrinsic128.copyWith(
      color: colors.text.base.white.withValues(alpha: 0.8),
    );

    return InkWell(
      key: SynastryKey.profile(profile.id),
      onTap: enabled ? onSelect : null,
      child: Stack(
        children: [
          Positioned.fill(child: AppCardBg.dark()),
          Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SynastryAvatar(
                  width: 44.r,
                  sign: DateTime.parse(profile.birthDate).tropicalSunSign(),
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
                        style: typography.body.text4Intrinsic.semibold.copyWith(
                          color: colors.text.base.white,
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${_intentLabel(l10n, reading?.relationshipIntent ?? SynastryRelationshipIntent.love)}${reading == null ? '' : ' · '}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: metaStyle,
                            ),
                          ),
                          if (reading != null)
                            Text(
                              reading.status == SynastryTurnStatus.pending
                                  ? l10n.synastryReadingPendingLabel
                                  : reading.createdAt.toDDMMYYYY,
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
