import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_gradients.dart';

class AppButtonGradientBorder extends StatelessWidget {
  const AppButtonGradientBorder({
    required this.borderRadius,
    required this.child,
    this.solidColor,
    this.showShadow = false,
    super.key,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final Color? solidColor;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: const Color(0x0ffd4f37).withValues(alpha: 0.2),
                  offset: Offset(0, 4.r),
                  blurRadius: 12.r,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        foregroundPainter: _GradientBorderPainter(
          borderRadius: borderRadius,
          solidColor: solidColor,
          gradient: AppGradients.primaryBorder,
          width: 1.r,
        ),
        child: child,
      ),
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  const _GradientBorderPainter({
    required this.borderRadius,
    required this.gradient,
    required this.width,
    this.solidColor,
  });

  final BorderRadius borderRadius;
  final Gradient gradient;
  final Color? solidColor;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final rrect = borderRadius.toRRect(rect.deflate(width / 2));

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = solidColor == null ? gradient.createShader(rect) : null
      ..color = solidColor ?? Colors.white;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.gradient != gradient ||
        oldDelegate.solidColor != solidColor ||
        oldDelegate.width != width;
  }
}
