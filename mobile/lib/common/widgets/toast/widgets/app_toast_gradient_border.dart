import 'package:flutter/material.dart';

/// Paints the toast's accent-to-background border without tinting its fill.
///
/// Figma binds the stroke to a three-stop linear gradient running top-left to
/// bottom-right: the variant accent, the warm brand tint at 20% opacity, then
/// the card's own dark blue, so the outline fades into the background.
class AppToastGradientBorder extends StatelessWidget {
  const AppToastGradientBorder({
    required this.borderRadius,
    required this.accentColor,
    required this.borderWidth,
    required this.child,
    super.key,
  });

  final BorderRadius borderRadius;
  final Color accentColor;
  final double borderWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _AppToastBorderPainter(
      borderRadius: borderRadius,
      accentColor: accentColor,
      borderWidth: borderWidth,
    ),
    child: child,
  );
}

class _AppToastBorderPainter extends CustomPainter {
  const _AppToastBorderPainter({
    required this.borderRadius,
    required this.accentColor,
    required this.borderWidth,
  });

  final BorderRadius borderRadius;
  final Color accentColor;
  final double borderWidth;

  /// Figma stop 2: `#E5C185` at 20% — the shared warm brand tint.
  static const _midTint = Color(0x33E5C185);

  /// Figma stop 3: the card gradient's own start color.
  static const _fadeToCard = Color(0xFF101524);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accentColor, _midTint, _fadeToCard],
        stops: const [0, 0.5, 1],
      ).createShader(rect);

    canvas.drawRRect(
      borderRadius.toRRect(rect).deflate(borderWidth / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _AppToastBorderPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.borderWidth != borderWidth;
}
