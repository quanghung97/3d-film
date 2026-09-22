import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// An outlined, icon-led sign-in button used for each social provider on the
/// login screen.
class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.buttonKey,
    super.key,
  });

  final String label;
  final SvgGenImage icon;
  final VoidCallback? onPressed;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48.r,
      child: AppButton(
        variant: AppButtonVariant.outline,
        onPressed: onPressed,
        buttonKey: buttonKey,
        leading: icon.svg(width: 20.r, height: 20.r),
        label: label,
      ),
    );
  }
}
