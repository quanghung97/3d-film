import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

/// F-07a tight-conjunctions section (Figma `2174:29774`, 358x276): one row
/// per [SynastryTightConjunction] off [SynastryFacts.tightConjunctions].
///
/// The section carries no fill or stroke of its own — it reads directly off
/// the screen's dark ground rather than a card surface — so its text takes
/// the light tokens rather than the dark ones a parchment card needs.
///
/// The entity carries only `planetA`, `planetB`, `sign` and `orbDegrees` —
/// there is no backing field for the strength phrase Figma's sample shows
/// next to each row (e.g. "Hấp lực cực mạnh"), so each row's strength phrase
/// is derived from real `orbDegrees` bands (< 1.0° exact, < 3.0° strong,
/// else moderate) rather than invented per-pair copy the data can't support.
///
/// The caller must not mount this for an empty list (see
/// `SynastryReadingScreen`); this widget always renders a card shell once
/// built.
class SynastryReadingTightConjunctionsCard extends StatelessWidget {
  const SynastryReadingTightConjunctionsCard({
    required this.conjunctions,
    required this.mode,
    super.key,
  });

  final List<SynastryTightConjunction> conjunctions;
  final AstrologyMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme;
    final colors = context.appColors;

    return SizedBox(
      key: SynastryKey.readingTightConjunctionsCard,
      // Figma fixes this section's height because its sample data is fixed;
      // a real reading varies, so it hugs its content. The explicit width is
      // what keeps the rows spanning the content column rather than shrinking
      // to the text.
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.synastryReadingTightConjunctionsHeading,
              key: SynastryKey.readingTightConjunctionsHeading,
              textAlign: TextAlign.center,
              // Figma `2174:29775`: 16pt on the dark ground, not the 18pt
              // the parchment card's heading used.
              style: typography.body.text3Intrinsic.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            for (final conjunction in conjunctions) ...[
              _ConjunctionRow(conjunction: conjunction, mode: mode),
              if (conjunction != conjunctions.last)
                SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConjunctionRow extends StatelessWidget {
  const _ConjunctionRow({required this.conjunction, required this.mode});

  final SynastryTightConjunction conjunction;
  final AstrologyMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme;
    final colors = context.appColors;
    final pairId =
        '${conjunction.planetA.wireValue}-${conjunction.planetB.wireValue}';

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${conjunction.planetA.displayName(l10n, mode: mode)}–'
                  '${conjunction.planetB.displayName(l10n, mode: mode)}',
                  key: SynastryKey.readingTightConjunctionPair(pairId),
                  style: typography.body.text4Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${conjunction.sign.displayName(l10n, mode: mode)} '
                  '(${conjunction.orbDegrees.toDegreesLabel})',
                  key: SynastryKey.readingTightConjunctionDetail(pairId),
                  style: typography.body.text5Intrinsic128.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            conjunction.strengthLabel(l10n),
            key: SynastryKey.readingTightConjunctionStrength(pairId),
            style: typography.body.text5Intrinsic128.copyWith(
              color: colors.text.yellow.primary,
            ),
          ),
        ],
      ),
    );
  }
}

extension on SynastryTightConjunction {
  /// The strength phrase for this row, banded off the real [orbDegrees]
  /// rather than invented per-pair copy the data can't support.
  String strengthLabel(AppLocalizations l10n) {
    if (orbDegrees < 1.0) return l10n.synastryConjunctionStrengthExact;
    if (orbDegrees < 3.0) return l10n.synastryConjunctionStrengthStrong;
    return l10n.synastryConjunctionStrengthModerate;
  }
}
