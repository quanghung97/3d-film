import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Semantic style for [AppToast] — selects the accent color and default icon.
enum AppToastType { success, error, warning, info }

extension AppToastTypeX on AppToastType {
  Color accentColor(BuildContext context) => switch (this) {
    AppToastType.success => context.appColors.status.success,
    AppToastType.error => context.appColors.status.error,
    AppToastType.warning => context.appColors.status.warning,
    AppToastType.info => context.appColors.status.info,
  };

  IconData get icon => switch (this) {
    AppToastType.success => Icons.check_circle,
    AppToastType.error => Icons.error,
    AppToastType.warning => Icons.warning,
    AppToastType.info => Icons.info,
  };
}
