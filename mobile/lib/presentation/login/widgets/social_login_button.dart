import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_text_styles.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// An outlined, icon-led sign-in button used for each social provider on the
/// login screen.
class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String label;
  final SvgGenImage icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48.r,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          backgroundColor: const Color.fromARGB(255, 3, 46, 84),
        ),
        icon: icon.svg(width: 20.r, height: 20.r),
        label: Padding(
          padding: EdgeInsets.only(left: AppSpacing.xs),
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.bold.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
