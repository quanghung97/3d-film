import 'package:flutter/material.dart';

/// Applies a gradient shader to a [Text] widget.
class TextGradient extends StatelessWidget {
  const TextGradient({
    required this.gradient,
    required this.child,
    this.blendMode = BlendMode.srcIn,
    super.key,
  });

  final Gradient gradient;
  final Text child;
  final BlendMode blendMode;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: blendMode,
    shaderCallback: gradient.createShader,
    child: child,
  );
}
