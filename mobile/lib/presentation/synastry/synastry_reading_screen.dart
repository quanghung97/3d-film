import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/paywall/entities/paywall_result.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_locked_remainder.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_header.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_locked_state.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_overview_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_tight_conjunctions_card.dart';

/// F-07 (`431:8136` overview / `461:9427` Koota detail): the opened Synastry
/// reading, pushed once F-06's envelope opens it (see [SynastryReadingArgs]
/// and the router wiring in `app_router.dart`).
///
/// Takes the already-opened [turn] directly rather than reading it off
/// `SynastryTurnOpenCubit`: that cubit's whole responsibility is the single
/// "open this turn" command/response round trip for F-06 (see its own doc
/// comment), and this screen has no further command to send it and no
/// loading/error state of its own — coupling it to that cubit would pull in
/// a controller whose lifetime and failure semantics belong to a different
/// screen, for state this screen only needs to read once. [turn] is a plain
/// immutable domain entity, not a DTO, so passing it directly keeps this
/// screen's dependency to exactly the data it renders (mirrors
/// `journalDetail`, which takes its `JournalEntry` the same way because it
/// also never re-fetches).
///
/// [turn.contentAccess] alone decides what renders — never a local guess:
/// `full` shows everything, `teaser` shows only the already-truncated
/// narrative plus the sell block, and anything else (`locked`, or the
/// theoretically-unreachable `sealed`/null after an open) shows no reading
/// content at all.
class SynastryReadingScreen extends StatefulWidget {
  const SynastryReadingScreen({
    required this.turn,
    this.partnerName,
    super.key,
  });

  final SynastryTurn turn;

  /// The saved partner's name, already resolved upstream (letters inbox /
  /// F-06), or null when it could not be resolved.
  final String? partnerName;

  @override
  State<SynastryReadingScreen> createState() => _SynastryReadingScreenState();
}

class _SynastryReadingScreenState extends State<SynastryReadingScreen> {
  int _tabIndex = 0;

  Future<void> _handleUpgrade(BuildContext context) async {
    final result = await context.push<PaywallResult>(Routes.paywall);
    final verified = result?.verified ?? false;
    if (verified && context.mounted) {
      // This screen holds a snapshot of the turn from before the upgrade and
      // has no way to refresh it in place (Q-5-style: no re-fetch), so send
      // the reader back to the inbox, focused on this same letter, to open
      // it again and see the now-unlocked content.
      context.go(Routes.synastryLettersPath(widget.turn.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final turn = widget.turn;

    return AppScaffold(
      key: SynastryKey.readingScreen,
      title: l10n.synastryReadingScreenTitle,
      paddingAll: EdgeInsets.zero,
      paddingAppBar: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: switch (turn.contentAccess) {
          SynastryContentAccess.full => _fullReading(context, l10n, turn),
          SynastryContentAccess.teaser => _teaserReading(turn),
          SynastryContentAccess.locked ||
          SynastryContentAccess.sealed ||
          null => SynastryReadingLockedState(
            onUpgrade: () => _handleUpgrade(context),
          ),
        },
      ),
    );
  }

  Widget _teaserReading(SynastryTurn turn) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStreamingMarkdown(
            key: SynastryKey.readingNarrative,
            text: turn.resultText ?? '',
            revealText: false,
            styleSheet: _narrativeStyle(context),
          ),
          SizedBox(height: AppSpacing.lg),
          SynastryLockedRemainder(onUpgrade: () => _handleUpgrade(context)),
        ],
      ),
    );
  }

  /// The narrative renders on the tab's dark ground, but
  /// [AppStreamingMarkdown]'s default sheet colours text for the light
  /// parchment surface it was built for, which leaves it all but invisible
  /// here. Mirrors `home_life_map_domain_content.dart`'s heading treatment.
  MarkdownStyleSheet _narrativeStyle(BuildContext context) {
    final colors = context.appColors;
    final body = AppTypography.of(context).body.text4Intrinsic.copyWith(
      color: colors.text.base.white,
      height: 1.4,
    );
    final heading = body.copyWith(fontWeight: FontWeight.w600);

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      h1: heading.copyWith(fontSize: body.fontSize! * 1.15),
      h2: heading.copyWith(fontSize: body.fontSize! * 1.08),
      h3: heading,
      h4: heading,
      h5: heading,
      h6: heading,
      h1Padding: EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      h2Padding: EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      h3Padding: EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      strong: body.copyWith(fontWeight: FontWeight.w600),
      em: body.copyWith(fontStyle: FontStyle.italic),
      listBullet: body,
    );
  }

  Widget _fullReading(
    BuildContext context,
    AppLocalizations l10n,
    SynastryTurn turn,
  ) {
    final result = turn.result;
    final typography = context.textTheme;
    final colors = context.appColors;

    return SingleChildScrollView(
      key: SynastryKey.readingScroll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result != null) ...[
            SynastryReadingHeader(
              result: result,
              partnerName: widget.partnerName,
            ),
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
              selectedIndex: _tabIndex,
              onChanged: (index) => setState(() => _tabIndex = index),
            ),
            SizedBox(height: AppSpacing.lg),
          ],
          if (result != null && _tabIndex == 1) ...[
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
            AppStreamingMarkdown(
              key: SynastryKey.readingNarrative,
              text: turn.resultText ?? '',
              revealText: false,
              styleSheet: _narrativeStyle(context),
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
                partnerName:
                    widget.partnerName ?? l10n.synastryPartnerChartLabel,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// GoRouter `extra` for `Routes.synastryReading`: the already-opened turn
/// plus the partner name already resolved upstream, carried forward so this
/// screen never re-fetches (mirrors `journalDetail`'s required `extra`, and
/// [SynastrySealedEnvelopeArgs] one screen back).
class SynastryReadingArgs {
  const SynastryReadingArgs({required this.turn, this.partnerName});

  final SynastryTurn turn;
  final String? partnerName;
}
