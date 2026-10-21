import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_status_display.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';

/// Chronological engine phases stay left-to-right in every reading direction.
class CalendarPhaseMarkers extends StatelessWidget {
  const CalendarPhaseMarkers({required this.summary, super.key});

  final CalendarDaySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (index, phase) in summary.dayTags.indexed) ...[
          if (index > 0) SizedBox(width: 3.r),
          Semantics(
            key: CalendarKey.phaseMarker(summary.date, phase.startAt),
            container: true,
            label: phase.calendarPhaseLabel(l10n),
            child: SizedBox(
              width: 4.r,
              height: 4.r,
              child: DecoratedBox(
                key: index == 0 ? CalendarKey.statusMarker(summary.date) : null,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: phase.tag.calendarColor,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
