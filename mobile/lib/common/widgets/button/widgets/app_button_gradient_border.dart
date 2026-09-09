import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_gradients.dart';

/// Draws [AppGradients.primaryBorder] around a child via an inset-padding
/// trick, since [BorderSide] does not support gradients.
class AppButtonGradientBorder extends StatelessWidget {
  const AppButtonGradientBorder({
    required this.borderRadius,
    required this.child,
    this.solidColor,
    super.key,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final Color? solidColor;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: solidColor == null ? AppGradients.primaryBorder : null,
      color: solidColor,
      borderRadius: borderRadius,
    ),
    padding: EdgeInsets.all(1.5.r),
    child: child,
  );
}
