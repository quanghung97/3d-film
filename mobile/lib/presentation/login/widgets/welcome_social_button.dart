import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';

/// Social action in the welcome screen's glass button treatment.
class WelcomeSocialButton extends StatelessWidget {
  const WelcomeSocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.buttonKey,
    super.key,
  });

  final String label;
  final SvgGenImage icon;
  final VoidCallback? onPressed;
  final Key buttonKey;

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.onOverlay;
    final radius = BorderRadius.circular(24.r);
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: SizedBox(
        height: 52.h,
        width: double.infinity,
        child: Material(
          color: context.appColors.bg.unactive.withValues(alpha: 0.1),
          borderRadius: radius,
          child: InkWell(
            key: buttonKey,
            borderRadius: radius,
            onTap: onPressed,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: white.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon.svg(width: 20.r, height: 20.r),
                  8.horizontalSpace,
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: context.textTheme.body.text3Intrinsic.copyWith(
                        color: white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
