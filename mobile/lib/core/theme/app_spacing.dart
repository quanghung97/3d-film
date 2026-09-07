import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Responsive spacing scale (4/8-based).
///
/// Each getter is already `.r`-scaled — use it directly (e.g.
/// `EdgeInsets.all(AppSpacing.md)`) and do NOT re-apply `.r` or mark `const`.
abstract final class AppSpacing {
  static double get xs => 4.r;

  static double get sm => 8.r;

  static double get md => 12.r;

  static double get lg => 16.r;

  static double get xl => 24.r;

  static double get xxl => 32.r;
}
