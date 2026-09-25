import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

/// One compact Ashta Koota row inside `SynastryReadingKootaPanel` (Figma
/// `461:9672`, 326x27): the factor name and `score/maxScore` over a 4pt
/// progress bar, straight off [SynastryKootaScore].
///
/// A full score (Figma `461:9693` Yoni 4/4, `461:9721` Nadi 8/8) uses the
/// gold gradient for the score and bar fill and the chip-selected color for
/// the name; every other score uses the muted palette.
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
      key: SynastryKey.readingKootaRowScore(score.factor),
      style: typography.body.text5Intrinsic128.copyWith(
        color: isFullScore ? null : colors.text.placeholder,
      ),
    );

    return Column(
      key: SynastryKey.readingKootaRow(score.factor),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              score.factor,
              key: SynastryKey.readingKootaRowName(score.factor),
              style: typography.body.text4Intrinsic.copyWith(
                fontSize: 13.sp,
                color: isFullScore
                    ? colors.chip.selectedText
                    : colors.text.darkBlue.primary,
              ),
            ),
            if (isFullScore)
              TextGradient(
                gradient: AppGradients.primaryBorder,
                child: scoreText,
              )
            else
              scoreText,
          ],
        ),
        // Figma `461:9672` uses a 6pt gap between the name/score row and the
        // progress bar; there is no matching AppSpacing token (xs=4, sm=8),
        // so this is a literal responsive value.
        SizedBox(height: 6.h),
        SizedBox(
          height: 4.h,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.stroke.strokeColor3,
                    borderRadius: BorderRadius.circular(AppRadius.xxs),
                  ),
                ),
              ),
              FractionallySizedBox(
                key: SynastryKey.readingKootaRowBar(score.factor),
                alignment: Alignment.centerLeft,
                widthFactor: fraction,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isFullScore ? null : colors.border.secondary,
                    gradient: isFullScore ? AppGradients.primaryBorder : null,
                    borderRadius: BorderRadius.circular(AppRadius.xxs),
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
