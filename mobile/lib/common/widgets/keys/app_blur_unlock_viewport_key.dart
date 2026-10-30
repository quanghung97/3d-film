import 'package:flutter/foundation.dart';

abstract final class AppBlurUnlockViewportKey {
  static const viewport = ValueKey<String>('blurUnlock.viewport');
  static const scroll = ValueKey<String>('blurUnlock.scroll');
  static const region = ValueKey<String>('blurUnlock.region');
  static const action = ValueKey<String>('blurUnlock.action');
  static const backdrop = ValueKey<String>('blurUnlock.backdrop');
}
