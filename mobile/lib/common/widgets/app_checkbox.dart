import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_checkbox_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';

/// A 20x20 checkbox with a brand-gradient border, matching Figma's
/// `checkbox` (On/Off) component.
///
/// - Off: gradient border only, transparent background.
/// - On: gradient fill with a white checkmark.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final size = 20.r;
    final borderRadius = AppRadius.xs;
    final borderWidth = 1.5.r;

    return Semantics(
      checked: value,
      child: GestureDetector(
        key: AppCheckboxKey.checkbox,
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: size,
          height: size,
          child: value
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryBorder,
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.check,
                      size: size * 0.5,
                      color: colors.text.onOverlay,
                    ),
                  ),
                )
              : CustomPaint(
                  painter: _GradientBorderPainter(
                    gradient: AppGradients.primaryBorder,
                    borderRadius: borderRadius,
                    borderWidth: borderWidth,
                  ),
                ),
        ),
      ),
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  const _GradientBorderPainter({
    required this.gradient,
    required this.borderRadius,
    required this.borderWidth,
  });

  final Gradient gradient;
  final double borderRadius;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = borderWidth / 2;

    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - borderWidth,
      size.height - borderWidth,
    );

    final paint = Paint()
      ..shader = gradient.createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..isAntiAlias = true;

    final rRect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius - inset),
    );

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) {
    return oldDelegate.gradient != gradient ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.borderWidth != borderWidth;
  }
}
