import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_narrative.dart';

/// F-07a synastry overview section (Figma `2174:29798`, 358x916): the Lagna
/// (Ascendant) comparison headline and supporting line, bound to
/// [SynastryLagnaComparison] and the resolved partner name — never Figma's
/// sample names/signs — plus the streamed/settled narrative.
///
/// The section carries no fill or stroke of its own: it reads directly off
/// the screen's dark ground, so every line takes `tx-base-white` rather than
/// the dark text the retired parchment card needed. The corner sparkle moved
/// out with that card — in this layout it is a standalone centred ornament
/// one level up (`2174:29797`), a sibling of this section.
class SynastryReadingOverviewCard extends StatelessWidget {
  const SynastryReadingOverviewCard({
    required this.lagnaComparison,
    required this.partnerName,
    required this.mode,
    this.resultText,
    this.streamedText,
    this.isStreaming = false,
    super.key,
  });

  final SynastryLagnaComparison lagnaComparison;
  final AstrologyMode mode;

  /// The saved partner's name, already resolved upstream, or a generic
  /// fallback label when it could not be resolved (mirrors
  /// `SynastryReadingHeader`'s own fallback).
  final String partnerName;

  /// The settled narrative once streaming has finished (or never started).
  /// See [SynastryReadingNarrative].
  final String? resultText;

  /// The narrative revealed so far by the live stream; see
  /// [SynastryReadingNarrative].
  final String? streamedText;

  /// Whether more deltas can still arrive for [streamedText].
  final bool isStreaming;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme;
    final colors = context.appColors;
    final relationship = lagnaComparison.sameSign
        ? l10n.synastryReadingLagnaSameSign
        : lagnaComparison.lordRelationship.displayName(l10n);

    return SizedBox(
      key: SynastryKey.readingOverviewCard,
      // The explicit width is what keeps the block spanning the content
      // column rather than shrinking to its text.
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.synastryReadingOverviewLabel,
              key: SynastryKey.readingOverviewLabel,
              textAlign: TextAlign.center,
              style: typography.body.text3Intrinsic.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              l10n.synastryReadingOverviewHeadline(
                lagnaComparison.signA.displayName(l10n, mode: mode),
                partnerName,
                lagnaComparison.signB.displayName(l10n, mode: mode),
              ),
              key: SynastryKey.readingOverviewHeadline,
              textAlign: TextAlign.center,
              style: typography.body.text3Intrinsic.medium.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              l10n.synastryReadingOverviewSupportingLine(
                partnerName,
                relationship,
              ),
              key: SynastryKey.readingOverviewSupportingLine,
              textAlign: TextAlign.center,
              style: typography.body.text4Intrinsic.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            SynastryReadingNarrative(
              resultText: resultText,
              streamedText: streamedText,
              isStreaming: isStreaming,
              surface: SynastryNarrativeSurface.dark,
            ),
          ],
        ),
      ),
    );
  }
}

extension on SynastryLordRelationship {
  String displayName(AppLocalizations l10n) => switch (this) {
    SynastryLordRelationship.same => l10n.synastryLordRelationshipSame,
    SynastryLordRelationship.friend => l10n.synastryLordRelationshipFriend,
    SynastryLordRelationship.enemy => l10n.synastryLordRelationshipEnemy,
    SynastryLordRelationship.neutral => l10n.synastryLordRelationshipNeutral,
  };
}
