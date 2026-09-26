import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// One S-10-02 inbox row: metadata only. Never pass this widget
/// [SynastryTurn.resultText], [SynastryTurn.result] or
/// [SynastryTurn.dashaTimeline] — it has no parameter for them and never
/// reads them off [turn], so a sealed/locked row cannot leak content.
class SynastryLetterRow extends StatelessWidget {
  const SynastryLetterRow({
    required this.turn,
    required this.partnerName,
    required this.isFocused,
    required this.onTap,
    super.key,
  });

  final SynastryTurn turn;

  /// The saved partner's name, or null when it could not be resolved.
  final String? partnerName;
  final bool isFocused;
  final ValueChanged<SynastryTurn> onTap;

  String _intentLabel(AppLocalizations l10n) =>
      switch (turn.relationshipIntent) {
        SynastryRelationshipIntent.love => l10n.synastryIntentLove,
        SynastryRelationshipIntent.friendship => l10n.synastryIntentFriendship,
        SynastryRelationshipIntent.partnership =>
          l10n.synastryIntentPartnership,
      };

  String _headline(AppLocalizations l10n, String name) {
    final intent = _intentLabel(l10n);
    if (turn.status == SynastryTurnStatus.answeredSealed) {
      return l10n.synastryLetterSealedPreview(intent, name);
    }
    return '$name · $intent';
  }

  String _stateLabel(AppLocalizations l10n) => switch (turn.status) {
    SynastryTurnStatus.answeredSealed => l10n.synastryLetterStateSealed,
    SynastryTurnStatus.answeredOpened => l10n.synastryLetterStateOpened,
    SynastryTurnStatus.answeredLocked => l10n.synastryLetterStateLocked,
    // The bloc never lists a turn in another status; this only guards
    // against an unforeseen value getting to the row.
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = context.textTheme;
    final locale = Localizations.localeOf(context);
    final name = partnerName ?? l10n.synastryPartnerChartLabel;

    return GestureDetector(
      onTap: () => onTap(turn),
      child: Container(
        width: double.infinity,
        key: SynastryKey.letter(turn.id),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: isFocused
              ? Border.all(color: colors.text.yellow.primary, width: 2)
              : null,
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: AppCardBg(isActive: true)),
            Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _headline(l10n, name),
                    key: SynastryKey.letterHeadline(turn.id),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: typography.body.text4Intrinsic.semibold.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    turn.createdAt.toLongDate(locale),
                    style: typography.body.text5Intrinsic128.copyWith(
                      color: colors.text.muted,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    _stateLabel(l10n),
                    key: SynastryKey.letterState(turn.id),
                    style: typography.body.text5Intrinsic128.copyWith(
                      color: colors.text.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
