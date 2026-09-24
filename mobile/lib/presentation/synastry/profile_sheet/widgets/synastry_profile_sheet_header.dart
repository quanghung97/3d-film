import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Title and supporting copy for the profile form.
class SynastryProfileSheetHeader extends StatelessWidget {
  const SynastryProfileSheetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            40.verticalSpace,
            const Spacer(),
            AppButton(
              onPressed: () => Navigator.of(context).pop(),
              leading: Icon(Icons.close, size: 20.r),
              variant: .link,
              size: .s,
            ),
          ],
        ),
        Text(
          l10n.synastrySheetTitle,
          style: typography.title.medium.copyWith(color: colors.text.onPrimary),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          l10n.synastrySheetSubtitle,
          style: typography.body.text5Intrinsic128.copyWith(
            color: colors.text.muted,
          ),
        ),
      ],
    );
  }
}
