import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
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
    return Semantics(
      button: true,
      label: l10n.chartCycleAskPriest,
      child: InkWell(
        key: ChartKey.cycleAskPriest,
        onTap: () => context.push<void>(
          Routes.conversationDraft,
          extra: ConversationDraftArgs(
            quote: CreateConversationInput.quoteFromSelection(
              '${period.title(l10n, mode: mode, tier: tier)}\n'
              '${period.dateRange(Localizations.localeOf(context))}',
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 202, minHeight: 48),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                top: 1,
                bottom: 1,
                child: Assets.images.lifeCycles.askPriestBackground.svg(
                  key: ChartKey.cyclePriestArt,
                  fit: BoxFit.fill,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 13,
                ),
                child: ShaderMask(
                  shaderCallback: AppGradients.lifeCycleActionText.createShader,
                  blendMode: BlendMode.srcIn,
                  child: Text(
                    l10n.chartCycleAskPriest,
                    key: ChartKey.cyclePriestTitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.body.text3Intrinsic.medium,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
