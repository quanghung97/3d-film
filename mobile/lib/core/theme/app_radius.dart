import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_radius.g.dart';

/// Responsive border-radius scale.
///
/// Each getter is already `.r`-scaled — use it directly (e.g.
/// `BorderRadius.circular(AppRadius.lg)`) and do NOT re-apply `.r`.
abstract final class AppRadius {
  static double get xxs => 2.r;

  static double get xs => 4.r;

  static double get sm => 8.r;

  static double get md => 12.r;

  static double get lg => 16.r;

  static double get xl => 24.r;

  /// Fully-rounded (pill/circle) radius. A large raw constant — not `.r`-scaled,
  /// since any value beyond half the shorter side already yields a full radius.
  static double get full => 999;
}

final class AppButtonRadius {
  const AppButtonRadius();

  /// Figma token: button.radius.small. Already `.r`-scaled.
  double get small => AppTokenRadius.buttonRadiusSmall;
}

extension AppRadiusContext on BuildContext {
  AppButtonRadius get radius => const AppButtonRadius();
}
