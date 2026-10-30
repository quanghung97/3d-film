import 'package:flutter/foundation.dart';

abstract final class SplashKey {
  static const screen = ValueKey<String>('splash.screen');
  static const title = ValueKey<String>('splash.title');
  static const tagline = ValueKey<String>('splash.tagline');
  static const artwork = ValueKey<String>('splash.artwork');
  static const ornament = ValueKey<String>('splash.ornament');
  static const captureBoundary = ValueKey<String>('splash.captureBoundary');
}
