import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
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
      key: SynastryKey.readingKootaRowScore(score.vedicFactor.name),
      style: typography.body.text4.copyWith(
        height: 1.3.h,
        color: isFullScore
            ? colors.text.chipSelected
            : colors.text.darkBlue.primary,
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
            AuthUserWrapper(
              builder: (context, user) => Text(
                score.vedicFactor.displayName(
                  l10n: l10n,
                  mode: user.astrologyMode,
                ),
                key: SynastryKey.readingKootaRowName(score.vedicFactor.name),
                style: typography.body.text4.copyWith(
                  fontSize: 13.sp,
                  color: isFullScore
                      ? colors.text.chipSelected
                      : colors.text.darkBlue.primary,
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
              // Track
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isFullScore ? null : colors.stroke.strokeColor3,
                    gradient: isFullScore
                        ? const LinearGradient(
                            colors: [Color(0xFFA5734A), Color(0xFFE0B177)],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(AppRadius.xxs),
                  ),
                ),
              ),

              // Progress
              if (!isFullScore)
                Positioned.fill(
                  child: FractionallySizedBox(
                    key: SynastryKey.readingKootaRowBar(score.vedicFactor.name),
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isFullScore ? null : colors.stroke.strokeColor2,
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
