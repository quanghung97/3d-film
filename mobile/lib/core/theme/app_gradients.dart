import 'package:flutter/material.dart';

/// Brand gradients with no exported Figma variable binding (hard-coded in the
/// design file itself), so they live here as literals rather than in
/// [AppColors]'s token-backed categories.
abstract final class AppGradients {
  /// Button/checkbox border (and checkbox "on" fill) gradient.
  static const primaryBorder = LinearGradient(
    colors: [Color(0xFFA5734A), Color(0xFFE0B177)],
  );
}
