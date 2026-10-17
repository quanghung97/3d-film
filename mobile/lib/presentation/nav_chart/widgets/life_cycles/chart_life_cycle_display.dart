import 'package:flutter/widgets.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';

extension ChartLifeCycleDisplay on ChartLifePeriod {
  /// Prefer the UI locale; a single returned entry is the server's selection.
  String? meaningText(Locale locale) {
    final translations = meaning;
    if (translations == null) return null;
    final preferred = translations[locale.languageCode];
    if (preferred != null && preferred.trim().isNotEmpty) return preferred;
    final available = translations.values.where(
      (text) => text.trim().isNotEmpty,
    );
    return available.length == 1 ? available.single : null;
  }

  /// "Venus Period" style name for the period at [tier].
  String title(
    AppLocalizations l10n, {
    required AstrologyMode mode,
    required TransitDashaTier tier,
  }) => l10n.chartCycleTitle(
    planet.displayName(l10n, mode: mode),
    l10n.chartCycleLevel(mode.wireValue, tier.wireValue),
  );

  /// Title used in The Priest question, keeping the cycle vocabulary tied to
  /// the chart mode even when the app language is Vietnamese.
  String questionTitle(
    AppLocalizations l10n, {
    required AstrologyMode mode,
    required TransitDashaTier tier,
  }) => l10n.chartCycleQuestionPeriodName(
    mode.wireValue,
    planet.displayName(l10n, mode: mode),
    l10n.chartCycleQuestionLevel(mode.wireValue, tier.wireValue),
  );

  /// Localized question for the selected tier and its containing periods.
  String askPriestQuestion(
    AppLocalizations l10n,
    Locale locale, {
    required AstrologyMode mode,
    required TransitDashaTier tier,
    ChartLifePeriod? majorPeriod,
    ChartLifePeriod? subPeriod,
  }) {
    final selectedTitle = questionTitle(l10n, mode: mode, tier: tier);
    final selectedDates = questionDateRange(locale);

    return switch (tier) {
      TransitDashaTier.maha => l10n.chartCycleQuestionMajor(
        selectedTitle,
        selectedDates,
      ),
      TransitDashaTier.antar when majorPeriod != null =>
        l10n.chartCycleQuestionSub(
          selectedTitle,
          selectedDates,
          majorPeriod.questionTitle(
            l10n,
            mode: mode,
            tier: TransitDashaTier.maha,
          ),
        ),
      TransitDashaTier.praty when majorPeriod != null && subPeriod != null =>
        l10n.chartCycleQuestionMinor(
          selectedTitle,
          selectedDates,
          subPeriod.questionTitle(
            l10n,
            mode: mode,
            tier: TransitDashaTier.antar,
          ),
          majorPeriod.questionTitle(
            l10n,
            mode: mode,
            tier: TransitDashaTier.maha,
          ),
        ),
      _ => l10n.chartCycleQuestionMajor(selectedTitle, selectedDates),
    };
  }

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
  String dateRange(Locale locale) => _formattedDateRange(locale, '–');

  /// Date range as written in a Priest question.
  String questionDateRange(Locale locale) => _formattedDateRange(locale, '-');

  String _formattedDateRange(Locale locale, String separator) =>
      '${start.toStringWithPattern(locale: locale, patterns: 'dd/MM/yyyy')} '
      '$separator '
      '${end.toStringWithPattern(locale: locale, patterns: 'dd/MM/yyyy')}';
}
