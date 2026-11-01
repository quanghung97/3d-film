import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_segmented_tabs.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';
import 'package:astara/presentation/synastry/widgets/synastry_reading_divider_ornament.dart';
import 'package:astara/presentation/synastry/reading/widgets/synastry_reading_narrative.dart';
import 'package:astara/presentation/synastry/widgets/synastry_reading_header.dart';
import 'package:astara/presentation/synastry/widgets/synastry_reading_koota_card.dart';
import 'package:astara/presentation/synastry/widgets/synastry_reading_koota_panel.dart';
import 'package:astara/presentation/synastry/widgets/synastry_reading_overview_card.dart';
import 'package:astara/presentation/synastry/widgets/synastry_reading_tight_conjunctions_card.dart';

/// Full Synastry reading with the overview and Ashta Koota tabs.
class SynastryReadingFull extends StatelessWidget {
  const SynastryReadingFull({
    required this.turn,
    required this.partnerName,
    required this.tabIndex,
    required this.onTabChanged,
    this.streamedText,
    this.isStreaming = false,
    this.isTurnDone = false,
    super.key,
  });

  final SynastryTurn turn;
  final String? partnerName;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;

  /// Narrative revealed so far by the live stream; see
  /// `SynastryReadingOverviewCard`, which now hosts the narrative.
  final String? streamedText;
  final bool isStreaming;

  /// Whether the stream has emitted its terminal `done` frame.
  final bool isTurnDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = turn.result;
    if (turn.contentAccess == SynastryContentAccess.preview) {
      return SingleChildScrollView(
        key: SynastryKey.readingScroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (result != null) ...[
              SynastryReadingHeader(result: result, partnerName: partnerName),
              SizedBox(height: AppSpacing.xl),
              for (final score in result.ashtaKoota.scores) ...[
                SynastryReadingKootaCard(score: score),
                SizedBox(height: AppSpacing.sm),
              ],
            ],
            AppButton(
              buttonKey: SynastryKey.readingUnlockButton,
              onPressed: () => context.push(Routes.paywall),
              label: l10n.synastryLockedUnlockButton,
            ),
          ],
        ),
      );
    }

    final hasNarrative =
        (streamedText?.trim().isNotEmpty ?? false) ||
        (turn.resultText?.trim().isNotEmpty ?? false);
    final reading = SingleChildScrollView(
      key: SynastryKey.readingScroll,
      child: Column(
        children: [
          if (result != null) ...[
            SynastryReadingHeader(result: result, partnerName: partnerName),
            SizedBox(height: AppSpacing.xl),
            AppSegmentedTabs(
              items: [
                AppSegmentedTabItem(
                  label: l10n.synastryReadingTabOverview,
                  itemKey: SynastryKey.readingOverviewTab,
                  isExpanded: true,
                ),
                AppSegmentedTabItem(
                  label: l10n.synastryReadingTabScore,
                  itemKey: SynastryKey.readingKootaTab,
                  isExpanded: true,
                ),
              ],
              selectedIndex: tabIndex,
              onChanged: onTabChanged,
            ),
            SizedBox(height: AppSpacing.xl),
            if (tabIndex == 1) ...[
              //* CHI TIẾT 8-KOOTA
              _SectionHeading(
                text: l10n.synastryReadingKootaHeading,
                headingKey: SynastryKey.readingKootaHeading,
              ),
              SizedBox(height: AppSpacing.xl),
              SynastryReadingKootaPanel(scores: result.ashtaKoota.scores),
              if (turn.dashaTimeline != null) ...[
                SizedBox(height: AppSpacing.xl),
                SynastryDashaTimelineCard(timeline: turn.dashaTimeline!),
              ],
            ] else ...[
              //* ĐIỂM NHẤN PHÂN TÍCH
              _SectionHeading(
                text: l10n.synastryReadingHighlightsHeading,
                headingKey: SynastryKey.readingHighlightsHeading,
              ),
              SizedBox(height: AppSpacing.xl),
              Column(
                children: [
                  for (final score in result.ashtaKoota.scores) ...[
                    SynastryReadingKootaCard(score: score),
                    if (score != result.ashtaKoota.scores.last)
                      SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              const SynastryReadingDividerOrnament(),
              if (result.synastry.tightConjunctions.isNotEmpty) ...[
                //* HỘI TINH SÁT PHÂN TÍCH
                SizedBox(height: AppSpacing.xl),
                SynastryReadingTightConjunctionsCard(
                  conjunctions: result.synastry.tightConjunctions,
                  mode: result.mode,
                ),
              ],
              //* Overview Sparkle: the standalone centred ornament between
              //* the conjunctions section and the overview (Figma
              //* `2174:29797`, 52x104).
              SizedBox(height: AppSpacing.xl),
              Assets.images.synastry.imageSynastryOverviewSparkle.image(
                key: SynastryKey.readingOverviewSparkle,
                width: 52.w,
                height: 104.h,
              ),
              SizedBox(height: AppSpacing.xl),
              if (result.synastry.lagnaComparison case final comparison?)
                SynastryReadingOverviewCard(
                  lagnaComparison: comparison,
                  partnerName: partnerName ?? l10n.synastryPartnerChartLabel,
                  mode: result.mode,
                  resultText: turn.resultText,
                  streamedText: streamedText,
                  isStreaming: isStreaming,
                ),
            ],
          ] else if (!isTurnDone && !hasNarrative)
            const _ReadingLoadingSkeleton()
          else
            // `SynastryTurnResponse.toEntity` maps `result: full ?
            // result?.toEntity() : null`, so a `full` turn can arrive with a
            // narrative but no structured result. Every section above is keyed
            // off `result`; the narrative is not, and it is the content the
            // reader is entitled to, so it still renders on the tab's own
            // dark ground rather than vanishing with the rest.
            SynastryReadingNarrative(
              resultText: turn.resultText,
              streamedText: streamedText,
              isStreaming: isStreaming,
              surface: SynastryNarrativeSurface.dark,
            ),
        ],
      ),
    );

    if (isTurnDone) return reading;

    return AppShimmerV2(key: SynastryKey.readingShimmer, child: reading);
  }
}

class _ReadingLoadingSkeleton extends StatelessWidget {
  const _ReadingLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: SynastryKey.readingSkeleton,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SkeletonBlock(height: 184),
        SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            const Expanded(child: _SkeletonBlock(height: 44)),
            SizedBox(width: AppSpacing.sm),
            const Expanded(child: _SkeletonBlock(height: 44)),
          ],
        ),
        SizedBox(height: AppSpacing.xl),
        const _SkeletonBlock(height: 24, width: 150),
        SizedBox(height: AppSpacing.lg),
        const _SkeletonBlock(height: 88),
        SizedBox(height: AppSpacing.sm),
        const _SkeletonBlock(height: 88),
        SizedBox(height: AppSpacing.sm),
        const _SkeletonBlock(height: 88),
        SizedBox(height: AppSpacing.xl),
        const _SkeletonBlock(height: 220),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

/// A section heading (Figma `454:8550`/`461:9476`): yellow, semibold, and
/// full-width/left-aligned even though the enclosing content column centers
/// its other children.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.text, required this.headingKey});

  final String text;
  final Key headingKey;

  @override
  Widget build(BuildContext context) {
    final typography = context.textTheme;
    final colors = context.appColors;

    return SizedBox(
      width: double.infinity,
      child: Text(
        text,
        key: headingKey,
        style: typography.body.text3Intrinsic.semibold.copyWith(
          color: colors.text.yellow.primary,
        ),
      ),
    );
  }
}
