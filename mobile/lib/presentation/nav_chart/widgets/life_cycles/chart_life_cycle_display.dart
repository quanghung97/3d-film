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

  /// Compact year span shown under a timeline item.
  String yearsLabel() =>
      start.year == end.year ? '${start.year}' : '${start.year}–${end.year}';

  /// Full date range of the period in the caller's locale.
  String dateRange(Locale locale) =>
      '${start.toStringWithPattern(locale: locale, patterns: 'dd/MM/yyyy')} – '
      '${end.toStringWithPattern(locale: locale, patterns: 'dd/MM/yyyy')}';
}
