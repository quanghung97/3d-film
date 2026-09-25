import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_divider_ornament.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_narrative.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_header.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_panel.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_overview_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_tight_conjunctions_card.dart';

/// Full Synastry reading with the overview and Ashta Koota tabs.
class SynastryReadingFull extends StatelessWidget {
  const SynastryReadingFull({
    required this.turn,
    required this.partnerName,
    required this.tabIndex,
    required this.onTabChanged,
    this.streamedText,
    this.isStreaming = false,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = turn.result;

    return SingleChildScrollView(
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
                ),
                AppSegmentedTabItem(
                  label: l10n.synastryReadingTabScore,
                  itemKey: SynastryKey.readingKootaTab,
                ),
              ],
              selectedIndex: tabIndex,
              onChanged: onTabChanged,
            ),
            SizedBox(height: AppSpacing.xl),
            if (tabIndex == 1) ...[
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
                SizedBox(height: AppSpacing.xl),
                SynastryReadingTightConjunctionsCard(
                  conjunctions: result.synastry.tightConjunctions,
                ),
              ],
              SizedBox(height: AppSpacing.xl),
              SynastryReadingOverviewCard(
                lagnaComparison: result.synastry.lagnaComparison,
                partnerName: partnerName ?? l10n.synastryPartnerChartLabel,
                resultText: turn.resultText,
                streamedText: streamedText,
                isStreaming: isStreaming,
              ),
            ],
          ] else
            // `SynastryTurnResponse.toEntity` maps `result: full ?
            // result?.toEntity() : null`, so a `full` turn can arrive with a
            // narrative but no structured result. Every section above is keyed
            // off `result`; the narrative is not, and it is the content the
            // reader actually paid for, so it still renders on the tab's own
            // dark ground rather than vanishing with the rest.
            SynastryReadingNarrative(
              resultText: turn.resultText,
              streamedText: streamedText,
              isStreaming: isStreaming,
            ),
        ],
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
