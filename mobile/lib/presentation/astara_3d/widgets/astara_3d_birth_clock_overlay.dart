import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart' as intl;

import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';

/// Clock overlay for the verified birth moment in the film's opening cue.
class Astara3dBirthClockOverlay extends StatelessWidget {
  const Astara3dBirthClockOverlay({required this.birthMoment, super.key});

  final Astara3dBirthMoment birthMoment;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final dateTime = birthMoment.sourceWallClockDateTime;
    final time = intl.DateFormat.jms(l10n.localeName).format(dateTime);
    final date = dateTime.toLongDate(Localizations.localeOf(context));
    return DecoratedBox(
      key: Astara3dKey.birthClock,
      decoration: BoxDecoration(
        color: colors.surface.overlay.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border.subtle.withValues(alpha: 0.48)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_rounded,
              key: Astara3dKey.birthClockIcon,
              size: context.r(24),
              color: colors.text.base.white,
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              time,
              key: Astara3dKey.birthClockTime,
              style: context.textTheme.title.large.copyWith(
                color: colors.text.base.white,
              ),
            ),
            Text(
              date,
              key: Astara3dKey.birthClockDate,
              style: context.textTheme.body.text4Intrinsic.copyWith(
                color: colors.text.base.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
