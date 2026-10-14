import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_display.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_planet_art.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_priest_card.dart';

const _summaryAnimation = Duration(milliseconds: 200);
const _progressAnimation = Duration(milliseconds: 300);

/// Card describing the selected period: art, name, dates, countdown, progress.
class ChartLifeCycleSummary extends StatelessWidget {
  const ChartLifeCycleSummary({
    required this.period,
    required this.mode,
    required this.tier,
    required this.now,
    this.majorPeriod,
    this.subPeriod,
    super.key,
  });

  final ChartLifePeriod period;
  final AstrologyMode mode;
  final TransitDashaTier tier;
  final DateTime now;
  final ChartLifePeriod? majorPeriod;
  final ChartLifePeriod? subPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final phase = period.phaseAt(now);
    final locale = Localizations.localeOf(context);

    final countdown = period.countdown(l10n, now);

    return Container(
      key: ChartKey.cycleSummary,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: AppGradients.lifeCycleGoldWhite,
      ),
      child: Container(
        key: ChartKey.cycleSummarySurface,
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg - 1),
          gradient: AppGradients.lifeCycleBackground,
        ),
        child: AnimatedSize(
          duration: _summaryAnimation,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // One subtree whose fade restarts per period, so the static keys
              // below are never mounted twice mid-transition.
              TweenAnimationBuilder<double>(
                key: ValueKey(period.id),
                tween: Tween(begin: 0, end: 1),
                duration: _summaryAnimation,
                builder: (_, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: _Header(
                  key: ChartKey.cycleSummaryHeader,
                  art: ChartLifeCyclePlanetArt(
                    planet: period.planet,
                    size: 68.r,
                  ),
                  title: Text(
                    period.title(l10n, mode: mode, tier: tier),
                    key: ChartKey.cycleSummaryTitle,
                    style: body.text3.copyWith(color: colors.text.base.white),
                  ),
                  dates: Text(
                    period.dateRange(locale),
                    key: ChartKey.cycleSummaryDates,
                    style: body.text5.copyWith(
                      color: colors.text.base.whiteSecondary,
                    ),
                  ),
                  countdown: Text(
                    countdown,
                    key: ChartKey.cycleCountdown,
                    style: body.text4.copyWith(
                      color: colors.text.yellow.primary,
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              ChartLifeCyclePriestCard(
                period: period,
                mode: mode,
                tier: tier,
                majorPeriod: majorPeriod,
                subPeriod: subPeriod,
              ),
              if (phase == ChartLifePeriodPhase.current) ...[
                SizedBox(height: AppSpacing.lg),
                _Progress(period: period, now: now),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.period, required this.now});

  final ChartLifePeriod period;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final label = context.textTheme.body.text5.copyWith(
      color: colors.text.base.whiteSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3.r),
          child: TweenAnimationBuilder<double>(
            key: ChartKey.cycleProgress,
            tween: Tween(end: period.progressAt(now)),
            duration: _progressAnimation,
            builder: (_, value, _) => Semantics(
              value: '${(value * 100).round()}%',
              child: Container(
                height: 6.h,
                color: colors.border.faint,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    key: ChartKey.cycleProgressFill,
                    decoration: BoxDecoration(
                      gradient: AppGradients.lifeCycleGoldWhite,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.chartCycleElapsedPercent(period.elapsedPercentAt(now)),
                key: ChartKey.cycleElapsed,
                style: label,
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                l10n.chartCycleRemainingPercent(period.remainingPercentAt(now)),
                key: ChartKey.cycleRemaining,
                textAlign: TextAlign.end,
                style: label,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Art, name and dates on the left with the countdown on the right; drops the
/// countdown under the text when the card is too narrow or text is enlarged.
class _Header extends StatelessWidget {
  const _Header({
    required this.art,
    required this.title,
    required this.dates,
    required this.countdown,
    super.key,
  });

  final Widget art;
  final Widget title;
  final Widget dates;
  final Widget countdown;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            SizedBox(height: AppSpacing.xs),
            dates,
          ],
        );
        final wide = constraints.maxWidth >= 300 * scale;
        if (wide) {
          return Row(
            children: [
              art,
              SizedBox(width: AppSpacing.md),
              Expanded(child: text),
              SizedBox(width: AppSpacing.sm),
              Flexible(
                flex: 0,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.28,
                  ),
                  child: countdown,
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                art,
                SizedBox(width: AppSpacing.md),
                Expanded(child: text),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            countdown,
          ],
        );
      },
    );
  }
}
