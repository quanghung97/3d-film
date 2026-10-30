import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'keys/splash_key.dart';
import 'splash_screen/widgets/splash_artwork.dart';
import 'splash_screen/widgets/splash_brand.dart';

/// Cold-start placeholder shown while `AuthBloc` resolves the stored
/// session.
///
/// The router redirects away from here as soon as auth state settles, so
/// this only ever shows for the brief startup window.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: SplashKey.screen,
      backgroundColor: const Color(0xFF060811),
      body: Stack(
        fit: StackFit.expand,
        children: [
          //* Celestial Artwork Section: Fill the launch viewport with the wheel.
          const SplashArtwork(),
          //* Brand Section: Keep accessible brand copy above the artwork.
          Positioned(
            top: context.h(138),
            left: context.w(24),
            right: context.w(24),
            child: const SplashBrand(),
          ),
        ],
      ),
    );
  }
}
