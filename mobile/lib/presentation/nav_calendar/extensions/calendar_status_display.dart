import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

extension CalendarStatusDisplay on AstrologyTag {
  String calendarLabel(AppLocalizations l10n) => switch (this) {
    AstrologyTag.supportive => l10n.calendarStatusSupportive,
    AstrologyTag.neutral => l10n.calendarStatusNeutral,
    AstrologyTag.caution => l10n.calendarStatusCaution,
  };

  Color get calendarColor => switch (this) {
    AstrologyTag.supportive => AppColors.calendarSupportive,
    AstrologyTag.neutral => AppColors.calendarNeutral,
    AstrologyTag.caution => AppColors.calendarCaution,
  };
}

extension CalendarPhaseDisplay on CalendarDayTagPeriod {
  String calendarPhaseLabel(AppLocalizations l10n) =>
      '$startTime – $endTime · ${tag.calendarLabel(l10n)}';

  String calendarNote(AppLocalizations l10n) =>
      '${tag.calendarLabel(l10n)}: ${startTime.substring(0, 5)} – ${endTime.substring(0, 5)}';
}
