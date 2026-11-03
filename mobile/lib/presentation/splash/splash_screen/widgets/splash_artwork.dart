import 'package:flutter/material.dart';

import '../../keys/splash_key.dart';

/// Figma `2582:23349`, flattened to preserve backdrop-dependent blend modes.
///
/// This artwork contains no UI text. Its image fills measured parent constraints;
/// no design-space dimensions are introduced or independently scaled.
class SplashArtwork extends StatelessWidget {
  const SplashArtwork({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    key: SplashKey.artwork,
    child: Image.asset(
      'assets/images/splash_welcome.webp',
      key: SplashKey.ornament,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    ),
  );
}
