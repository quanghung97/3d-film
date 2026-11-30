import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';

/// Empty or recoverable failure state for the 3D chart experience.
class Astara3dStatusCard extends StatelessWidget {
  const Astara3dStatusCard({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.messageKey,
    required this.actionKey,
    required this.onAction,
    super.key,
  });

  /// Symbol identifying the state.
  final IconData icon;

  /// Localized explanation of the state.
  final String message;

  /// Localized action label.
  final String actionLabel;

  /// Stable key attached to the explanatory text.
  final Key messageKey;

  /// Stable key attached to the action button.
  final Key actionKey;

  /// Called when the user retries or starts chart setup.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44.r, color: colors.text.yellow.primary),
            SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              key: messageKey,
              style: context.textTheme.body.text3Intrinsic.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: actionKey,
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

