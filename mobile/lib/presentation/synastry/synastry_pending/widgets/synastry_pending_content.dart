import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/synastry_pending/widgets/synastry_pending_artwork.dart';
import 'package:astara/presentation/synastry/synastry_pending/widgets/synastry_pending_phases.dart';

/// Pending reading composition from Figma 2753:6854, scrollable for large text.
class SynastryPendingContent extends StatelessWidget {
  const SynastryPendingContent({required this.progressPercent, super.key});

  final int progressPercent;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors.text.base;
    final body = context.textTheme.body;
    return SingleChildScrollView(
      key: SynastryKey.pendingScroll,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        27.h,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        children: [
          20.verticalSpace,
          //* Reaching Hands Section: the two birth charts coming together.
          const SynastryPendingArtwork(),
          SizedBox(height: AppSpacing.xl),
          //* Pending Copy Section: explain the asynchronous reading.
          Text(
            l10n.synastryPendingTitle,
            key: SynastryKey.pendingTitle,
            textAlign: TextAlign.center,
            style: body.text1Intrinsic.semibold.copyWith(color: colors.white),
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.synastryPendingSubtitle,
            textAlign: TextAlign.center,
            style: body.text4Intrinsic.copyWith(color: colors.whiteSecondary),
          ),
          SizedBox(height: AppSpacing.xl),
          //* Generation Phases Section: completed milestones and the active indicator.
          SynastryPendingPhases(progressPercent: progressPercent),
          SizedBox(height: AppSpacing.xl),
          //* Leave Hint Section: generation continues outside this screen.
          Text(
            l10n.synastryPendingLeaveHint,
            textAlign: TextAlign.center,
            style: body.text5Intrinsic128.copyWith(
              color: colors.whiteSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
