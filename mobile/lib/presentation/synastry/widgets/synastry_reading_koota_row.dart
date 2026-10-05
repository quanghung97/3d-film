import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/display/koota_factor_display.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

/// One compact Ashta Koota row inside `SynastryReadingKootaPanel` (Figma
/// `2174:29856`, 334x27): the factor name and `score/maxScore` over a 4pt
/// progress bar, straight off [SynastryKootaScore].
///
/// A full score (Figma `2174:29880` Yoni 4/4, `2174:29901` Nadi 8/8) paints
/// both the name and the score in `tx-yellow-primary` over the subtle gold
/// bar fill; every other score reads white on the row's dark ground, with
/// its score at 80% and a flat `stroke-color 2` bar fill.
///
/// Figma binds those two nodes to `tx-chip-select` (#A5734A), which measures
/// 4.74:1 against the dark ground — the tightest contrast on the screen, on
/// the screen's smallest text. The yellow is the same gold family and reaches
/// 14.8:1, so the full-score rows use it instead.
class SynastryReadingKootaRow extends StatelessWidget {
  const SynastryReadingKootaRow({required this.score, super.key});

  final SynastryKootaScore score;

  @override
  Widget build(BuildContext context) {
    final typography = context.textTheme;
    final colors = context.appColors;
    final isFullScore = score.maxScore > 0 && score.score == score.maxScore;
    final fraction = score.maxScore == 0
        ? 0.0
        : (score.score / score.maxScore).clamp(0, 1).toDouble();

    final scoreText = Text(
      '${score.score.toCompactLabel}/${score.maxScore.toCompactLabel}',
      key: SynastryKey.readingKootaRowScore(score.vedicFactor.name),
      style: typography.body.text4.copyWith(
        height: 1.3.h,
        color: isFullScore
            ? colors.text.yellow.primary
            : colors.text.base.whiteSecondary,
      ),
    );

    final l10n = AppLocalizations.of(context)!;

    return Column(
      key: SynastryKey.readingKootaRow(score.vedicFactor.name),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Flexible, not a bare Text: the row has a hard width, and a
            // long localized factor name would otherwise overflow it rather
            // than shrink. The score keeps its intrinsic size.
            Flexible(
              child: AuthUserWrapper(
                builder: (context, user) => Text(
                  score.vedicFactor.displayName(
                    l10n: l10n,
                    mode: user.astrologyMode,
                  ),
                  key: SynastryKey.readingKootaRowName(score.vedicFactor.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: typography.body.text4.copyWith(
                    fontSize: 13.sp,
                    color: isFullScore
                        ? colors.text.yellow.primary
                        : colors.text.base.white,
                  ),
                ),
              ),
            ),
            scoreText,
          ],
        ),
        // Figma `461:9672` uses a 6pt gap between the name/score row and the
        // progress bar; there is no matching AppSpacing token (xs=4, sm=8),
        // so this is a literal responsive value.
        SizedBox(height: 6.h),
        SizedBox(
          width: double.infinity,
          height: 4.h,
          child: Stack(
            children: [
              // Track — Figma `2174:29861` keeps the same `stroke-color 3`
              // groove behind every row, full score or not.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.stroke.strokeColor3,
                    borderRadius: BorderRadius.circular(AppRadius.xxs),
                  ),
                ),
              ),

              // Progress — a full score (`2174:29886`) swaps the flat
              // `stroke-color 2` fill for the subtle gold gradient.
              Positioned.fill(
                child: FractionallySizedBox(
                  key: SynastryKey.readingKootaRowBar(score.vedicFactor.name),
                  alignment: Alignment.centerLeft,
                  widthFactor: fraction,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isFullScore ? null : colors.stroke.strokeColor2,
                      gradient: isFullScore
                          ? AppGradients.subtleCardBorder
                          : null,
                      borderRadius: BorderRadius.circular(AppRadius.xxs),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
