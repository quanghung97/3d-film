import 'package:flutter/widgets.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';

extension ChartLifeCycleDisplay on ChartLifePeriod {
  /// "Venus Period" style name for the period at [tier].
  String title(
    AppLocalizations l10n, {
    required AstrologyMode mode,
    required TransitDashaTier tier,
  }) => l10n.chartCycleTitle(
    planet.displayName(l10n, mode: mode),
    l10n.chartCycleLevel(mode.wireValue, tier.wireValue),
  );

  /// Calendar countdown, omitting zero units without approximating month lengths.
  String countdown(AppLocalizations l10n, DateTime now) {
    final phase = phaseAt(now);
    if (phase == ChartLifePeriodPhase.past) return l10n.chartCycleEnded;
    final span = now.calendarSpanUntil(
      phase == ChartLifePeriodPhase.current ? end : start,
    );
    final duration = [
      if (span.years > 0) l10n.chartCycleYears(span.years),
      if (span.months > 0) l10n.chartCycleMonths(span.months),
      if (span.days > 0 || (span.years == 0 && span.months == 0))
        l10n.chartCycleDays(span.days),
    ].join(' ');
    return phase == ChartLifePeriodPhase.current
        ? l10n.chartCycleRemainingDuration(duration)
        : l10n.chartCycleStartsInDuration(duration);
  }

  /// Compact year span shown under a timeline item.
  String yearsLabel() =>
      start.year == end.year ? '${start.year}' : '${start.year}–${end.year}';

  /// Full date range of the period in the caller's locale.
  String dateRange(Locale locale) =>
      '${start.toStringWithPattern(locale: locale, patterns: 'dd/MM/yyyy')} – '
      '${end.toStringWithPattern(locale: locale, patterns: 'dd/MM/yyyy')}';
}
