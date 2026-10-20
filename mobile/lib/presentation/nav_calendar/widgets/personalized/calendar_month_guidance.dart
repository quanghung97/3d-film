import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_status_display.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

/// Present-status legend from Figma `2569:28171`, with independent month feedback.
class CalendarMonthGuidance extends StatelessWidget {
  const CalendarMonthGuidance({required this.month, super.key});

  final DateTime month;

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
        if (state.month != month) return const SizedBox.shrink();
        if (state.status == CalendarMonthStatus.loading) {
          return Padding(
            padding: EdgeInsets.only(top: 24.r),
            child: AppShimmerV2(
              key: CalendarKey.monthLoading,
              baseColor: color.withValues(alpha: 0.08),
              highlightColor: color.withValues(alpha: 0.24),
              child: ExcludeSemantics(
                child: Wrap(
                  spacing: 12.w,
                  runSpacing: 8.r,
                  children: [
                    for (final width in [72.0, 52.0, 54.0])
                      SizedBox(
                        width: width.w,
                        height: 15.r,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }
        if (state.status == CalendarMonthStatus.failed) {
          return Padding(
            padding: EdgeInsets.only(top: 24.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
            ),
          );
        }
        final present = {
          for (final day in state.days)
            if (day.date.year == month.year && day.date.month == month.month)
              ?day.tag,
        };
        if (present.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(top: 24.r),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              key: CalendarKey.statusLegend,
              spacing: 12.w,
              runSpacing: 8.r,
              children: [
                for (final tag in AstrologyTag.values)
                  if (present.contains(tag))
                    Row(
                      mainAxisSize: MainAxisSize.min,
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
          ),
        );
      },
    );
  }
}
