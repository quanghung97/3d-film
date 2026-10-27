import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/common/widgets/loading/app_loading_dialog.dart';
import 'package:astara/common/widgets/keys/app_loading_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';

export 'app_circular_progress.dart';

/// The app-wide loading presentation.
class AppLoading extends StatelessWidget {
  final double size;
  final Color? glowColor;

  const AppLoading({super.key, this.size = 24, this.glowColor});

  /// Shows the app-wide, non-dismissible loading dialog.
  static void show() => AppLoadingDialog.show();

  /// Dismisses the app-wide loading dialog.
  static void dismiss(BuildContext context) => AppLoadingDialog.dismiss();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(child: AppCircularProgress(size: size)),
        ),
        if (kDebugMode)
          TextButton(
            key: AppLoadingKey.hideButton,
            onPressed: () => AppLoading.dismiss(context),
            child: Text(
              AppLocalizations.of(context)!.loadingHide,
              style: AppTypography.of(context).body.regular.bold.copyWith(
                color: glowColor ?? context.appColors.action.link,
              ),
            ),
          ),
      ],
    );
  }
}
