import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_gradients.dart';

/// Draws a gradient or solid border without affecting the child's background.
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
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AppButtonBorderPainter(
        borderRadius: borderRadius,
        borderWidth: 1.5.r,
        solidColor: solidColor,
      ),
      child: child,
    );
  }
}

class _AppButtonBorderPainter extends CustomPainter {
  const _AppButtonBorderPainter({
    required this.borderRadius,
    required this.borderWidth,
    this.solidColor,
  });

  final BorderRadius borderRadius;
  final double borderWidth;
  final Color? solidColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    if (solidColor case final color?) {
      paint.color = color;
    } else {
      paint.shader = AppGradients.primaryBorder.createShader(rect);
    }

    final inset = borderWidth / 2;

    final rrect = borderRadius.toRRect(rect).deflate(inset);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _AppButtonBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.solidColor != solidColor;
  }
}
