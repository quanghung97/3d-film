import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';

class OnboardingPaywallFreeButton extends StatelessWidget {
  const OnboardingPaywallFreeButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.full);
    return SizedBox(
      height: 52.h,
      width: double.infinity,
      child: Material(
        color: AppColors.onboardingSecondaryActionFill,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: InkWell(
          key: PaywallKey.continueWithFreeButton,
          onTap: onPressed,
          borderRadius: radius,
          child: Center(
            child: Text(
              AppLocalizations.of(context)!.continueWithFree,
              textAlign: TextAlign.center,
              style: context.textTheme.body.text3Intrinsic.copyWith(
                color: context.appColors.text.base.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
