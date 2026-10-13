import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Two-line date: the month over the day (`Mar 12`: Lora 400/16 at
/// 128% in `tx-base-white-secondary`, then Lora 600/20 at 128% in
/// `tx-base-white`).
///
/// Shared by the orbit and the transit detail, whose date chip draws the
/// same label, so it flies between the two. The detail can show the card's
/// full entry/exit window with a larger day line through [showWindow].
class TransitOrbitDateLabel extends StatelessWidget {
  const TransitOrbitDateLabel({
    required this.event,
    this.monthKey,
    this.daysKey,
    this.showWindow = false,
    super.key,
  });

  final TransitEvent event;
  final Key? monthKey;
  final Key? daysKey;
  final bool showWindow;

  /// Figma lays the label out 48px tall, so the day line sits this much
  /// lower than the two 128% lines alone (20.48 + 25.6) would place it.
  static const _lineGap = 1.92;

  @override
  Widget build(BuildContext context) {
    final body = context.textTheme.body;
    final textColors = context.appColors.text.base;
    final occursAt = showWindow
        ? event.narrativeWindow == null
              ? event.entryAt ?? event.occursAt
              : event.occursAt
        : event.occursAt;
    final locale = Localizations.localeOf(context);
    final exitAt = event.narrativeWindow == null
        ? event.exitAt
        : event.narrativeWindow?.endAtUtc?.toLocal();

    // Read as one label, though laid out as two lines.
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            occursAt.toShortMonthLabel(locale),
            key: monthKey,
            style: body.text3Intrinsic.copyWith(
              color: textColors.whiteSecondary,
            ),
          ),
          SizedBox(height: _lineGap.r),
          Text(
            showWindow && exitAt != null
                ? occursAt.toDayRangeLabel(exitAt, locale)
                : occursAt.toDayLabel,
            key: daysKey,
            style: (showWindow ? body.text1Intrinsic : body.text2Intrinsic)
                .semibold
                .copyWith(color: textColors.white),
          ),
        ],
      ),
    );
  }
}
