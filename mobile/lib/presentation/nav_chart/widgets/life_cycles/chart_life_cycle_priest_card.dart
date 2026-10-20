import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_ask_priest_button.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_display.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';

/// Compact ornate question action from Figma 2449:18342.
class ChartLifeCyclePriestCard extends StatelessWidget {
  const ChartLifeCyclePriestCard({
    required this.period,
    required this.mode,
    required this.tier,
    this.majorPeriod,
    this.subPeriod,
    super.key,
  });

  final ChartLifePeriod period;
  final AstrologyMode mode;
  final TransitDashaTier tier;
  final ChartLifePeriod? majorPeriod;
  final ChartLifePeriod? subPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meaning = period.meaningText(Localizations.localeOf(context));
    return AppAskPriestButton(
      label: l10n.chartCycleAskPriest,
      actionKey: ChartKey.cycleAskPriest,
      artKey: ChartKey.cyclePriestArt,
      titleKey: ChartKey.cyclePriestTitle,
      onPressed: () => context.go(
        Routes.conversationDraft,
        extra: ConversationDraftArgs(
          quote: CreateConversationInput.quoteFromSelection(
            '${period.title(l10n, mode: mode, tier: tier)}\n'
            '${period.dateRange(Localizations.localeOf(context))}'
            '${meaning == null ? '' : '\n\n$meaning'}',
          ),
          question: period.askPriestQuestion(
            l10n,
            Localizations.localeOf(context),
            mode: mode,
            tier: tier,
            majorPeriod: majorPeriod,
            subPeriod: subPeriod,
          ),
          mode: mode,
          submitImmediately: true,
        ),
      ),
    );
  }
}
