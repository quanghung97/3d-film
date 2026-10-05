import 'package:flutter/material.dart';
import 'package:lifelight/common/display/koota_factor_display.dart';
import 'package:lifelight/common/widgets/app_btn_bg.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

/// One Ashta Koota factor card (Figma `2174:29713`, 358x76): `factor: score/
/// maxScore` over `detail`, straight off [SynastryKootaScore] — no inferred
/// or Figma-sample values.
///
/// Reused by both F-07 tabs: the "highlights" section (F-07a) and the full
/// 8-Koota detail list (F-07b) render the same cards from the same
/// [SynastryAshtaKoota.scores], since the data has no separate "highlight
/// subset" concept to draw a smaller list from.
class SynastryReadingKootaCard extends StatelessWidget {
  const SynastryReadingKootaCard({required this.score, super.key});

  final SynastryKootaScore score;

  @override
  Widget build(BuildContext context) {
    final typography = context.textTheme;
    final colors = context.appColors;

    return Container(
      key: SynastryKey.readingKootaCard(score.vedicFactor.name),
      clipBehavior: Clip.antiAlias,
      // Figma fixes this card's width (358, the full content-column width)
      // because its sample is fixed; a real card's own text is narrower.
      // The explicit width is what makes AppBtnBg stretch across the row
      // rather than shrink to the text column, matching
      // SynastryReadingTightConjunctionsCard/SynastryReadingKootaPanel.
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: AppBtnBg(isDark: true)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthUserWrapper(
                  builder: (context, user) {
                    final l10n = AppLocalizations.of(context)!;

                    return Text(
                      '${score.vedicFactor.displayName(l10n: l10n, mode: user.astrologyMode)}: ${score.score.toCompactLabel}/'
                      '${score.maxScore.toCompactLabel}',
                      key: SynastryKey.readingKootaLabel(
                        score.vedicFactor.name,
                      ),
                      style: typography.body.text4Intrinsic.semibold.copyWith(
                        color: colors.text.yellow.primary,
                      ),
                    );
                  },
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  score.detail,
                  key: SynastryKey.readingKootaDetail(score.vedicFactor.name),
                  style: typography.body.text5Intrinsic128.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
