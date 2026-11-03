import 'package:flutter/material.dart';

import 'keys/splash_key.dart';
import 'splash_screen/widgets/splash_artwork.dart';

/// Cold-start artwork shown until the router resolves the stored session.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    key: SplashKey.screen,
    backgroundColor: Color(0xFF060811),
    //* Celestial Artwork Section: Show the Figma launch artwork without copy.
    body: SplashArtwork(),
  );
}
