import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_display.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';

/// Opens a question about the selected cycle and its containing periods.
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
    final colors = context.appColors;
    final body = context.textTheme.body;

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
        child: ClipRect(
          key: ChartKey.cyclePriestCrop,
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 160.w,
                child: LayoutBuilder(
                  builder: (_, constraints) => OverflowBox(
                    alignment: Alignment.topRight,
                    maxHeight: constraints.maxHeight * 3,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Colors.transparent, Color(0xCCFFFFFF)],
                      ).createShader(bounds),
                      child: Assets.images.conversationComposeEmpty.image(
                        key: ChartKey.cyclePriestArt,
                        width: 160.w,
                        height: constraints.maxHeight * 3,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: 80.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.chartCycleAskPriest,
                            key: ChartKey.cyclePriestTitle,
                            style: body.text4.semibold.copyWith(
                              color: colors.text.yellow.primary,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            l10n.chartCycleAskPriestDescription,
                            style: body.text5Intrinsic128.copyWith(
                              color: colors.text.base.whiteSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Icon(
                      Icons.chevron_right,
                      key: ChartKey.cyclePriestChevron,
                      color: colors.text.base.white,
                      size: 22.r,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
