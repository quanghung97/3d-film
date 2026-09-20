import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Body of the dialog shown when a subscriber taps the rectification CTA
/// with their monthly allowance already spent.
///
/// It reports a date rather than offering an upgrade: this state is only
/// reachable by a caller who already subscribes, so a paywall would have
/// nothing to sell them — and the swap screen would refuse them too, once
/// their free-swap window has closed. Staying put with a date is the only
/// honest answer.
class HomeRectificationQuotaContent extends StatelessWidget {
  const HomeRectificationQuotaContent({required this.resetsOn, super.key});

  /// When the monthly allowance refills. Rendered as prose, so it uses the
  /// long localized form rather than a scannable numeric date.
  final DateTime resetsOn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final textColor = context.appColors.text.base.white;

    return Padding(
      key: HomeKey.rectificationQuotaDialog,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          80.verticalSpace,
          Text(
            l10n.homeRectificationQuotaBlockedTitle,
            style: context.textTheme.body.text1.semibold.copyWith(
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
          12.verticalSpace,
          Text(
            l10n.homeRectificationQuotaBlockedDescription(
              resetsOn.toLongDate(locale),
            ),
            key: HomeKey.rectificationQuotaDialogMessage,
            style: context.textTheme.body.text4.copyWith(color: textColor),
            textAlign: TextAlign.center,
          ),
          24.verticalSpace,
          AppButton(
            buttonKey: HomeKey.rectificationQuotaDialogDismiss,
            label: l10n.homeRectificationQuotaBlockedDismiss,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
