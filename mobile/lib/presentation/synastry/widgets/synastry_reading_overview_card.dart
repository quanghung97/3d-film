import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_narrative.dart';

/// F-07a synastry overview section (Figma `431:8206`, 358x345): the Lagna
/// (Ascendant) comparison headline and supporting line, bound to
/// [SynastryLagnaComparison] and the resolved partner name — never Figma's
/// sample names/signs — plus the streamed/settled narrative, which Figma
/// hosts inside this parchment card rather than as a separate dark block.
class SynastryReadingOverviewCard extends StatelessWidget {
  const SynastryReadingOverviewCard({
    required this.lagnaComparison,
    required this.partnerName,
    this.resultText,
    this.streamedText,
    this.isStreaming = false,
    super.key,
  });

  final SynastryLagnaComparison lagnaComparison;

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
      // Figma fixes this card's height because its sample data is fixed; a
      // real reading varies, so the card hugs its content. The explicit
      // width is what makes the background stretch across the row rather
      // than shrink to the text column.
      width: double.infinity,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned(
            bottom: 0,
            right: 0,
            child: IgnorePointer(
              child: Assets.images.synastry.imageSynastryOverviewSparkle
                  .image(width: 52.w, height: 104.h),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: 33.r,
              right: AppSpacing.lg,
              bottom: 33.r,
              left: AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.synastryReadingOverviewLabel,
                  key: SynastryKey.readingOverviewLabel,
                  textAlign: TextAlign.center,
                  style: typography.body.text3Intrinsic.copyWith(
                    color: colors.text.darkBlue.primary,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.synastryReadingOverviewHeadline(
                    lagnaComparison.signA,
                    partnerName,
                    lagnaComparison.signB,
                  ),
                  key: SynastryKey.readingOverviewHeadline,
                  textAlign: TextAlign.center,
                  style: typography.body.text3Intrinsic.semibold.copyWith(
                    color: colors.text.darkBlue.primary,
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
                    color: colors.text.muted,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                SynastryReadingNarrative(
                  resultText: resultText,
                  streamedText: streamedText,
                  isStreaming: isStreaming,
                  surface: SynastryNarrativeSurface.light,
                ),
              ],
            ),
          ),
        ],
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
