import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_narrative.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_header.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_card.dart';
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
  /// [SynastryReadingNarrative].
  final String? streamedText;
  final bool isStreaming;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = turn.result;
    final typography = context.textTheme;
    final colors = context.appColors;

    return SingleChildScrollView(
      key: SynastryKey.readingScroll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result != null) ...[
            SynastryReadingHeader(result: result, partnerName: partnerName),
            SizedBox(height: AppSpacing.lg),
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
            SizedBox(height: AppSpacing.lg),
          ],
          if (result != null && tabIndex == 1) ...[
            Text(
              l10n.synastryReadingKootaHeading,
              key: SynastryKey.readingKootaHeading,
              style: typography.body.text3Intrinsic.semibold.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            for (final score in result.ashtaKoota.scores) ...[
              SynastryReadingKootaCard(score: score),
              SizedBox(height: AppSpacing.sm),
            ],
          ] else ...[
            SynastryReadingNarrative(
              turn: turn,
              streamedText: streamedText,
              isStreaming: isStreaming,
            ),
            if (result != null) ...[
              SizedBox(height: AppSpacing.lg),
              Text(
                l10n.synastryReadingHighlightsHeading,
                key: SynastryKey.readingHighlightsHeading,
                style: typography.body.text3Intrinsic.semibold.copyWith(
                  color: colors.text.base.white,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              for (final score in result.ashtaKoota.scores) ...[
                SynastryReadingKootaCard(score: score),
                SizedBox(height: AppSpacing.sm),
              ],
              if (result.synastry.tightConjunctions.isNotEmpty) ...[
                SynastryReadingTightConjunctionsCard(
                  conjunctions: result.synastry.tightConjunctions,
                ),
                SizedBox(height: AppSpacing.sm),
              ],
              SynastryReadingOverviewCard(
                lagnaComparison: result.synastry.lagnaComparison,
                partnerName: partnerName ?? l10n.synastryPartnerChartLabel,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
