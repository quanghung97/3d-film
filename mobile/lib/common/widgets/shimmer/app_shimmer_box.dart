import 'package:flutter/material.dart';

/// Animated, data-agnostic placeholder surface for loading layouts.
class AppShimmerBox extends StatefulWidget {
  const AppShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius,
    super.key,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  State<AppShimmerBox> createState() => _AppShimmerBoxState();
}

class _AppShimmerBoxState extends State<AppShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment(-1.0 - _controller.value * 2, 0),
          end: Alignment(1.0 - _controller.value * 2, 0),
          colors: const [
            Color(0x335C4A3A),
            Color(0x66FFF6D8),
            Color(0x335C4A3A),
          ],
        ).createShader(bounds),
        child: child,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFE9D6B5),
          borderRadius: widget.borderRadius,
        ),
        child: SizedBox(width: widget.width, height: widget.height),
      ),
    );
  }
}
