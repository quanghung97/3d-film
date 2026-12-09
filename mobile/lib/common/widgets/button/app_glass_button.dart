import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';

/// The gold glass action used in the welcome flow, based on Figma's card component.
class AppGlassButton extends StatelessWidget {
  const AppGlassButton({
    required this.label,
    required this.onPressed,
    required this.buttonKey,
    this.labelKey,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Key buttonKey;
  final Key? labelKey;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.full);
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: SizedBox(
        height: context.h(52),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: const Color(0x66FFDA7C),
                blurRadius: context.r(24.43),
                spreadRadius: -context.r(14.66),
                offset: Offset(0, context.h(12.21)),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _GlassSurface(
                    rimWidth: context.r(0.73),
                    glowRadius: context.r(3.66),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: buttonKey,
                    onTap: onPressed,
                    borderRadius: radius,
                    child: Center(
                      child: Text(
                        label,
                        key: labelKey,
                        textAlign: TextAlign.center,
                        style: context.textTheme.body.text3Intrinsic.copyWith(
                          color: context.appColors.text.onOverlay,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Composites the unbound fog, amber glow and rim of Figma 3244:38758.
class _GlassSurface extends CustomPainter {
  const _GlassSurface({required this.rimWidth, required this.glowRadius});

  final double rimWidth;
  final double glowRadius;

  static const _fill = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF29282A),
      Color(0xFF251F1D),
      Color(0xFF5F4739),
      Color(0xFFA37152),
      Color(0xFFC08560),
    ],
    stops: [0, 0.22, 0.48, 0.78, 1],
  );

  static const _rim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x52FFFFFF), Color(0x08FFFFFF), Color(0xE6FFDEA4)],
    stops: [0, 0.28, 1],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final radius = Radius.circular(size.height / 2);
    canvas.drawRect(bounds, Paint()..shader = _fill.createShader(bounds));

    final outline = RRect.fromRectAndRadius(
      bounds.deflate(rimWidth / 2),
      radius,
    );
    canvas.drawRRect(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = glowRadius
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius)
        ..shader = _rim.createShader(bounds),
    );
    canvas.drawRRect(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..shader = _rim.createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(covariant _GlassSurface oldDelegate) =>
      rimWidth != oldDelegate.rimWidth || glowRadius != oldDelegate.glowRadius;
}
