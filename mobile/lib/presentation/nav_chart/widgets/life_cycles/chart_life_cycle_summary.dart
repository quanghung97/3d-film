import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_display.dart';

/// Dates and countdown; the owning carousel supplies synchronized swipe motion.
class ChartLifeCycleSummary extends StatelessWidget {
  const ChartLifeCycleSummary({
    required this.period,
    required this.now,
    super.key,
  });

  final ChartLifePeriod period;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.body.text3Comfortable150;
    return Column(
      key: ChartKey.cycleSummary,
      children: [
        Text(
          period.dateRange(Localizations.localeOf(context)),
          key: ChartKey.cycleSummaryDates,
          textAlign: TextAlign.center,
          style: style.copyWith(color: context.appColors.text.base.white),
        ),
        Text(
          period.countdown(AppLocalizations.of(context)!, now),
          key: ChartKey.cycleCountdown,
          textAlign: TextAlign.center,
          style: style.copyWith(color: AppColors.lifeCycleStatusText),
        ),
      ],
    );
  }
}
