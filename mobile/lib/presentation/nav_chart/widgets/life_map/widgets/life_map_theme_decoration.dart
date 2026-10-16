import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Theme pill from Figma `2538:25829` and `2538:25765`.
class LifeMapThemePill extends StatelessWidget {
  const LifeMapThemePill({
    required this.label,
    this.labelKey,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    super.key,
  });

  final String label;
  final Key? labelKey;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: const _ThemePillBorder(),
    child: Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Assets.images.lifemap.houseThemeStar.image(
            width: 16,
            height: 16,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              key: labelKey,
              style: context.textTheme.body.text5Intrinsic128.regular.copyWith(
                color: context.appColors.text.base.whiteSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Fading rules around the Figma star (`2538:25823` / `2538:25782`).
class LifeMapThemeDivider extends StatelessWidget {
  const LifeMapThemeDivider({this.starKey, super.key});

  final Key? starKey;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Container(
          height: 1,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Color(0x66FFFFFF)],
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Assets.images.lifemap.houseThemeStar.image(
          key: starKey,
          width: 16,
          height: 16,
          excludeFromSemantics: true,
        ),
      ),
      Expanded(
        child: Container(
          height: 1,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0x66FFFFFF), Colors.transparent],
            ),
          ),
        ),
      ),
    ],
  );
}

class _ThemePillBorder extends CustomPainter {
  const _ThemePillBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFEFE1BB), Color(0xFFEDD4AE)],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), const Radius.circular(24)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ThemePillBorder oldDelegate) => false;
}
