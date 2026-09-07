import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Semantic style for [AppToast] — selects the accent color and default icon.
enum AppToastType { success, error, warning, info }

extension AppToastTypeX on AppToastType {
  Color get accentColor => switch (this) {
    AppToastType.success => AppColors.success,
    AppToastType.error => AppColors.error,
    AppToastType.warning => AppColors.warning,
    AppToastType.info => AppColors.info,
  };

  IconData get icon => switch (this) {
    AppToastType.success => Icons.check_circle,
    AppToastType.error => Icons.error,
    AppToastType.warning => Icons.warning,
    AppToastType.info => Icons.info,
  };
}
