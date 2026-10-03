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
/// same label, so it flies between the two unchanged. A transit happens at
/// one moment, so the day line names that day alone.
class TransitOrbitDateLabel extends StatelessWidget {
  const TransitOrbitDateLabel({
    required this.event,
    this.monthKey,
    this.daysKey,
    super.key,
  });

  final TransitEvent event;
  final Key? monthKey;
  final Key? daysKey;

  /// Figma lays the label out 48px tall, so the day line sits this much
  /// lower than the two 128% lines alone (20.48 + 25.6) would place it.
  static const _lineGap = 1.92;

  @override
  Widget build(BuildContext context) {
    final body = context.textTheme.body;
    final textColors = context.appColors.text.base;
    final occursAt = event.occursAt;

    // Read as one label, though laid out as two lines.
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            occursAt.toShortMonthLabel(Localizations.localeOf(context)),
            key: monthKey,
            style: body.text3Intrinsic.copyWith(
              color: textColors.whiteSecondary,
            ),
          ),
          SizedBox(height: _lineGap.r),
          Text(
            occursAt.toDayLabel,
            key: daysKey,
            style: body.text2Intrinsic.semibold.copyWith(
              color: textColors.white,
            ),
          ),
        ],
      ),
    );
  }
}
