import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/loading/app_loading_dialog.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

export 'app_circular_progress.dart';

/// The app-wide loading presentation.
class AppLoading extends StatelessWidget {
  final double size;
  final Color? glowColor;

  const AppLoading({super.key, this.size = 70, this.glowColor});

  /// Shows the app-wide, non-dismissible loading dialog.
  static Future<void> show() => AppLoadingDialog.show();

  /// Dismisses the app-wide loading dialog.
  static Future<void> dismiss(BuildContext context) =>
      AppLoadingDialog.dismiss(context);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(child: Center(child: AppCircularPropgress())),
        if (kDebugMode)
          TextButton(
            onPressed: () => AppLoading.dismiss(context),
            child: Text(
              'Hide loading',
              style: AppTypography.of(context).body.regular.bold.copyWith(
                color: glowColor ?? context.appColors.action.link,
              ),
            ),
          ),
      ],
    );
  }
}
