import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';

/// The topic reading's small replacement action until birth time is verified.
class ChartBirthTimeRequired extends StatelessWidget {
  const ChartBirthTimeRequired({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    return Padding(
      key: ChartKey.birthTimeRequired,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      child: Center(
        child: AppButton(
          buttonKey: ChartKey.birthTimeRectificationAction,
          label: AppLocalizations.of(context)!.chartFindBirthTimeAction,
          variant: AppButtonVariant.link,
          size: AppButtonSize.s,
          wrapLabel: true,
          onPressed: () => context.push(Routes.rectification),
        ),
      ),
    );
  }
}
