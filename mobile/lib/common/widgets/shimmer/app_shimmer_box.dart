import 'package:flutter/material.dart';

/// Animated, data-agnostic placeholder surface for loading layouts.
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';

class AppShimmerBox extends StatelessWidget {
  const AppShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final animation = AppShimmer.of(context);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final position = -3.0 + animation.value * 6.0;

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(position - 1, 0),
              end: Alignment(position + 1, 0),
              colors: const [
                Color(0x185C4A3A),
                Color(0x33FFF6D8),
                Color(0x185C4A3A),
              ],
              stops: const [0.35, 0.5, 0.65],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFE9D6B5),
          borderRadius: borderRadius,
        ),
        child: SizedBox(width: width, height: height),
      ),
    );
  }
}
