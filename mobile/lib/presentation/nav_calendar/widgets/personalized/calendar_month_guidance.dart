import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_status_display.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

/// The fixed status legend and selected day's canonical phase times.
class CalendarMonthGuidance extends StatelessWidget {
  const CalendarMonthGuidance({
    required this.month,
    required this.selectedDay,
    super.key,
  });

  final DateTime month;
  final DateTime selectedDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final color = context.appColors.text.base.whiteSecondary;
    return BlocBuilder<CalendarMonthCubit, CalendarMonthState>(
      buildWhen: (previous, current) =>
          previous.month != current.month ||
          previous.status != current.status ||
          previous.days != current.days,
      builder: (context, state) {
        final matchesMonth = state.month == month;
        final phases =
            matchesMonth && state.status == CalendarMonthStatus.loaded
            ? state.days
                      .where((day) => day.date == selectedDay)
                      .firstOrNull
                      ?.dayTags ??
                  const <CalendarDayTagPeriod>[]
            : const <CalendarDayTagPeriod>[];
        return Padding(
          padding: EdgeInsets.only(top: 24.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                key: CalendarKey.statusLegend,
                textDirection: TextDirection.ltr,
                spacing: 12.w,
                runSpacing: 8.r,
                children: [
                  for (final tag in AstrologyTag.values)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      textDirection: TextDirection.ltr,
                      children: [
                        Container(
                          width: 6.r,
                          height: 6.r,
                          decoration: BoxDecoration(
                            color: tag.calendarColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          tag.calendarLabel(l10n),
                          key: CalendarKey.statusLegendItem(tag.name),
                          style: body.text5Intrinsic.copyWith(color: color),
                        ),
                      ],
                    ),
                ],
              ),
              if (phases.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 12.r),
                  child: Column(
                    key: CalendarKey.phaseNotes,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final phase in phases)
                        Padding(
                          padding: EdgeInsets.only(top: 8.r),
                          child: Text(
                            phase.calendarNote(l10n),
                            key: CalendarKey.phaseLabel(phase.startAt),
                            textAlign: TextAlign.left,
                            textDirection: TextDirection.ltr,
                            style: body.text6.copyWith(
                              color: AppColors.colorC4C4C4,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              if (matchesMonth && state.status == CalendarMonthStatus.loading)
                Padding(
                  padding: EdgeInsets.only(top: 12.r),
                  child: AppShimmerV2(
                    key: CalendarKey.monthLoading,
                    baseColor: color.withValues(alpha: 0.08),
                    highlightColor: color.withValues(alpha: 0.24),
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: 200.w,
                        height: 15.r,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (matchesMonth &&
                  state.status == CalendarMonthStatus.failed) ...[
                SizedBox(height: 12.r),
                Text(
                  l10n.calendarMonthLoadFailed,
                  key: CalendarKey.monthMessage,
                  style: body.text5Intrinsic.copyWith(color: color),
                ),
                AppButton(
                  buttonKey: CalendarKey.monthRetry,
                  variant: AppButtonVariant.link,
                  label: l10n.tryAgain,
                  onPressed: context.read<CalendarMonthCubit>().retry,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
