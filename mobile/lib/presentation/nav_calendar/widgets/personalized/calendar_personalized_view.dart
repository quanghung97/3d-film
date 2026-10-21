import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_ask_priest_button.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_time_window_display.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';

/// The Personalized Calendar sub-tab (Figma `Frame 1000004513`): the shown
/// day's lucky and unlucky windows, then Ask Priest.
class CalendarPersonalizedView extends StatelessWidget {
  const CalendarPersonalizedView({
    required this.windows,
    required this.onAskPriest,
    super.key,
  });

  final List<CalendarTimeWindow> windows;
  final VoidCallback onAskPriest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView.builder(
      key: CalendarKey.personalizedView,
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 24.r),
      itemCount: windows.length + 1,
      itemBuilder: (context, index) {
        if (index < windows.length) {
          return Column(
            children: [
              _TimeWindowRow(window: windows[index]),
              SizedBox(height: 16.r),
            ],
          );
        }
        return Column(
          children: [
            if (windows.isEmpty) ...[
              Text(
                l10n.calendarMuhurtaEmpty,
                key: CalendarKey.muhurtaEmpty,
                style: context.textTheme.body.text4Intrinsic.copyWith(
                  color: context.appColors.text.base.whiteSecondary,
                ),
              ),
              SizedBox(height: 16.r),
            ],
            AppAskPriestButton.guidance(
              actionKey: CalendarKey.askPriest,
              artKey: CalendarKey.askPriestArt,
              label: l10n.calendarAskPriest,
              description: l10n.calendarAskPriestCaption,
              descriptionKey: CalendarKey.askPriestCaption,
              onPressed: onAskPriest,
            ),
          ],
        );
      },
    );
  }
}

/// One window (Figma `Mốc giờ`): its ticket and time range over what it is
/// good or bad for.
class _TimeWindowRow extends StatelessWidget {
  const _TimeWindowRow({required this.window});

  final CalendarTimeWindow window;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final badge = switch (window.polarity) {
      CalendarWindowPolarity.veryLucky =>
        Assets.images.calendar.imageCalendarVeryLucky,
      CalendarWindowPolarity.lucky => Assets.images.calendar.imageCalendarLucky,
      CalendarWindowPolarity.neutral =>
        Assets.images.calendar.imageCalendarNeutral,
      CalendarWindowPolarity.caution =>
        Assets.images.calendar.imageCalendarCaution,
      CalendarWindowPolarity.badLuck =>
        Assets.images.calendar.imageCalendarBadLuck,
    };
    final badgeWidth = window.polarity == CalendarWindowPolarity.badLuck
        ? 62.r
        : 66.r;

    return Padding(
      key: CalendarKey.timeWindow(window.id),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                key: CalendarKey.timeWindowBadge(window.id),
                label: window.polarityLabel(l10n),
                image: true,
                excludeSemantics: true,
                child: badge.image(
                  width: badgeWidth,
                  height: 32.r,
                  excludeFromSemantics: true,
                ),
              ),
              SizedBox(width: 10.w),
              Flexible(
                child: Text(
                  window.timeRange,
                  key: CalendarKey.timeWindowRange(window.id),
                  textDirection: TextDirection.ltr,
                  style: body.text4Intrinsic.semibold.copyWith(
                    color: colors.text.yellow.primary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.r),
          Text(
            window.description,
            key: CalendarKey.timeWindowDescription(window.id),
            style: body.text4Intrinsic.copyWith(
              color: colors.text.base.whiteSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// The day's hours while they load (no Figma): shimmering rows laid out like
/// [_TimeWindowRow] — badge and range, then two lines of meaning — so the
/// list keeps its place when the hours land.
class CalendarPersonalizedPlaceholder extends StatelessWidget {
  const CalendarPersonalizedPlaceholder({super.key});

  static const _rows = 3;

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;
    return AppShimmerV2(
      key: CalendarKey.muhurtaLoading,
      baseColor: white.withValues(alpha: 0.08),
      highlightColor: white.withValues(alpha: 0.24),
      child: ListView(
        primary: false,
        shrinkWrap: true,
        padding: EdgeInsets.only(bottom: 24.r),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var index = 0; index < _rows; index++) ...[
            Padding(
              key: CalendarKey.timeWindowPlaceholder(index),
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Bar(width: 64.r, height: 32.r),
                      SizedBox(width: 10.w),
                      _Bar(width: 96.w, height: 14.r),
                    ],
                  ),
                  SizedBox(height: 8.r),
                  _Bar(height: 12.r),
                  SizedBox(height: 6.r),
                  _Bar(width: 200.w, height: 12.r),
                ],
              ),
            ),
            SizedBox(height: 16.r),
          ],
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, this.width = double.infinity});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      // Any opaque fill: the shimmer paints over its shape.
      color: Colors.white,
      borderRadius: BorderRadius.circular(3.r),
    ),
  );
}
